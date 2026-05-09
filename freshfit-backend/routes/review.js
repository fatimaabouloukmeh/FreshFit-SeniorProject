const express = require("express");
const router = express.Router();
const db = require("../config/db");
const verifyToken = require("../middleware/auth");

// ADD REVIEW — single, unified handler (no more duplicate POST /)
router.post("/", verifyToken, async (req, res) => {
  const user_id = req.user.id;

  const {
    review_type,
    menu_item_id,
    corporate_meal_id,
    rating,
    comment,
  } = req.body;

  try {
    if (!rating || rating < 1 || rating > 5) {
      return res
        .status(400)
        .json({ message: "rating must be between 1 and 5" });
    }

    if (!menu_item_id && !corporate_meal_id) {
      return res
        .status(400)
        .json({ message: "menu_item_id or corporate_meal_id is required" });
    }

    await db.query(
      `INSERT INTO review
      (user_id, review_type, menu_item_id, corporate_meal_id, rating, comment)
      VALUES (?, ?, ?, ?, ?, ?)`,
      [
        user_id,
        review_type || (menu_item_id ? "menu_item" : "corporate_meal"),
        menu_item_id || null,
        corporate_meal_id || null,
        rating,
        comment || null,
      ]
    );

    res.json({ message: "Review added successfully" });
  } catch (err) {
    console.error("Add review error:", err);
    res.status(500).json({ message: "Error adding review" });
  }
});

// GET REVIEWS FOR MENU ITEM
router.get("/:menu_item_id", async (req, res) => {
  const { menu_item_id } = req.params;

  try {
    const [reviews] = await db.query(
      `SELECT
        review.id,
        review.rating,
        review.comment,
        review.created_at,
        user.full_name
      FROM review
      JOIN user ON review.user_id = user.id
      WHERE review.menu_item_id = ?
      ORDER BY review.id DESC`,
      [menu_item_id]
    );

    res.json(reviews);
  } catch (err) {
    console.error("Get reviews error:", err);
    res.status(500).json({ message: "Error fetching reviews" });
  }
});

// DELETE REVIEW (verifies ownership)
router.delete("/:id", verifyToken, async (req, res) => {
  const user_id = req.user.id;
  const review_id = req.params.id;

  try {
    await db.query("DELETE FROM review WHERE id = ? AND user_id = ?", [
      review_id,
      user_id,
    ]);

    res.json({ message: "Review deleted successfully" });
  } catch (err) {
    console.error("Delete review error:", err);
    res.status(500).json({ message: "Error deleting review" });
  }
});

module.exports = router;
