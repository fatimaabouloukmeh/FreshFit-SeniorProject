const express = require("express");
const db = require("../config/db");
const verifyToken = require("../middleware/auth");

const router = express.Router();

// Helper: get-or-create cart for a user
const getOrCreateCart = async (user_id) => {
  const [rows] = await db.query("SELECT id FROM cart WHERE user_id = ?", [
    user_id,
  ]);
  if (rows.length > 0) return rows[0].id;
  const [created] = await db.query("INSERT INTO cart (user_id) VALUES (?)", [
    user_id,
  ]);
  return created.insertId;
};

// ADD TO CART (merges with existing line for the same menu_item)
router.post("/add", verifyToken, async (req, res) => {
  const { menu_item_id, quantity } = req.body;
  const user_id = req.user.id;

  try {
    if (!menu_item_id) {
      return res.status(400).json({ message: "menu_item_id is required" });
    }

    const cartId = await getOrCreateCart(user_id);
    const qty = Number(quantity) > 0 ? Number(quantity) : 1;

    const [existing] = await db.query(
      "SELECT id, quantity FROM cart_item WHERE cart_id = ? AND menu_item_id = ?",
      [cartId, menu_item_id]
    );

    if (existing.length > 0) {
      await db.query(
        "UPDATE cart_item SET quantity = quantity + ? WHERE id = ?",
        [qty, existing[0].id]
      );
    } else {
      await db.query(
        "INSERT INTO cart_item (cart_id, menu_item_id, quantity) VALUES (?, ?, ?)",
        [cartId, menu_item_id, qty]
      );
    }

    res.json({ message: "Item added to cart successfully" });
  } catch (err) {
    console.error("Add to cart error:", err);
    res.status(500).json({ message: "Error adding item" });
  }
});

// VIEW CART (uses token user; URL :user_id is ignored for safety)
router.get("/:user_id", verifyToken, async (req, res) => {
  const user_id = req.user.id;

  try {
    const [cartItems] = await db.query(
      `SELECT
        cart_item.id,
        cart_item.menu_item_id,
        menu_item.name,
        menu_item.price,
        menu_item.image_url,
        cart_item.quantity
      FROM cart
      JOIN cart_item ON cart.id = cart_item.cart_id
      JOIN menu_item ON cart_item.menu_item_id = menu_item.id
      WHERE cart.user_id = ?`,
      [user_id]
    );

    res.json(cartItems);
  } catch (err) {
    console.error("View cart error:", err);
    res.status(500).json({ message: "Error fetching cart" });
  }
});

// UPDATE CART (verifies the cart_item belongs to the caller)
router.put("/update", verifyToken, async (req, res) => {
  const { cart_item_id, quantity } = req.body;
  const user_id = req.user.id;

  try {
    const [check] = await db.query(
      `SELECT cart_item.id
       FROM cart_item
       JOIN cart ON cart.id = cart_item.cart_id
       WHERE cart_item.id = ? AND cart.user_id = ?`,
      [cart_item_id, user_id]
    );

    if (check.length === 0) {
      return res.status(404).json({ message: "Cart item not found" });
    }

    if (Number(quantity) <= 0) {
      await db.query("DELETE FROM cart_item WHERE id = ?", [cart_item_id]);
    } else {
      await db.query("UPDATE cart_item SET quantity = ? WHERE id = ?", [
        quantity,
        cart_item_id,
      ]);
    }

    res.json({ message: "Cart updated successfully" });
  } catch (err) {
    console.error("Update cart error:", err);
    res.status(500).json({ message: "Error updating cart" });
  }
});

// REMOVE FROM CART (verifies ownership)
router.delete("/remove/:id", verifyToken, async (req, res) => {
  const itemId = req.params.id;
  const user_id = req.user.id;

  try {
    const [result] = await db.query(
      `DELETE cart_item
       FROM cart_item
       JOIN cart ON cart.id = cart_item.cart_id
       WHERE cart_item.id = ? AND cart.user_id = ?`,
      [itemId, user_id]
    );

    if (result.affectedRows === 0) {
      return res.status(404).json({ message: "Cart item not found" });
    }

    res.json({ message: "Item removed from cart successfully" });
  } catch (err) {
    console.error("Remove cart error:", err);
    res.status(500).json({ message: "Error removing item" });
  }
});

module.exports = router;
