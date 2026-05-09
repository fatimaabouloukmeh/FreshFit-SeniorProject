const express = require("express");
const router = express.Router();
const db = require("../config/db");
const auth = require("../middleware/auth");

const DAILY_SECTIONS = ["Breakfast", "Salads", "Soups", "Main Course", "Snacks"];

const planConfig = (plan_type) => {
  if (plan_type === "weekly") {
    return { days: 7, weeks: 1, dessertCount: 1 };
  }
  if (plan_type === "monthly") {
    return { days: 28, weeks: 4, dessertCount: 4 };
  }
  return null;
};

// Build random slot list for "auto" mode using available menu items.
async function buildAutoItems(plan_type) {
  const cfg = planConfig(plan_type);
  const [rows] = await db.query(
    "SELECT id, category FROM menu_item WHERE is_available = 1"
  );
  const bySection = {};
  for (const row of rows) {
    if (!bySection[row.category]) bySection[row.category] = [];
    bySection[row.category].push(row.id);
  }

  const pick = (section) => {
    const pool = bySection[section] || [];
    if (pool.length === 0) return null;
    return pool[Math.floor(Math.random() * pool.length)];
  };

  const items = [];
  for (let day = 1; day <= cfg.days; day++) {
    for (const section of DAILY_SECTIONS) {
      const id = pick(section);
      if (id) items.push({ menu_item_id: id, day_index: day, section, quantity: 1 });
    }
  }
  for (let w = 1; w <= cfg.weeks; w++) {
    const id = pick("Desserts");
    if (id) items.push({ menu_item_id: id, day_index: w * 7, section: "Desserts", quantity: 1 });
  }
  return items;
}

function validateCustomItems(items, plan_type) {
  const cfg = planConfig(plan_type);
  if (!Array.isArray(items) || items.length === 0) {
    return "items must be a non-empty array";
  }
  for (const it of items) {
    if (!it.menu_item_id || !it.section) {
      return "Each item must include menu_item_id and section";
    }
    if (it.day_index != null && (it.day_index < 1 || it.day_index > cfg.days)) {
      return `day_index must be between 1 and ${cfg.days}`;
    }
  }
  return null;
}

// CREATE SUBSCRIPTION
router.post("/", auth, async (req, res) => {
  const userId = req.user.id;
  const { plan_type, start_date, selection_mode = "custom", items } = req.body;

  try {
    if (!plan_type || !start_date) {
      return res
        .status(400)
        .json({ message: "plan_type and start_date are required" });
    }

    const cfg = planConfig(plan_type);
    if (!cfg) {
      return res
        .status(400)
        .json({ message: "plan_type must be weekly or monthly" });
    }

    if (selection_mode !== "custom" && selection_mode !== "auto") {
      return res
        .status(400)
        .json({ message: "selection_mode must be 'custom' or 'auto'" });
    }

    const [activeRows] = await db.query(
      `SELECT id, plan_type FROM subscription
       WHERE user_id = ? AND status = 'active'
       LIMIT 1`,
      [userId]
    );
    if (activeRows.length > 0) {
      return res.status(409).json({
        message:
          "You already have an active subscription. Cancel it before subscribing to another plan.",
        activeSubscriptionId: activeRows[0].id,
      });
    }

    const start = new Date(start_date);
    if (isNaN(start.getTime())) {
      return res.status(400).json({ message: "Invalid start_date" });
    }
    const end = new Date(start);
    end.setDate(start.getDate() + cfg.days);
    const end_date = end.toISOString().split("T")[0];

    let resolvedItems;
    if (selection_mode === "auto") {
      resolvedItems = await buildAutoItems(plan_type);
    } else {
      const err = validateCustomItems(items, plan_type);
      if (err) return res.status(400).json({ message: err });
      resolvedItems = items;
    }

    const [result] = await db.query(
      `INSERT INTO subscription
        (user_id, plan_type, start_date, end_date, status, selection_mode)
       VALUES (?, ?, ?, ?, 'active', ?)`,
      [userId, plan_type, start_date, end_date, selection_mode]
    );
    const subscriptionId = result.insertId;

    for (const it of resolvedItems) {
      await db.query(
        `INSERT INTO subscription_item
          (subscription_id, menu_item_id, quantity, day_index, section)
         VALUES (?, ?, ?, ?, ?)`,
        [
          subscriptionId,
          it.menu_item_id,
          it.quantity || 1,
          it.day_index ?? null,
          it.section || null,
        ]
      );
    }

    res.status(201).json({
      message: "Subscription created successfully",
      subscriptionId,
      plan_type,
      start_date,
      end_date,
      selection_mode,
      status: "active",
    });
  } catch (error) {
    console.error(error);
    res.status(500).json({ message: "Error creating subscription" });
  }
});

