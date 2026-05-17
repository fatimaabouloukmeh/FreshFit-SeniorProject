-- Run this against the freshfit database (Railway or local).
--
-- 1. Adds the `role` column used by the admin panel.
-- 2. Adds `is_active` so admins can deactivate user accounts (Task 4D users page).
-- 3. Seeds an admin account.
--
-- The bcrypt hash below is for the password "AdminPassword123" generated with
-- bcrypt.hashSync('AdminPassword123', 10). Change it before going to production.

ALTER TABLE `user`
  ADD COLUMN `role` ENUM('customer', 'admin') NOT NULL DEFAULT 'customer';

ALTER TABLE `user`
  ADD COLUMN `is_active` TINYINT(1) NOT NULL DEFAULT 1;

INSERT INTO `user` (full_name, email, password_hash, role, is_active)
VALUES (
  'Admin',
  'admin@freshfit.com',
  '$2b$10$7mFYy7HFXitQOMahaPMnXO0fh6IxlA0DNscglqC4XdATJ6FIB5ftK',
  'admin',
  1
);
