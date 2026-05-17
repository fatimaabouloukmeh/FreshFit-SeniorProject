// Admin routes — all mounted under /api/admin.
// Every endpoint requires a valid token AND role='admin' (gated at the top via router.use).

const express = require("express");// Import Express framework to create a router for admin routes
const router = express.Router();// Create a new router instance for admin routes
const db = require("../config/db");
const verifyToken = require("../middleware/auth");// Middleware to verify JWTs and authenticate users
const isAdmin = require("../middleware/isAdmin");// Middleware to check if the authenticated user has an admin role

router.use(verifyToken, isAdmin);// Apply authentication and admin role check to all routes in this router

const REVIEW_TYPES = ["general", "item", "catering", "corporate_meal"];// Allowed review types for filtering reviews in the admin panel 
const ORDER_STATUSES = [// Allowed order statuses for updating order status in the admin panel
  "pending",
  "preparing",
  "out_for_delivery",
  "delivered",
  "completed",
  "cancelled",
];
const CATERING_STATUSES = [// Allowed catering request statuses for updating catering request status in the admin panel
  "pending",
  "approved",
  "rejected",
  "cancelled",
  "completed",
];

// Arrays come in as JS arrays (or null/undefined) and go into the DB as JSON strings.
const serializeArray = (val) => {
  if (val === null || val === undefined) return null;
  if (Array.isArray(val)) return JSON.stringify(val);
  if (typeof val === "string") {
    // comma-separated string from the admin form
    const arr = val
      .split(",")
      .map((s) => s.trim())
      .filter(Boolean);
    return JSON.stringify(arr);
  }
  return JSON.stringify([]);
};

/* =======================
   DASHBOARD STATS
======================= */

router.get("/stats", async (req, res) => {
  try {
    const [[users]]   = await db.query("SELECT COUNT(*) AS count FROM user");
    const [[orders]]  = await db.query("SELECT COUNT(*) AS count FROM orders");
    const [[subs]]    = await db.query(
      "SELECT COUNT(*) AS count FROM subscription WHERE status = 'active'"
    );
    const [[pendCat]] = await db.query(
      "SELECT COUNT(*) AS count FROM catering_request WHERE status = 'pending'"
    );
    res.json({
      message: "OK",
      data: {
        users: users.count,
        orders: orders.count,
        active_subscriptions: subs.count,
        pending_catering: pendCat.count,
      },
    });
  } catch (err) {
    console.error("Admin stats error:", err);
    res.status(500).json({ message: "Error fetching admin stats" });
  }
});

/* =======================
   MENU ITEMS
======================= */

router.get("/menu", async (req, res) => {
  try {
    // `section` is exposed as an alias of `category` to match the customer route.
    const [rows] = await db.query(
      `SELECT id, name, category, category AS section, description, price,
              calories, protein, carbs, fat, ingredients, dietary_tags,
              allergens, image_url, is_available
       FROM menu_item
       ORDER BY id DESC`
    );
    res.json(rows);
  } catch (err) {
    console.error("Admin menu list error:", err);
    res.status(500).json({ message: "Error fetching menu items" });
  }
});

router.post("/menu", async (req, res) => {
  const {
    name,
    category,
    section, // accepted from the form but stored as category if category is empty
    description,
    price,
    calories,
    protein,
    carbs,
    fat,
    ingredients,
    dietary_tags,
    allergens,
    image_url,
    is_available,
  } = req.body;

  const effectiveCategory = category || section;

  if (!name || !effectiveCategory || price === undefined || price === null) {
    return res
      .status(400)
      .json({ message: "name, category, and price are required" });
  }

  try {
    const [result] = await db.query(
      `INSERT INTO menu_item
        (name, category, description, price, calories, protein, carbs, fat,
         ingredients, dietary_tags, allergens, image_url, is_available)
       VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)`,
      [
        name,
        effectiveCategory,
        description || null,
        Number(price),
        calories ?? null,
        protein ?? null,
        carbs ?? null,
        fat ?? null,
        serializeArray(ingredients),
        serializeArray(dietary_tags),
        serializeArray(allergens),
        image_url || null,
        is_available === undefined ? 1 : is_available ? 1 : 0,
      ]
    );
    res.status(201).json({
      message: "Menu item created",
      data: { id: result.insertId },
    });
  } catch (err) {
    console.error("Admin create menu item error:", err);
    res.status(500).json({ message: "Error creating menu item" });
  }
});

