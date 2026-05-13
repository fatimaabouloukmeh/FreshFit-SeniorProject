const express = require("express");
const router = express.Router();
const db = require("../config/db");
const verifyToken = require("../middleware/auth");

const VALID_TYPES = ["general", "item", "catering", "corporate_meal"];

// ADD A REVIEW — handles item / catering / corporate_meal / general.
// For a catering request the review is one-per-user-per-request (re-submitting
// updates it). Ownership of the catering request is verified.
router.post("/", verifyToken, async (req, res) => {
  const user_id = req.user.id;
  const {
    menu_item_id,
    corporate_meal_id,
    catering_request_id,
    rating,
    comment,
  } = req.body;

  // Explicit review_type wins; otherwise infer it from what was sent.
  const review_type = VALID_TYPES.includes(req.body.review_type)
    ? req.body.review_type
    : catering_request_id
    ? "catering"
    : menu_item_id
    ? "item"
    : corporate_meal_id
    ? "corporate_meal"
    : "general";

  try {
    if (!rating || rating < 1 || rating > 5) {
      return res
        .status(400)
        .json({ message: "rating must be between 1 and 5" });
    }

    if (review_type === "item" && !menu_item_id) {
      return res
        .status(400)
        .json({ message: "menu_item_id is required for an item review" });
    }

    if (review_type === "catering") {
      if (!catering_request_id) {
        return res.status(400).json({
          message: "catering_request_id is required for a catering review",
        });
      }

      const [[owned]] = await db.query(
        "SELECT id FROM catering_request WHERE id = ? AND user_id = ?",
        [catering_request_id, user_id]
      );
      if (!owned) {
        return res.status(404).json({ message: "Catering request not found" });
      }

      // One review per user per catering request — update it if it exists.
      const [[existing]] = await db.query(
        `SELECT id FROM review
         WHERE review_type = 'catering' AND catering_request_id = ? AND user_id = ?`,
        [catering_request_id, user_id]
      );
      if (existing) {
        await db.query("UPDATE review SET rating = ?, comment = ? WHERE id = ?", [
          rating,
          comment || null,
          existing.id,
        ]);
        return res.json({ message: "Review updated", id: existing.id });
      }
    }

    const [result] = await db.query(
      `INSERT INTO review
        (user_id, review_type, menu_item_id, corporate_meal_id, catering_request_id, rating, comment)
       VALUES (?, ?, ?, ?, ?, ?, ?)`,
      [
        user_id,
        review_type,
        review_type === "item" ? menu_item_id : null,
        review_type === "corporate_meal" ? corporate_meal_id || null : null,
        review_type === "catering" ? catering_request_id : null,
        rating,
        comment || null,
      ]
    );

    res.json({ message: "Review added successfully", id: result.insertId });
  } catch (err) {
    console.error("Add review error:", err);
    res.status(500).json({ message: "Error adding review" });
  }
});

// GET REVIEWS FOR A CATERING REQUEST (owner only).
// Defined before "/:menu_item_id" so the segment isn't swallowed by it.
router.get("/catering/:catering_request_id", verifyToken, async (req, res) => {
  const user_id = req.user.id;
  const { catering_request_id } = req.params;

  try {
    const [[owned]] = await db.query(
      "SELECT id FROM catering_request WHERE id = ? AND user_id = ?",
      [catering_request_id, user_id]
    );
    if (!owned) {
      return res.status(404).json({ message: "Catering request not found" });
    }

    const [reviews] = await db.query(
      `SELECT
        review.id,
        review.rating,
        review.comment,
        review.created_at,
        review.user_id,
        user.full_name
      FROM review
      JOIN user ON review.user_id = user.id
      WHERE review.review_type = 'catering' AND review.catering_request_id = ?
      ORDER BY review.id DESC`,
      [catering_request_id]
    );

    res.json(reviews);
  } catch (err) {
    console.error("Get catering reviews error:", err);
    res.status(500).json({ message: "Error fetching reviews" });
  }
});

// GET REVIEWS FOR A MENU ITEM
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
