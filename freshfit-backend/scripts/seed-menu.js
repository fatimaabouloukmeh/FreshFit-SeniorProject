require("dotenv").config({ path: require("path").join(__dirname, "..", ".env") });
const path = require("path");
const db = require("../config/db");

(async () => {
  const menuItemsPath = path.resolve(
    __dirname,
    "..",
    "..",
    "Fresh-Fit-frontend",
    "src",
    "Data",
    "menuItems.js"
  );
  const { default: items } = await import("file:///" + menuItemsPath.replace(/\\/g, "/"));

  console.log(`Loaded ${items.length} items from menuItems.js`);

  const [cols] = await db.query(
    "SHOW COLUMNS FROM menu_item LIKE 'ingredients'"
  );
  if (cols.length === 0) {
    console.log("Adding ingredients column...");
    await db.query("ALTER TABLE menu_item ADD COLUMN ingredients LONGTEXT NULL");
  }

  await db.query("SET FOREIGN_KEY_CHECKS=0");
  await db.query("DELETE FROM cart_item");
  await db.query("DELETE FROM order_item");
  await db.query("DELETE FROM favorite");
  await db.query("DELETE FROM review");
  await db.query("DELETE FROM menu_item");
  await db.query("ALTER TABLE menu_item AUTO_INCREMENT = 1");
  await db.query("SET FOREIGN_KEY_CHECKS=1");
  console.log("Cleared menu_item and dependent rows.");

  const sql = `INSERT INTO menu_item
    (id, name, category, description, price, calories, protein, carbs, fat,
     image_url, dietary_type, is_available, dietary_tags, allergens, ingredients)
    VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, 1, ?, ?, ?)`;

  let inserted = 0;
  for (const it of items) {
    const dietaryType = Array.isArray(it.dietary_tags) && it.dietary_tags.length
      ? it.dietary_tags[0]
      : null;
    await db.query(sql, [
      it.id,
      it.name,
      it.section,
      it.description,
      it.price,
      it.calories,
      it.protein,
      it.carbs,
      it.fat,
      it.image,
      dietaryType,
      JSON.stringify(it.dietary_tags || []),
      JSON.stringify(it.allergens || []),
      JSON.stringify(it.ingredients || []),
    ]);
    inserted++;
  }

  console.log(`Inserted ${inserted} menu items.`);

  const [counts] = await db.query(
    "SELECT category, COUNT(*) AS n FROM menu_item GROUP BY category ORDER BY category"
  );
  console.table(counts);

  await db.end();
})().catch((err) => {
  console.error(err);
  process.exit(1);
});