// GET MY SUBSCRIPTIONS (list)
router.get("/my", auth, async (req, res) => {
  const userId = req.user.id;

  try {
    const [subscriptions] = await db.query(
      `SELECT id, user_id, plan_type, status, selection_mode, start_date, end_date, created_at
       FROM subscription WHERE user_id = ? ORDER BY id DESC`,
      [userId]
    );

    res.json(subscriptions);
  } catch (error) {
    console.error(error);
    res.status(500).json({ message: "Error fetching subscriptions" });
  }
});

// GET ONE SUBSCRIPTION + ITEMS
router.get("/:id", auth, async (req, res) => {
  const userId = req.user.id;
  const subscriptionId = req.params.id;

  try {
    const [subs] = await db.query(
      `SELECT id, user_id, plan_type, status, selection_mode, start_date, end_date, created_at
       FROM subscription
       WHERE id = ? AND user_id = ?`,
      [subscriptionId, userId]
    );

    if (subs.length === 0) {
      return res.status(404).json({ message: "Subscription not found" });
    }

    const [items] = await db.query(
      `SELECT
         si.id            AS subscription_item_id,
         si.menu_item_id,
         si.quantity,
         si.day_index,
         si.section,
         m.name           AS item_name,
         m.price,
         m.image_url
       FROM subscription_item si
       LEFT JOIN menu_item m ON si.menu_item_id = m.id
       WHERE si.subscription_id = ?
       ORDER BY si.day_index ASC, FIELD(si.section,'Breakfast','Salads','Soups','Main Course','Snacks','Desserts')`,
      [subscriptionId]
    );

    res.json({ ...subs[0], items });
  } catch (error) {
    console.error(error);
    res.status(500).json({ message: "Error fetching subscription" });
  }
});

// REPLACE ITEMS — only allowed for active custom subscriptions
router.put("/:id/items", auth, async (req, res) => {
  const userId = req.user.id;
  const subscriptionId = req.params.id;
  const { items } = req.body;

  try {
    const [rows] = await db.query(
      `SELECT id, plan_type, status, selection_mode
       FROM subscription
       WHERE id = ? AND user_id = ?`,
      [subscriptionId, userId]
    );

    if (rows.length === 0) {
      return res.status(404).json({ message: "Subscription not found" });
    }
    const sub = rows[0];
    if (sub.status !== "active") {
      return res
        .status(409)
        .json({ message: `Cannot edit a ${sub.status} subscription` });
    }
    if (sub.selection_mode !== "custom") {
      return res
        .status(409)
        .json({ message: "Auto subscriptions cannot be edited" });
    }

    const err = validateCustomItems(items, sub.plan_type);
    if (err) return res.status(400).json({ message: err });

    await db.query(
      `DELETE FROM subscription_item WHERE subscription_id = ?`,
      [subscriptionId]
    );

    for (const it of items) {
      await db.query(
        `INSERT INTO subscription_item
          (subscription_id, menu_item_id, quantity, day_index, section)
         VALUES (?, ?, ?, ?, ?)`,
        [
          subscriptionId,
          it.menu_item_id,
          it.quantity || 1,
          it.day_index ?? null,
          it.section || null,
        ]
      );
    }

    res.json({ message: "Subscription items updated" });
  } catch (error) {
    console.error(error);
    res.status(500).json({ message: "Error updating subscription items" });
  }
});

// CANCEL SUBSCRIPTION
router.put("/:id/cancel", auth, async (req, res) => {
  const userId = req.user.id;
  const subscriptionId = req.params.id;

  try {
    const [result] = await db.query(
      `UPDATE subscription
       SET status = 'cancelled'
       WHERE id = ? AND user_id = ? AND status = 'active'`,
      [subscriptionId, userId]
    );

    if (result.affectedRows === 0) {
      return res
        .status(404)
        .json({ message: "Active subscription not found" });
    }

    res.json({ message: "Subscription cancelled successfully" });
  } catch (error) {
    console.error(error);
    res.status(500).json({ message: "Error cancelling subscription" });
  }
});

module.exports = router;
