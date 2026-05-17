const express = require("express");
const db = require("../config/db");
const verifyToken = require("../middleware/auth");

const router = express.Router();

// ALL MENU — cached for 5 minutes; the menu changes rarely.
router.get("/", async (req, res) => {
  try {
    const [items] = await db.query("SELECT *, category AS section FROM menu_item WHERE is_available = 1");
    res.set("Cache-Control", "public, max-age=300");
    res.json(items);
  } catch (err) {
    console.error("Menu error:", err);
    res.status(500).json({ message: "Error fetching menu" });
  }
});

// PERSONALIZED MENU
router.get("/personalized", verifyToken, async (req, res) => {
  const user_id = req.user.id;

  try {
    const [profile] = await db.query(
      "SELECT diet_type FROM dietary_profile WHERE user_id = ?",
      [user_id]
    );

    const [userAllergies] = await db.query(
      `SELECT allergies.name
       FROM user_allergies
       JOIN allergies ON user_allergies.allergy_id = allergies.id
       WHERE user_allergies.user_id = ?`,
      [user_id]
    );

    const dietType = profile.length > 0 ? profile[0].diet_type : null;
    const allergyNames = userAllergies.map((item) => item.name);

    const [items] = await db.query(
      "SELECT *, category AS section FROM menu_item WHERE is_available = 1"
    );

    const parseJSON = (v) => {
      if (Array.isArray(v)) return v;
      if (typeof v !== "string") return [];
      try { return JSON.parse(v); } catch { return []; }
    };

    const filteredItems = items.filter((item) => {
      const dietaryTags = parseJSON(item.dietary_tags);
      const allergens = parseJSON(item.allergens);

      const matchesDiet = !dietType || dietaryTags.includes(dietType);
      const hasAllergy = allergyNames.some((a) => allergens.includes(a));

      return matchesDiet && !hasAllergy;
    });

    res.json(filteredItems);
  } catch (err) {
    console.error("Personalized menu error:", err);
    res.status(500).json({ message: "Error fetching personalized menu" });
  }
});

module.exports = router;