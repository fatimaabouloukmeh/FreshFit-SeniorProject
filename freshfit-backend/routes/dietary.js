const express = require("express");
const router = express.Router();
const db = require("../config/db");
const verifyToken = require("../middleware/auth");

// GET ALL ALLERGIES
router.get("/allergies", async (req, res) => {
  try {
    const [allergies] = await db.query("SELECT * FROM allergies");
    res.json(allergies);
  } catch (err) {
    console.error(err);
    res.status(500).json({ message: "Error fetching allergies" });
  }
});

// SAVE OR UPDATE DIETARY PROFILE
router.post("/", verifyToken, async (req, res) => {
  const user_id = req.user.id;
  const { diet_type, allergies } = req.body;

  try {
    await db.query(
      `INSERT INTO dietary_profile (user_id, diet_type)
       VALUES (?, ?)
       ON DUPLICATE KEY UPDATE diet_type = VALUES(diet_type)`,
      [user_id, diet_type]
    );

    await db.query("DELETE FROM user_allergies WHERE user_id = ?", [user_id]);

    if (allergies && allergies.length > 0) {
      for (const allergy_id of allergies) {
        await db.query(
          "INSERT INTO user_allergies (user_id, allergy_id) VALUES (?, ?)",
          [user_id, allergy_id]
        );
      }
    }

    res.json({ message: "Dietary profile saved successfully" });
  } catch (err) {
    console.error(err);
    res.status(500).json({ message: "Error saving dietary profile" });
  }
});

// GET USER DIETARY PROFILE
router.get("/", verifyToken, async (req, res) => {
  const user_id = req.user.id;

  try {
    const [profile] = await db.query(
      "SELECT diet_type FROM dietary_profile WHERE user_id = ?",
      [user_id]
    );

    const [userAllergies] = await db.query(
      `SELECT allergies.id, allergies.name
       FROM user_allergies
       JOIN allergies ON user_allergies.allergy_id = allergies.id
       WHERE user_allergies.user_id = ?`,
      [user_id]
    );

    res.json({
      diet_type: profile.length > 0 ? profile[0].diet_type : null,
      allergies: userAllergies,
    });
  } catch (err) {
    console.error(err);
    res.status(500).json({ message: "Error fetching dietary profile" });
  }
});

module.exports = router;