const express = require("express");// Import Express framework to create a router for authentication routes
const bcrypt = require("bcrypt");
const jwt = require("jsonwebtoken");
const nodemailer = require("nodemailer");
const db = require("../config/db");
const crypto = require("crypto");
const router = express.Router();

const JWT_SECRET = process.env.JWT_SECRET || "secretkey";// Secret key for signing JWTs, default
const PASSWORD_REGEX = /^(?=.*[a-z])(?=.*[A-Z]).{6,}$/;
const FRONTEND_URL = process.env.FRONTEND_URL || "http://localhost:5173";// Base URL of the frontend application, used in password reset emails

const mailer =
  process.env.SMTP_USER && process.env.SMTP_PASS && process.env.SMTP_HOST
    ? nodemailer.createTransport({
        host: process.env.SMTP_HOST,
        port: Number(process.env.SMTP_PORT || 587),
        auth: {
          user: process.env.SMTP_USER,
          pass: process.env.SMTP_PASS,
        },
      })
    : null;

async function sendResetEmail(to, token) {// Helper function to send password reset emails. 
  
  const link = `${FRONTEND_URL}/reset-password?token=${encodeURIComponent(token)}`;
  await mailer.sendMail({
    from: `"Fresh & Fit" <${process.env.SMTP_FROM || "no-reply@freshfit.local"}>`,
    to,
    subject: "Reset your Fresh & Fit password",
    text:
      `You requested a password reset for your Fresh & Fit account.\n\n` +
      `Open this link to set a new password:\n${link}\n\n` +
      `The link expires in 15 minutes. If you didn't request this, you can ignore this email.`,
    html: `<div style="font-family:Arial,sans-serif;max-width:560px;margin:0 auto;padding:24px;color:#10291d;">
  <h2 style="color:#047857;margin:0 0 16px;">Reset your password</h2>
  <p>You requested a password reset for your Fresh &amp; Fit account.</p>
  <p style="margin:28px 0;">
    <a href="${link}" style="background:linear-gradient(90deg,#047857,#06b6d4);color:#fff;padding:14px 28px;border-radius:12px;text-decoration:none;font-weight:bold;display:inline-block;">Reset Password</a>
  </p>
  <p style="color:#64748b;font-size:14px;">Or copy this link: <a href="${link}">${link}</a></p>
  <p style="color:#64748b;font-size:14px;">The link expires in 15 minutes. If you didn't request this, you can ignore this email.</p>
</div>`,
  });
  return true;
}

router.post("/register", async (req, res) => {
  const { full_name, email, phone, password } = req.body;

  try {
    if (!full_name || !email || !password) {
      return res
        .status(400)
        .json({ message: "full_name, email, and password are required" });
    }

    if (!PASSWORD_REGEX.test(password)) {
      return res.status(400).json({
        message:
          "Password must be at least 6 characters with upper and lower case",
      });
    }

    const [existing] = await db.query(
      "SELECT id FROM user WHERE email = ?",
      [email]
    );
    if (existing.length > 0) {
      return res.status(409).json({ message: "Email already registered" });
    }
   // hashpaassword before storing in the database for security reasons, using bcrypt with a salt rounds of 10
    const hashedPassword = await bcrypt.hash(password, 10);

    await db.query(
      "INSERT INTO user (full_name, email, phone, password_hash) VALUES (?, ?, ?, ?)",
      [full_name, email, phone, hashedPassword]
    );

    res.json({ message: "User registered successfully" });
  } catch (err) {
    console.error("Register error:", err);
    res.status(500).json({ message: "Error inserting user" });
  }
});

