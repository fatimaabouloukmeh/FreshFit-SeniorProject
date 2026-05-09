const express = require("express");
const router = express.Router();
const db = require("../config/db");
const verifyToken = require("../middleware/auth");

// ADD FAVORITE (idempotent)
router.post("/", verifyToken, async (req, res) => {
  const user_id = req.user.id;
  const { menu_item_id } = req.body;

  try {
    if (!menu_item_id) {
      return res.status(400).json({ message: "menu_item_id is required" });
    }

    const [existing] = await db.query(
      "SELECT id FROM favorite WHERE user_id = ? AND menu_item_id = ?",
      [user_id, menu_item_id]
    );

    if (existing.length > 0) {
      return res.json({ message: "Already in favorites" });
    }

    await db.query(
      "INSERT INTO favorite (user_id, menu_item_id) VALUES (?, ?)",
      [user_id, menu_item_id]
    );

    res.json({ message: "Item added to favorites" });
  } catch (err) {
    console.error("Add favorite error:", err);
    res.status(500).json({ message: "Error adding favorite" });
  }
});

// GET FAVORITES
router.get("/", verifyToken, async (req, res) => {
  const user_id = req.user.id;

  try {
    const [favorites] = await db.query(
      `SELECT
        favorite.id,
        favorite.menu_item_id,
        menu_item.name,
        menu_item.description,
        menu_item.price,
        menu_item.image_url
      FROM favorite
      JOIN menu_item ON favorite.menu_item_id = menu_item.id
      WHERE favorite.user_id = ?`,
      [user_id]
    );

    res.json(favorites);
  } catch (err) {
    console.error("Get favorites error:", err);
    res.status(500).json({ message: "Error fetching favorites" });
  }
});

// REMOVE FAVORITE
router.delete("/:id", verifyToken, async (req, res) => {
  const user_id = req.user.id;
  const favorite_id = req.params.id;

  try {
    await db.query("DELETE FROM favorite WHERE id = ? AND user_id = ?", [
      favorite_id,
      user_id,
    ]);

    res.json({ message: "Favorite removed" });
  } catch (err) {
    console.error("Remove favorite error:", err);
    res.status(500).json({ message: "Error removing favorite" });
  }
});

module.exports = router;
