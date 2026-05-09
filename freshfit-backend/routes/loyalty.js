const express = require("express");
const router = express.Router();
const db = require("../config/db");
const auth = require("../middleware/auth");

// GET my loyalty account (auto-creates one if missing)
router.get("/my", auth, async (req, res) => {
  const userId = req.user.id;

  try {
    let [rows] = await db.query(
      `SELECT * FROM loyalty_account WHERE user_id = ?`,
      [userId]
    );

    if (rows.length === 0) {
      await db.query(
        `INSERT INTO loyalty_account (user_id, total_points, total_coupons)
         VALUES (?, 0, 0)`,
        [userId]
      );

      [rows] = await db.query(
        `SELECT * FROM loyalty_account WHERE user_id = ?`,
        [userId]
      );
    }

    res.json(rows[0]);
  } catch (error) {
    console.error(error);
    res.status(500).json({ message: "Error fetching loyalty account" });
  }
});

// ADD points (called automatically by order creation; admin/manual usage too)
router.post("/add-points", auth, async (req, res) => {
  const userId = req.user.id;
  const { points } = req.body;

  try {
    if (!points || points <= 0) {
      return res.status(400).json({ message: "Points must be greater than 0" });
    }

    await db.query(
      `INSERT INTO loyalty_account (user_id, total_points, total_coupons)
       VALUES (?, ?, 0)
       ON DUPLICATE KEY UPDATE total_points = total_points + VALUES(total_points)`,
      [userId, points]
    );

    res.json({ message: "Points added successfully" });
  } catch (error) {
    console.error(error);
    res.status(500).json({ message: "Error adding points" });
  }
});

// REDEEM points -> coupon
router.post("/redeem", auth, async (req, res) => {
  const userId = req.user.id;
  const { cost } = req.body;

  try {
    if (!cost || cost <= 0) {
      return res.status(400).json({ message: "Invalid cost" });
    }

    const [rows] = await db.query(
      `SELECT * FROM loyalty_account WHERE user_id = ?`,
      [userId]
    );

    if (rows.length === 0) {
      return res.status(404).json({ message: "Loyalty account not found" });
    }

    if (rows[0].total_points < cost) {
      return res.status(400).json({ message: "Not enough points" });
    }

    await db.query(
      `UPDATE loyalty_account
       SET total_points = total_points - ?, total_coupons = total_coupons + 1
       WHERE user_id = ?`,
      [cost, userId]
    );

    res.json({ message: "Coupon redeemed successfully" });
  } catch (error) {
    console.error(error);
    res.status(500).json({ message: "Error redeeming coupon" });
  }
});

module.exports = router;