router.put("/menu/:id", async (req, res) => {
  const { id } = req.params;
  const {
    name,
    category,
    section,
    description,
    price,
    calories,
    protein,
    carbs,
    fat,
    ingredients,
    dietary_tags,
    allergens,
    image_url,
    is_available,
  } = req.body;

  const effectiveCategory = category || section;

  if (!name || !effectiveCategory || price === undefined || price === null) {
    return res
      .status(400)
      .json({ message: "name, category, and price are required" });
  }

  try {
    const [result] = await db.query(
      `UPDATE menu_item SET
         name = ?, category = ?, description = ?, price = ?,
         calories = ?, protein = ?, carbs = ?, fat = ?,
         ingredients = ?, dietary_tags = ?, allergens = ?,
         image_url = ?, is_available = ?
       WHERE id = ?`,
      [
        name,
        effectiveCategory,
        description || null,
        Number(price),
        calories ?? null,
        protein ?? null,
        carbs ?? null,
        fat ?? null,
        serializeArray(ingredients),
        serializeArray(dietary_tags),
        serializeArray(allergens),
        image_url || null,
        is_available === undefined ? 1 : is_available ? 1 : 0,
        id,
      ]
    );
    if (result.affectedRows === 0) {
      return res.status(404).json({ message: "Menu item not found" });
    }
    res.json({ message: "Menu item updated", data: { id: Number(id) } });
  } catch (err) {
    console.error("Admin update menu item error:", err);
    res.status(500).json({ message: "Error updating menu item" });
  }
});

router.delete("/menu/:id", async (req, res) => {
  const { id } = req.params;
  try {
    const [result] = await db.query("DELETE FROM menu_item WHERE id = ?", [id]);
    if (result.affectedRows === 0) {
      return res.status(404).json({ message: "Menu item not found" });
    }
    res.json({ message: "Menu item deleted", data: { id: Number(id) } });
  } catch (err) {
    console.error("Admin delete menu item error:", err);
    res.status(500).json({ message: "Error deleting menu item" });
  }
});

router.put("/menu/:id/toggle", async (req, res) => {
  const { id } = req.params;
  try {
    const [rows] = await db.query(
      "SELECT is_available FROM menu_item WHERE id = ?",
      [id]
    );
    if (rows.length === 0) {
      return res.status(404).json({ message: "Menu item not found" });
    }
    const next = rows[0].is_available ? 0 : 1;
    await db.query("UPDATE menu_item SET is_available = ? WHERE id = ?", [
      next,
      id,
    ]);
    res.json({
      message: "Menu item availability toggled",
      data: { id: Number(id), is_available: next },
    });
  } catch (err) {
    console.error("Admin toggle menu item error:", err);
    res.status(500).json({ message: "Error toggling menu item" });
  }
});

/* =======================
   ORDERS
======================= */

router.get("/orders", async (req, res) => {
  try {
    const [rows] = await db.query(
      `SELECT
         o.id, o.user_id, o.status, o.total, o.subtotal, o.delivery_fee,
         o.delivery_address, o.delivery_time, o.payment_method,
         o.phone, o.created_at,
         u.full_name, u.email
       FROM orders o
       LEFT JOIN user u ON u.id = o.user_id
       ORDER BY o.id DESC`
    );
    res.json(rows);
  } catch (err) {
    console.error("Admin orders error:", err);
    res.status(500).json({ message: "Error fetching orders" });
  }
});