router.post("/login", async (req, res) => {
  const { email, password } = req.body;

  try {
    const [users] = await db.query("SELECT * FROM user WHERE email = ?", [
      email,
    ]);

    if (users.length === 0) {
      return res.status(401).json({ message: "Invalid email or password" });
    }

    const user = users[0];

    const isMatch = await bcrypt.compare(password, user.password_hash);

    if (!isMatch) {
      return res.status(401).json({ message: "Invalid email or password" });
    }

    // Block deactivated accounts (column may not exist on older schemas; treat undefined as active).
    if (user.is_active === 0) {
      return res.status(403).json({ message: "Account has been deactivated" });
    }

    const role = user.role || "customer";

    const token = jwt.sign(
      { id: user.id, email: user.email, role },
      JWT_SECRET,
      { expiresIn: "1h" }
    );

    res.json({
      message: "Login successful",
      token,
      user: {
        id: user.id,
        full_name: user.full_name,
        email: user.email,
        phone: user.phone,
        role,
      },
    });
  } catch (err) {
    console.error("Login error:", err);
    res.status(500).json({ message: "Error logging in" });
  }
});

// FORGOT PASSWORD — demo mode: token is also returned to the client so the UI
// can navigate to the reset page. Replace with email delivery in production.
router.post("/forgot-password", async (req, res) => {
  const { email } = req.body;

  try {
    if (!email) {
      return res.status(400).json({ message: "Email is required" });
    }

    const [users] = await db.query("SELECT * FROM user WHERE email = ?", [
      email,
    ]);

    // Always respond the same way so attackers can't enumerate accounts
    if (users.length === 0) {
      return res
        .status(200)
        .json({ message: "If the email exists, a reset link has been sent." });
    }

    const user = users[0];
    const token = crypto.randomBytes(32).toString("hex");

    const expiresAt = new Date();
    expiresAt.setMinutes(expiresAt.getMinutes() + 15);

    await db.query(
      `INSERT INTO password_reset_token (user_id, token, expires_at)
       VALUES (?, ?, ?)`,
      [user.id, token, expiresAt]
    );

    let emailSent = false;
    if (mailer) {
      try {
        await sendResetEmail(email, token);
        emailSent = true;
        console.log(`[forgot-password] reset email sent to ${email}`);
      } catch (mailErr) {
        console.error(
          `[forgot-password] email send failed for ${email}:`,
          mailErr.message
        );
      }
    }

    const response = {
      message: "If the email exists, a reset link has been sent.",
    };
    if (!emailSent) {
      console.log(
        `[forgot-password] reset token for ${email}: ${token} (expires ${expiresAt})`
      );
      response.resetToken = token;
    }
    res.status(200).json(response);
  } catch (error) {
    console.error(error);
    res.status(500).json({ message: "Error creating reset token" });
  }
});

// RESET PASSWORD
router.post("/reset-password", async (req, res) => {
  const { token, newPassword } = req.body;

  try {
    if (!token || !newPassword) {
      return res
        .status(400)
        .json({ message: "Token and new password are required" });
    }

    if (!PASSWORD_REGEX.test(newPassword)) {
      return res.status(400).json({
        message:
          "Password must be at least 6 characters and contain uppercase and lowercase letters",
      });
    }

    const [tokens] = await db.query(
      `SELECT * FROM password_reset_token
       WHERE token = ? AND used_at IS NULL`,
      [token]
    );

    if (tokens.length === 0) {
      return res.status(400).json({ message: "Invalid or used token" });
    }

    const resetToken = tokens[0];

    if (new Date(resetToken.expires_at) < new Date()) {
      return res.status(400).json({ message: "Token expired" });
    }

    const hashedPassword = await bcrypt.hash(newPassword, 10);

    await db.query(`UPDATE user SET password_hash = ? WHERE id = ?`, [
      hashedPassword,
      resetToken.user_id,
    ]);

    await db.query(
      `UPDATE password_reset_token SET used_at = NOW() WHERE id = ?`,
      [resetToken.id]
    );

    res.status(200).json({ message: "Password reset successfully" });
  } catch (error) {
    console.error(error);
    res.status(500).json({ message: "Error resetting password" });
  }
});

module.exports = router;
