# Fresh & Fit

A full-stack healthy-meal ordering and subscription web app built as a senior project.

Customers can browse a 64-item menu filtered by allergies and diet style, place orders, manage favorites and loyalty points, request event catering, and subscribe to weekly or monthly meal plans with per-day customization.

## Features

- **Personalized menu** — items filtered by user allergies and chosen diet style (Keto, Vegan, Vegetarian, High Protein, Low Calorie, Balanced, Pescatarian, Gluten-Free, Low Carb, Mediterranean).
- **Authentication** — JWT login/signup with bcrypt-hashed passwords and a working forgot-password flow (Mailtrap SMTP).
- **Cart, checkout, and order tracking** with status timeline.
- **Favorites and reviews** — rate (1–5) and comment on menu items, on a catering request (once approved/completed), and leave feedback on the corporate-meals program.
- **Coupons and loyalty points** redeemable at checkout.
- **Event catering** — submit, edit, and cancel requests; full request history with status timeline.
- **Subscriptions** — weekly (7 days × 5 items + 1 dessert) or monthly (28 days × 5 items + 4 desserts) plans. Choose every meal manually or let the system auto-fill. One active subscription at a time. Edit items or cancel any time.
- **Dietary preferences profile** that drives the personalized menu.

## Tech Stack

**Frontend** — React 19, React Router 7, Vite 8, Tailwind CSS 4, lucide-react icons.
**Backend** — Node.js, Express 5, MySQL 2 (XAMPP / phpMyAdmin), bcrypt, jsonwebtoken, nodemailer.
**Database** — MySQL via XAMPP. Schema dump at [fresh_fit_db.sql](fresh_fit_db.sql).

## Project Structure

```
Fresh-Fit-frontend/         React + Vite frontend (port 5173) — pure API client
freshfit-backend/           Express API (port 5000)
freshfit-backend/data/menuItems.js   menu source of truth (re-seeded via scripts/seed-menu.js)
fresh_fit_db.sql            phpMyAdmin export — full schema and seed data
```

## Setup

### 1. Database
1. Start XAMPP, ensure MySQL is running.
2. Open phpMyAdmin → create a database named `fresh_fit_db`.
3. Select it → **Import** → choose `fresh_fit_db.sql` → Go.

### 2. Backend
```bash
cd freshfit-backend
npm install
cp .env.example .env
# Edit .env: fill in JWT_SECRET and (optional) Mailtrap SMTP credentials
node server.js
```
Runs on http://localhost:5000.

### 3. Frontend
```bash
cd Fresh-Fit-frontend
npm install
npm run dev
```
Runs on http://localhost:5173.

### 4. Seed the menu (optional — already in the SQL dump)
The menu's source of truth is [`freshfit-backend/data/menuItems.js`](freshfit-backend/data/menuItems.js).
If you cleared `menu_item` (or edited that file) and want to re-seed it:
```bash
cd freshfit-backend
node scripts/seed-menu.js
```

## Environment Variables (backend)

See [freshfit-backend/.env.example](freshfit-backend/.env.example) for all required keys: `JWT_SECRET`, `DB_*`, `FRONTEND_URL`, `SMTP_*`. The SMTP block is optional — without it, the forgot-password endpoint falls back to demo mode and returns the reset token in the response so the UI can still complete the flow.
