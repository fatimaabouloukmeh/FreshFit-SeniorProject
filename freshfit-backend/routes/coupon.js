const express = require("express");
const router = express.Router();
const db = require("../config/db");
const verifyToken = require("../middleware/auth");

/* Validate a coupon and return the discount.
   This route does NOT mark the coupon as used —
   the actual use is recorded inside POST /api/order
   when the order is successfully placed. */
router.post("/apply", verifyToken, async (req, res) => {
  const user_id = req.user.id;
  const { code, subtotal } = req.body;

  try {
    if (!code) {
      return res.status(400).json({ message: "Coupon code is required" });
    }

    const [coupons] = await db.query(
      "SELECT * FROM coupon WHERE code = ? AND is_active = TRUE",
      [code]
    );

    if (coupons.length === 0) {
      return res.status(404).json({ message: "Invalid coupon code" });
    }

    const coupon = coupons[0];

    if (coupon.expiry_date) {
      const today = new Date();
      const expiryDate = new Date(coupon.expiry_date);

      if (expiryDate < today) {
        return res.status(400).json({ message: "Coupon expired" });
      }
    }

    if (Number(subtotal) < Number(coupon.minimum_order)) {
      return res.status(400).json({
        message: `Minimum order must be $${coupon.minimum_order}`,
      });
    }

    const [used] = await db.query(
      "SELECT id FROM coupon_usage WHERE user_id = ? AND coupon_id = ?",
      [user_id, coupon.id]
    );

    if (used.length > 0) {
      return res.status(400).json({ message: "Coupon already used" });
    }

    let discount = 0;
    if (coupon.discount_type === "percentage") {
      discount = (Number(subtotal) * Number(coupon.discount_value)) / 100;
    } else {
      discount = Number(coupon.discount_value);
    }

    const new_total = Math.max(Number(subtotal) - discount, 0);

    res.json({
      message: "Coupon valid",
      code: coupon.code,
      discount,
      new_total,
    });
  } catch (err) {
    console.error("Apply coupon error:", err);
    res.status(500).json({ message: "Error applying coupon" });
  }
});

module.exports = router;