router.put("/orders/:id/status", async (req, res) => {
  const { id } = req.params;
  const { status } = req.body;

  if (!ORDER_STATUSES.includes(status)) {
    return res
      .status(400)
      .json({ message: "Invalid status", allowed: ORDER_STATUSES });
  }

  try {
    const [result] = await db.query(
      "UPDATE orders SET status = ? WHERE id = ?",
      [status, id]
    );
    if (result.affectedRows === 0) {
      return res.status(404).json({ message: "Order not found" });
    }

    // Keep order_tracking in sync so the customer's TrackOrderPage sees the new stage.
    await db.query(
      "INSERT INTO order_tracking (order_id, stage) VALUES (?, ?)",
      [id, status]
    );

    res.json({
      message: "Order status updated",
      data: { id: Number(id), status },
    });
  } catch (err) {
    console.error("Admin update order status error:", err);
    res.status(500).json({ message: "Error updating order status" });
  }
});

/* =======================
   CATERING
======================= */

router.get("/catering", async (req, res) => {
  try {
    const [rows] = await db.query(
      `SELECT
         c.id, c.user_id, c.event_type, c.guest_count, c.event_date,
         c.event_location, c.menu_preference, c.additional_notes,
         c.status, c.submitted_at, c.updated_at, c.cancelled_at,
         c.cancellation_reason, c.quoted_price, c.admin_notes,
         u.full_name, u.email
       FROM catering_request c
       LEFT JOIN user u ON u.id = c.user_id
       ORDER BY c.id DESC`
    );
    res.json(rows);
  } catch (err) {
    console.error("Admin catering error:", err);
    res.status(500).json({ message: "Error fetching catering requests" });
  }
});

router.put("/catering/:id/status", async (req, res) => {
  const { id } = req.params;
  const { status, admin_notes, quoted_price } = req.body;
  const adminId = req.user.id;

  if (status && !CATERING_STATUSES.includes(status)) {
    return res
      .status(400)
      .json({ message: "Invalid status", allowed: CATERING_STATUSES });
  }

  try {
    const [rows] = await db.query(
      "SELECT id, status FROM catering_request WHERE id = ?",
      [id]
    );
    if (rows.length === 0) {
      return res.status(404).json({ message: "Catering request not found" });
    }

    const previousStatus = rows[0].status;
    const nextStatus = status || previousStatus;

    const isCancellingNow =
      nextStatus === "cancelled" && previousStatus !== "cancelled";

    await db.query(
      `UPDATE catering_request
       SET status = ?,
           admin_notes = ?,
           quoted_price = ?,
           cancelled_at = CASE WHEN ? THEN NOW() ELSE cancelled_at END,
           updated_at = NOW()
       WHERE id = ?`,
      [
        nextStatus,
        admin_notes ?? null,
        quoted_price === undefined || quoted_price === null
          ? null
          : Number(quoted_price),
        isCancellingNow ? 1 : 0,
        id,
      ]
    );

    if (status && status !== previousStatus) {
      await db.query(
        `INSERT INTO catering_request_history
          (catering_request_id, previous_status, new_status, changed_by, note)
         VALUES (?, ?, ?, ?, ?)`,
        [id, previousStatus, nextStatus, adminId, admin_notes || null]
      );
    }

    res.json({
      message: "Catering request updated",
      data: { id: Number(id), status: nextStatus },
    });
  } catch (err) {
    console.error("Admin update catering error:", err);
    res.status(500).json({ message: "Error updating catering request" });
  }
});

/* =======================
   SUBSCRIPTIONS
======================= */

router.get("/subscriptions", async (req, res) => {
  try {
    const [rows] = await db.query(
      `SELECT
         s.id, s.user_id, s.plan_type, s.status, s.selection_mode,
         s.start_date, s.end_date, s.created_at,
         u.full_name, u.email
       FROM subscription s
       LEFT JOIN user u ON u.id = s.user_id
       ORDER BY s.id DESC`
    );
    res.json(rows);
  } catch (err) {
    console.error("Admin subscriptions error:", err);
    res.status(500).json({ message: "Error fetching subscriptions" });
  }
});

