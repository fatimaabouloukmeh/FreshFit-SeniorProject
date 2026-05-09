const express = require("express");
const router = express.Router();
const db = require("../config/db");
const verifyToken = require("../middleware/auth");

// GET PROFILE
router.get("/", verifyToken, async (req, res) => {
  const user_id = req.user.id;

  try {
    const [user] = await db.query(
      "SELECT id, full_name, email, phone, avatar_url FROM user WHERE id = ?",
      [user_id]
    );

    res.json(user[0]);
  } catch (err) {
    console.error("Profile error:", err);
    res.status(500).json({ message: "Server error" });
  }
});

// UPDATE PROFILE
router.put("/", verifyToken, async (req, res) => {
  const user_id = req.user.id;
  const { full_name, phone, avatar_url } = req.body;

  try {
    await db.query(
      "UPDATE user SET full_name = ?, phone = ?, avatar_url = ? WHERE id = ?",
      [full_name, phone, avatar_url, user_id]
    );

    res.json({ message: "Profile updated successfully" });
  } catch (err) {
    console.error("Update profile error:", err);
    res.status(500).json({ message: "Server error" });
  }
});

module.exports = router;