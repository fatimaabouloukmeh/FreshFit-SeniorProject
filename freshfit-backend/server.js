require("dotenv").config();
const express = require("express");
const cors = require("cors");

const authRoutes = require("./routes/auth");
const menuRoutes = require("./routes/menu");
const cartRoutes = require("./routes/cart");
const orderRoutes = require("./routes/order");
const profileRoutes = require("./routes/profile");
const favoriteRoutes = require("./routes/favorite");
const reviewRoutes = require("./routes/review");
const dietaryRoutes = require("./routes/dietary");
const couponRoutes = require("./routes/coupon");
const subscriptionRoutes = require("./routes/subscription");
const cateringRoutes = require("./routes/catering");
const loyaltyRoutes = require("./routes/loyalty");

const app = express();

// FRONTEND_URL can be a single origin or a comma-separated list. Defaults
// cover local Vite (5173) and the deployed Vercel frontend so the API is
// usable without per-environment Render config.
const allowedOrigins = (
  process.env.FRONTEND_URL ||
  "http://localhost:5173,https://fresh-fit-frontend.vercel.app"
)
  .split(",")
  .map((s) => s.trim())
  .filter(Boolean);

app.use(
  cors({
    origin: (origin, cb) => {
      // No origin = same-origin / curl / server-to-server — allow.
      if (!origin) return cb(null, true);
      if (allowedOrigins.includes(origin)) return cb(null, true);
      return cb(new Error(`CORS: origin ${origin} not allowed`), false);
    },
    credentials: true,
  })
);
app.use(express.json());

app.get("/", (req, res) => {
  res.send("API is running...");
});

// All routes under a single /api prefix for consistency.
app.use("/api/auth", authRoutes);
app.use("/api/menu", menuRoutes);
app.use("/api/cart", cartRoutes);
app.use("/api/order", orderRoutes);
app.use("/api/profile", profileRoutes);
app.use("/api/favorite", favoriteRoutes);
app.use("/api/review", reviewRoutes);
app.use("/api/dietary", dietaryRoutes);
app.use("/api/coupon", couponRoutes);
app.use("/api/catering", cateringRoutes);
app.use("/api/subscriptions", subscriptionRoutes);
app.use("/api/loyalty", loyaltyRoutes);

const PORT = process.env.PORT || 5000;

app.listen(PORT, () => {
  console.log(`Server running on port ${PORT}`);
});