router.put("/subscriptions/:id/status", async (req, res) => {
  const { id } = req.params;
  const { status } = req.body;

  if (status !== "cancelled" && status !== "completed") {
    return res
      .status(400)
      .json({ message: "Status must be 'cancelled' or 'completed'" });
  }

  try {
    const [result] = await db.query(
      `UPDATE subscription
       SET status = ?
       WHERE id = ? AND status = 'active'`,
      [status, id]
    );
    if (result.affectedRows === 0) {
      return res
        .status(404)
        .json({ message: "Active subscription not found" });
    }
    res.json({
      message: "Subscription updated",
      data: { id: Number(id), status },
    });
  } catch (err) {
    console.error("Admin subscription status error:", err);
    res.status(500).json({ message: "Error updating subscription" });
  }
});

/* =======================
   REVIEWS
======================= */

router.get("/reviews", async (req, res) => {
  const { type } = req.query;
  const params = [];
  let where = "";

  if (type) {
    if (!REVIEW_TYPES.includes(type)) {
      return res
        .status(400)
        .json({ message: "Invalid review type", allowed: REVIEW_TYPES });
    }
    where = "WHERE r.review_type = ?";
    params.push(type);
  }

  try {
    const [rows] = await db.query(
      `SELECT
         r.id, r.review_type, r.rating, r.comment, r.created_at,
         r.menu_item_id, r.corporate_meal_id, r.catering_request_id,
         u.id AS user_id, u.full_name, u.email
       FROM review r
       LEFT JOIN user u ON u.id = r.user_id
       ${where}
       ORDER BY r.id DESC`,
      params
    );
    res.json(rows);
  } catch (err) {
    console.error("Admin reviews error:", err);
    res.status(500).json({ message: "Error fetching reviews" });
  }
});

router.delete("/reviews/:id", async (req, res) => {
  const { id } = req.params;
  try {
    const [result] = await db.query("DELETE FROM review WHERE id = ?", [id]);
    if (result.affectedRows === 0) {
      return res.status(404).json({ message: "Review not found" });
    }
    res.json({ message: "Review deleted", data: { id: Number(id) } });
  } catch (err) {
    console.error("Admin delete review error:", err);
    res.status(500).json({ message: "Error deleting review" });
  }
});

router.get("/corporate", async (req, res) => {
  try {
    const [rows] = await db.query(
      `SELECT
         r.id, r.review_type, r.rating, r.comment, r.created_at,
         r.corporate_meal_id,
         u.id AS user_id, u.full_name, u.email
       FROM review r
       LEFT JOIN user u ON u.id = r.user_id
       WHERE r.review_type = 'corporate_meal'
       ORDER BY r.id DESC`
    );
    res.json(rows);
  } catch (err) {
    console.error("Admin corporate reviews error:", err);
    res.status(500).json({ message: "Error fetching corporate reviews" });
  }
});

/* =======================
   USERS
======================= */

router.get("/users", async (req, res) => {
  try {
    const [rows] = await db.query(
      `SELECT id, full_name, email, role, is_active, created_at
       FROM user
       ORDER BY id DESC`
    );
    res.json(rows);
  } catch (err) {
    console.error("Admin users error:", err);
    res.status(500).json({ message: "Error fetching users" });
  }
});

router.put("/users/:id/status", async (req, res) => {
  const { id } = req.params;
  try {
    const [rows] = await db.query(
      "SELECT is_active FROM user WHERE id = ?",
      [id]
    );
    if (rows.length === 0) {
      return res.status(404).json({ message: "User not found" });
    }
    const next = rows[0].is_active ? 0 : 1;
    await db.query("UPDATE user SET is_active = ? WHERE id = ?", [next, id]);
    res.json({
      message: "User status toggled",
      data: { id: Number(id), is_active: next },
    });
  } catch (err) {
    console.error("Admin toggle user status error:", err);
    res.status(500).json({ message: "Error toggling user status" });
  }
});

module.exports = router;
