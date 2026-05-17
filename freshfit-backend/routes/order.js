const express = require("express");
const router = express.Router();
const db = require("../config/db");
const verifyToken = require("../middleware/auth");
const isAdmin = require("../middleware/isAdmin");
const nodemailer = require("nodemailer");

/* =======================
   CREATE ORDER
======================= */
router.post("/", verifyToken, async (req, res) => {
  const user_id = req.user.id;

  const {
    full_name,
    phone,
    delivery_address,
    delivery_time,
    payment_method,
    coupon_code, // optional
  } = req.body;

  try {
    // get cart items
    const [cartItems] = await db.query(
      `SELECT
        cart.id AS cart_id,
        cart_item.menu_item_id,
        cart_item.quantity,
        menu_item.price
      FROM cart
      JOIN cart_item ON cart.id = cart_item.cart_id
      JOIN menu_item ON cart_item.menu_item_id = menu_item.id
      WHERE cart.user_id = ?`,
      [user_id]
    );

    if (cartItems.length === 0) {
      return res.status(400).json({ message: "Cart is empty" });
    }

    // calculate subtotal
    let subtotal = 0;
    cartItems.forEach((item) => {
      subtotal += Number(item.quantity) * Number(item.price);
    });

    /* Validate coupon (if any) and compute discount.
       We re-validate server-side; we don't trust whatever the
       frontend passed for discount. */
    let discount = 0;
    let appliedCouponId = null;

    if (coupon_code) {
      const [coupons] = await db.query(
        "SELECT * FROM coupon WHERE code = ? AND is_active = TRUE",
        [coupon_code]
      );

      if (coupons.length === 0) {
        return res.status(400).json({ message: "Invalid coupon code" });
      }

      const coupon = coupons[0];

      if (coupon.expiry_date && new Date(coupon.expiry_date) < new Date()) {
        return res.status(400).json({ message: "Coupon expired" });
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

      if (coupon.discount_type === "percentage") {
        discount = (Number(subtotal) * Number(coupon.discount_value)) / 100;
      } else {
        discount = Number(coupon.discount_value);
      }

      appliedCouponId = coupon.id;
    }

    const delivery_fee = 2.5;
    const total = Math.max(subtotal - discount, 0) + delivery_fee;

    // create order
    const [orderResult] = await db.query(
      `INSERT INTO orders
      (user_id, full_name, phone, delivery_address, delivery_time, payment_method, subtotal, delivery_fee, total, status)
      VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?)`,
      [
        user_id,
        full_name,
        phone,
        delivery_address,
        delivery_time,
        payment_method,
        subtotal,
        delivery_fee,
        total,
        "pending",
      ]
    );

    const order_id = orderResult.insertId;

    // add tracking
    await db.query(
      `INSERT INTO order_tracking (order_id, stage) VALUES (?, ?)`,
      [order_id, "pending"]
    );

    // insert order items
    for (const item of cartItems) {
      await db.query(
        `INSERT INTO order_item
        (order_id, menu_item_id, quantity, price)
        VALUES (?, ?, ?, ?)`,
        [order_id, item.menu_item_id, item.quantity, item.price]
      );
    }

    // mark coupon as used (only after the order is in)
    if (appliedCouponId) {
      await db.query(
        "INSERT INTO coupon_usage (user_id, coupon_id) VALUES (?, ?)",
        [user_id, appliedCouponId]
      );
    }

    // clear cart
    await db.query(
      `DELETE cart_item
       FROM cart_item
       JOIN cart ON cart.id = cart_item.cart_id
       WHERE cart.user_id = ?`,
      [user_id]
    );

    // award loyalty points: 1 per $5 spent
    const earnedPoints = Math.floor(total / 5);
    if (earnedPoints > 0) {
      await db.query(
        `INSERT INTO loyalty_account (user_id, total_points, total_coupons)
         VALUES (?, ?, 0)
         ON DUPLICATE KEY UPDATE total_points = total_points + VALUES(total_points)`,
        [user_id, earnedPoints]
      );
    }

    /* SEND EMAIL — non-fatal: order succeeds even if SMTP fails */
    try {
      if (process.env.SMTP_USER && process.env.SMTP_PASS) {
        const [userRows] = await db.query(
          "SELECT email FROM user WHERE id = ?",
          [user_id]
        );
        const userEmail = userRows[0] && userRows[0].email;

        if (userEmail) {
          const transporter = nodemailer.createTransport({
            service: "gmail",
            auth: {
              user: process.env.SMTP_USER,
              pass: process.env.SMTP_PASS,
            },
          });

          await transporter.sendMail({
            from: `Fresh&Fit <${process.env.SMTP_USER}>`,
            to: userEmail,
            subject: "Fresh&Fit Order Confirmation",
            text:
              `Thank you for choosing Fresh&Fit!\n\n` +
              `Your order has been placed successfully.\n\n` +
              `Order ID: ${order_id}\n` +
              `Subtotal: $${subtotal}\n` +
              (discount > 0 ? `Discount: -$${discount}\n` : "") +
              `Delivery Fee: $${delivery_fee}\n` +
              `Total: $${total}\n\n` +
              `Fresh&Fit Team`,
          });
        }
      }
    } catch (mailErr) {
      console.warn("Order email failed (non-fatal):", mailErr.message);
    }

    // response
    res.json({
      message: "Order placed successfully",
      order_id,
      subtotal,
      discount,
      delivery_fee,
      total,
      points_earned: earnedPoints,
    });
  } catch (err) {
    console.error("Order error:", err);
    res.status(500).json({ message: "Server error" });
  }
});

/* =======================
   GET ORDER DETAILS (verifies ownership)
======================= */
router.get("/details/:order_id", verifyToken, async (req, res) => {
  const { order_id } = req.params;
  const user_id = req.user.id;

  try {
    const [owner] = await db.query(
      "SELECT id FROM orders WHERE id = ? AND user_id = ?",
      [order_id, user_id]
    );
    if (owner.length === 0) {
      return res.status(404).json({ message: "Order not found" });
    }

    const [items] = await db.query(
      `SELECT
        order_item.menu_item_id,
        menu_item.name,
        menu_item.image_url,
        order_item.quantity,
        order_item.price
      FROM order_item
      JOIN menu_item ON order_item.menu_item_id = menu_item.id
      WHERE order_item.order_id = ?`,
      [order_id]
    );

    res.json(items);
  } catch (err) {
    console.error("Order details error:", err);
    res.status(500).json({ message: "Server error" });
  }
});

/* =======================
   GET USER ORDERS (uses token user; ignores URL :user_id)
======================= */
router.get("/:user_id", verifyToken, async (req, res) => {
  const user_id = req.user.id;

  try {
    const [orders] = await db.query(
      "SELECT * FROM orders WHERE user_id = ? ORDER BY id DESC",
      [user_id]
    );

    res.json(orders);
  } catch (err) {
    console.error("Get orders error:", err);
    res.status(500).json({ message: "Server error" });
  }
});

/* =======================
   UPDATE ORDER STATUS
======================= */
router.put("/status", verifyToken, isAdmin, async (req, res) => {
  const { order_id, status } = req.body;

  const allowedStatus = [
    "pending",
    "preparing",
    "out_for_delivery",
    "delivered",
    "cancelled",
  ];

  if (!allowedStatus.includes(status)) {
    return res
      .status(400)
      .json({ message: "Invalid status", allowedStatus });
  }

  try {
    await db.query("UPDATE orders SET status = ? WHERE id = ?", [
      status,
      order_id,
    ]);

    await db.query(
      `INSERT INTO order_tracking (order_id, stage) VALUES (?, ?)`,
      [order_id, status]
    );

    res.json({ message: "Order status updated", order_id, status });
  } catch (err) {
    console.error("Update status error:", err);
    res.status(500).json({ message: "Server error" });
  }
});

/* =======================
   GET ORDER TRACKING (verifies ownership)
======================= */
router.get("/tracking/:order_id", verifyToken, async (req, res) => {
  const { order_id } = req.params;
  const user_id = req.user.id;

  try {
    const [owner] = await db.query(
      "SELECT id FROM orders WHERE id = ? AND user_id = ?",
      [order_id, user_id]
    );
    if (owner.length === 0) {
      return res.status(404).json({ message: "Order not found" });
    }

    const [tracking] = await db.query(
      "SELECT * FROM order_tracking WHERE order_id = ?",
      [order_id]
    );

    res.json(tracking);
  } catch (err) {
    console.error("Tracking error:", err);
    res.status(500).json({ message: "Server error" });
  }
});

module.exports = router;
