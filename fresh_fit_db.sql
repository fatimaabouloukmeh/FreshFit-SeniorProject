-- phpMyAdmin SQL Dump
-- version 5.2.1
-- https://www.phpmyadmin.net/
--
-- Host: 127.0.0.1
-- Generation Time: May 15, 2026 at 12:04 AM
-- Server version: 10.4.32-MariaDB
-- PHP Version: 8.2.12

SET SQL_MODE = "NO_AUTO_VALUE_ON_ZERO";
START TRANSACTION;
SET time_zone = "+00:00";


/*!40101 SET @OLD_CHARACTER_SET_CLIENT=@@CHARACTER_SET_CLIENT */;
/*!40101 SET @OLD_CHARACTER_SET_RESULTS=@@CHARACTER_SET_RESULTS */;
/*!40101 SET @OLD_COLLATION_CONNECTION=@@COLLATION_CONNECTION */;
/*!40101 SET NAMES utf8mb4 */;

--
-- Database: `fresh_fit_db`
--

-- --------------------------------------------------------

--
-- Table structure for table `allergies`
--

CREATE TABLE `allergies` (
  `id` int(11) NOT NULL,
  `name` varchar(50) NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `allergies`
--

INSERT INTO `allergies` (`id`, `name`) VALUES
(10, 'Dairy'),
(2, 'Eggs'),
(7, 'Fish'),
(4, 'Gluten'),
(1, 'Milk'),
(3, 'Nuts'),
(9, 'Peanuts'),
(8, 'Sesame'),
(6, 'Shellfish'),
(5, 'Soy');

-- --------------------------------------------------------

--
-- Table structure for table `cart`
--

CREATE TABLE `cart` (
  `id` int(11) NOT NULL,
  `user_id` int(11) NOT NULL,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `cart`
--

INSERT INTO `cart` (`id`, `user_id`, `created_at`) VALUES
(2, 4, '2026-04-29 11:12:30'),
(3, 5, '2026-05-07 11:09:12'),
(4, 6, '2026-05-08 18:42:13');

-- --------------------------------------------------------

--
-- Table structure for table `cart_item`
--

CREATE TABLE `cart_item` (
  `id` int(11) NOT NULL,
  `cart_id` int(11) NOT NULL,
  `menu_item_id` int(11) NOT NULL,
  `quantity` int(11) DEFAULT 1
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

-- --------------------------------------------------------

--
-- Table structure for table `catering_request`
--

CREATE TABLE `catering_request` (
  `id` int(11) NOT NULL,
  `user_id` int(11) NOT NULL,
  `event_type` varchar(50) NOT NULL,
  `guest_count` int(11) NOT NULL,
  `event_date` date NOT NULL,
  `event_location` varchar(255) NOT NULL,
  `menu_preference` varchar(255) DEFAULT NULL,
  `additional_notes` text DEFAULT NULL,
  `status` enum('pending','approved','rejected','cancelled','completed') NOT NULL DEFAULT 'pending',
  `submitted_at` timestamp NOT NULL DEFAULT current_timestamp(),
  `updated_at` timestamp NULL DEFAULT NULL ON UPDATE current_timestamp(),
  `cancelled_at` datetime DEFAULT NULL,
  `cancellation_reason` varchar(255) DEFAULT NULL,
  `quoted_price` decimal(10,2) DEFAULT NULL,
  `admin_notes` text DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `catering_request`
--

INSERT INTO `catering_request` (`id`, `user_id`, `event_type`, `guest_count`, `event_date`, `event_location`, `menu_preference`, `additional_notes`, `status`, `submitted_at`, `updated_at`, `cancelled_at`, `cancellation_reason`, `quoted_price`, `admin_notes`) VALUES
(1, 4, 'birthday', 50, '2026-06-01', 'Tripoli', 'Healthy', 'No spicy food', 'pending', '2026-05-05 06:46:43', NULL, NULL, NULL, NULL, NULL),
(13, 6, 'Birthday', 20, '2026-05-06', 'jhgtrd', 'Balanced', ',.jhgrder', 'pending', '2026-05-08 17:12:50', '2026-05-08 17:13:29', NULL, NULL, NULL, NULL);

-- --------------------------------------------------------

--
-- Table structure for table `catering_request_history`
--

CREATE TABLE `catering_request_history` (
  `id` int(11) NOT NULL,
  `catering_request_id` int(11) NOT NULL,
  `previous_status` enum('pending','approved','rejected','cancelled','completed') DEFAULT NULL,
  `new_status` enum('pending','approved','rejected','cancelled','completed') NOT NULL,
  `changed_by` int(11) DEFAULT NULL,
  `note` varchar(255) DEFAULT NULL,
  `changed_at` timestamp NOT NULL DEFAULT current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `catering_request_history`
--

INSERT INTO `catering_request_history` (`id`, `catering_request_id`, `previous_status`, `new_status`, `changed_by`, `note`, `changed_at`) VALUES
(1, 13, NULL, 'pending', 6, 'Request submitted', '2026-05-08 17:12:50');

-- --------------------------------------------------------

--
-- Table structure for table `coupon`
--

CREATE TABLE `coupon` (
  `id` int(11) NOT NULL,
  `code` varchar(50) DEFAULT NULL,
  `discount_value` decimal(10,2) DEFAULT NULL,
  `expiry_date` date DEFAULT NULL,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp(),
  `discount_type` varchar(20) DEFAULT 'percentage',
  `minimum_order` decimal(10,2) DEFAULT 0.00,
  `is_active` tinyint(1) DEFAULT 1
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `coupon`
--

INSERT INTO `coupon` (`id`, `code`, `discount_value`, `expiry_date`, `created_at`, `discount_type`, `minimum_order`, `is_active`) VALUES
(1, 'SAVE10', 10.00, '2026-12-31', '2026-05-03 19:16:02', 'percentage', 20.00, 1),
(2, 'SAVE5', 5.00, '2026-12-31', '2026-05-03 19:16:02', 'fixed', 30.00, 1);

-- --------------------------------------------------------

--
-- Table structure for table `coupon_usage`
--

CREATE TABLE `coupon_usage` (
  `id` int(11) NOT NULL,
  `user_id` int(11) NOT NULL,
  `coupon_id` int(11) NOT NULL,
  `used_at` timestamp NOT NULL DEFAULT current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `coupon_usage`
--

INSERT INTO `coupon_usage` (`id`, `user_id`, `coupon_id`, `used_at`) VALUES
(1, 4, 1, '2026-05-03 19:32:02');

-- --------------------------------------------------------

--
-- Table structure for table `dietary_profile`
--

CREATE TABLE `dietary_profile` (
  `id` int(11) NOT NULL,
  `user_id` int(11) NOT NULL,
  `diet_type` varchar(50) DEFAULT NULL,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp(),
  `updated_at` timestamp NOT NULL DEFAULT current_timestamp() ON UPDATE current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `dietary_profile`
--

INSERT INTO `dietary_profile` (`id`, `user_id`, `diet_type`, `created_at`, `updated_at`) VALUES
(1, 4, 'Vegan', '2026-05-04 10:54:03', '2026-05-04 10:54:03'),
(2, 6, NULL, '2026-05-08 17:11:58', '2026-05-08 17:11:58');

-- --------------------------------------------------------

--
-- Table structure for table `favorite`
--

CREATE TABLE `favorite` (
  `id` int(11) NOT NULL,
  `user_id` int(11) DEFAULT NULL,
  `menu_item_id` int(11) DEFAULT NULL,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

-- --------------------------------------------------------

--
-- Table structure for table `loyalty_account`
--

CREATE TABLE `loyalty_account` (
  `id` int(11) NOT NULL,
  `user_id` int(11) NOT NULL,
  `total_points` int(11) DEFAULT 0,
  `total_coupons` int(11) DEFAULT 0,
  `updated_at` timestamp NOT NULL DEFAULT current_timestamp() ON UPDATE current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `loyalty_account`
--

INSERT INTO `loyalty_account` (`id`, `user_id`, `total_points`, `total_coupons`, `updated_at`) VALUES
(1, 4, 50, 0, '2026-05-05 07:07:25'),
(2, 5, 2, 0, '2026-05-07 11:10:27'),
(3, 6, 2, 0, '2026-05-08 18:42:49');

-- --------------------------------------------------------

--
-- Table structure for table `menu_item`
--

CREATE TABLE `menu_item` (
  `id` int(11) NOT NULL,
  `name` varchar(100) NOT NULL,
  `category` varchar(50) NOT NULL,
  `description` text DEFAULT NULL,
  `price` decimal(10,2) NOT NULL,
  `calories` int(11) DEFAULT NULL,
  `protein` int(11) DEFAULT NULL,
  `carbs` int(11) DEFAULT NULL,
  `fat` int(11) DEFAULT NULL,
  `image_url` text DEFAULT NULL,
  `dietary_type` varchar(100) DEFAULT NULL,
  `is_available` tinyint(1) DEFAULT 1,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp(),
  `dietary_tags` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL CHECK (json_valid(`dietary_tags`)),
  `allergens` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL CHECK (json_valid(`allergens`)),
  `ingredients` longtext DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `menu_item`
--

INSERT INTO `menu_item` (`id`, `name`, `category`, `description`, `price`, `calories`, `protein`, `carbs`, `fat`, `image_url`, `dietary_type`, `is_available`, `created_at`, `dietary_tags`, `allergens`, `ingredients`) VALUES
(1, 'Egg White Veggie Omelette', 'Breakfast', 'Fluffy egg whites with spinach, mushrooms, peppers, and turkey slices.', 9.99, 280, 32, 12, 9, 'https://images.unsplash.com/photo-1668283653825-37b80f055b05?w=900', 'High Protein', 1, '2026-05-12 20:50:31', '[\"High Protein\",\"Low Carb\",\"Gluten-Free\"]', '[\"Eggs\"]', '[\"Egg Whites\",\"Spinach\",\"Mushrooms\",\"Peppers\",\"Turkey\"]'),
(2, 'Greek Yogurt Berry Bowl', 'Breakfast', 'Greek yogurt layered with mixed berries, oat granola, and a drizzle of honey.', 7.49, 260, 18, 32, 6, 'https://images.unsplash.com/photo-1623052915657-d6e403fd0bd7?w=900', 'Vegetarian', 1, '2026-05-12 20:50:31', '[\"Vegetarian\",\"High Protein\",\"Balanced\",\"Pescatarian\",\"Mediterranean\"]', '[\"Dairy\",\"Gluten\"]', '[\"Greek Yogurt\",\"Berries\",\"Granola\",\"Honey\"]'),
(3, 'Banana Oat Muffin', 'Breakfast', 'Soft banana muffin made with oat flour, cinnamon, and natural sweetener.', 4.49, 230, 6, 34, 8, 'https://images.unsplash.com/photo-1623246157877-3e901185826e?w=900', 'Vegetarian', 1, '2026-05-12 20:50:31', '[\"Vegetarian\",\"Gluten-Free\",\"Balanced\",\"Pescatarian\",\"Low Calorie\"]', '[\"Eggs\"]', '[\"Banana\",\"Oat Flour\",\"Eggs\",\"Cinnamon\"]'),
(4, 'Apple Cinnamon Oat Cup', 'Breakfast', 'Baked oat cup with diced apple, cinnamon, and a touch of honey.', 4.99, 210, 6, 36, 5, 'https://images.unsplash.com/photo-1559329607-43c470fd9aac?w=900', 'Vegetarian', 1, '2026-05-12 20:50:31', '[\"Vegetarian\",\"Balanced\",\"Pescatarian\",\"Low Calorie\"]', '[\"Gluten\"]', '[\"Oats\",\"Apple\",\"Cinnamon\",\"Honey\"]'),
(5, 'Avocado Toast on Sourdough', 'Breakfast', 'Smashed avocado on toasted sourdough with cherry tomatoes, chili flakes, and lemon.', 8.99, 320, 9, 38, 16, 'https://images.unsplash.com/photo-1515041761709-f9fc96e04cd3?w=900', 'Vegan', 1, '2026-05-12 20:50:31', '[\"Vegan\",\"Vegetarian\",\"Balanced\",\"Pescatarian\",\"Mediterranean\"]', '[\"Gluten\"]', '[\"Avocado\",\"Sourdough\",\"Cherry Tomato\",\"Chili\",\"Lemon\"]'),
(6, 'Overnight Oats with Berries', 'Breakfast', 'Rolled oats soaked in almond milk overnight with chia seeds, berries, and almonds.', 6.99, 290, 11, 42, 9, 'https://images.unsplash.com/photo-1490371475955-4cb3bfc72f71?w=900', 'Vegan', 1, '2026-05-12 20:50:31', '[\"Vegan\",\"Vegetarian\",\"Pescatarian\",\"Balanced\"]', '[\"Tree Nuts\",\"Gluten\"]', '[\"Oats\",\"Almond Milk\",\"Chia Seeds\",\"Berries\",\"Almonds\"]'),
(7, 'Keto Beef Salad', 'Salads', 'Lean grilled beef with avocado, boiled egg, mixed greens, and olive oil dressing.', 15.99, 510, 42, 9, 31, 'https://images.unsplash.com/photo-1623556299550-e806c0c1f1e8?w=900', 'Keto', 1, '2026-05-12 20:50:31', '[\"Keto\",\"Low Carb\",\"High Protein\"]', '[\"Eggs\"]', '[\"Beef\",\"Avocado\",\"Egg\",\"Lettuce\",\"Olive Oil\"]'),
(8, 'Tuna Avocado Plate', 'Salads', 'Seared tuna with avocado, cucumber, baby greens, and a lemon-herb dressing.', 13.99, 350, 34, 13, 18, 'https://images.unsplash.com/photo-1604909052743-94e838986d24?w=900', 'Pescatarian', 1, '2026-05-12 20:50:31', '[\"Pescatarian\",\"Low Carb\",\"High Protein\",\"Mediterranean\"]', '[\"Fish\"]', '[\"Tuna\",\"Avocado\",\"Cucumber\",\"Greens\",\"Lemon\"]'),
(9, 'Shrimp Avocado Bowl', 'Salads', 'Grilled shrimp with avocado, sweet corn, lettuce, cucumber, and lime dressing.', 16.49, 410, 36, 28, 17, 'https://images.unsplash.com/photo-1722261046975-113154ce11f1?w=900', 'Pescatarian', 1, '2026-05-12 20:50:31', '[\"Pescatarian\",\"High Protein\",\"Balanced\",\"Mediterranean\"]', '[\"Shellfish\"]', '[\"Shrimp\",\"Avocado\",\"Corn\",\"Lettuce\",\"Lime\"]'),
(10, 'Greek Mediterranean Salad', 'Salads', 'Tomato, cucumber, red onion, olives, and feta with oregano and olive oil.', 11.99, 320, 11, 18, 22, 'https://images.unsplash.com/photo-1573409157844-6a56035363fc?w=900', 'Vegetarian', 1, '2026-05-12 20:50:31', '[\"Vegetarian\",\"Low Carb\",\"Gluten-Free\",\"Mediterranean\",\"Pescatarian\"]', '[\"Dairy\"]', '[\"Tomato\",\"Cucumber\",\"Olives\",\"Feta\",\"Olive Oil\"]'),
(11, 'Kale Caesar with Grilled Chicken', 'Salads', 'Massaged kale with grilled chicken, light caesar dressing, parmesan, and crunchy chickpeas.', 13.49, 380, 38, 16, 18, 'https://images.unsplash.com/photo-1512852939750-1305098529bf?w=900', 'High Protein', 1, '2026-05-12 20:50:31', '[\"High Protein\",\"Low Carb\"]', '[\"Dairy\",\"Eggs\"]', '[\"Kale\",\"Chicken\",\"Caesar Dressing\",\"Parmesan\",\"Chickpeas\"]'),
(12, 'Grilled Chicken Power Bowl', 'Main Course', 'Grilled chicken with quinoa, avocado, cucumber, and fresh greens.', 14.99, 420, 45, 30, 12, 'https://images.unsplash.com/photo-1546069901-ba9599a7e63c?w=900', 'High Protein', 1, '2026-05-12 20:50:31', '[\"High Protein\",\"Balanced\",\"Gluten-Free\"]', '[]', '[\"Chicken\",\"Quinoa\",\"Avocado\",\"Cucumber\",\"Lettuce\"]'),
(13, 'Vegan Buddha Bowl', 'Main Course', 'Chickpeas, roasted sweet potato, quinoa, baby spinach, and tahini dressing.', 12.99, 390, 18, 55, 13, 'https://images.unsplash.com/photo-1512621776951-a57141f2eefd?w=900', 'Vegan', 1, '2026-05-12 20:50:31', '[\"Vegan\",\"Vegetarian\",\"Balanced\",\"Gluten-Free\",\"Pescatarian\",\"Mediterranean\",\"High Protein\"]', '[\"Sesame\"]', '[\"Chickpeas\",\"Sweet Potato\",\"Quinoa\",\"Spinach\",\"Tahini\"]'),
(14, 'Salmon Rice Bowl', 'Main Course', 'Grilled salmon with brown rice, broccoli, carrots, and lemon-dill sauce.', 17.99, 480, 38, 42, 18, 'https://images.unsplash.com/photo-1638502182261-7be714a565ce?w=900', 'Pescatarian', 1, '2026-05-12 20:50:31', '[\"Pescatarian\",\"High Protein\",\"Balanced\",\"Mediterranean\"]', '[\"Fish\"]', '[\"Salmon\",\"Brown Rice\",\"Broccoli\",\"Carrots\",\"Lemon\"]'),
(15, 'Turkey Lettuce Wraps', 'Main Course', 'Lean turkey wraps with crisp lettuce, carrots, cucumber, and a light yogurt sauce.', 11.99, 300, 34, 12, 10, 'https://images.unsplash.com/photo-1676976198608-4f655fb6db99?w=900', 'Low Carb', 1, '2026-05-12 20:50:31', '[\"Low Carb\",\"High Protein\",\"Gluten-Free\"]', '[\"Dairy\"]', '[\"Turkey\",\"Lettuce\",\"Carrots\",\"Cucumber\",\"Yogurt Sauce\"]'),
(16, 'Vegetarian Protein Pasta', 'Main Course', 'Whole-wheat pasta with lentils, slow-simmered tomato sauce, spinach, and parmesan.', 13.49, 460, 24, 60, 11, 'https://images.unsplash.com/photo-1621996346565-e3dbc646d9a9?w=900', 'Vegetarian', 1, '2026-05-12 20:50:31', '[\"Vegetarian\",\"High Protein\",\"Balanced\",\"Pescatarian\",\"Mediterranean\"]', '[\"Gluten\",\"Dairy\"]', '[\"Whole Wheat Pasta\",\"Lentils\",\"Tomato Sauce\",\"Spinach\",\"Parmesan\"]'),
(17, 'Paleo Chicken Plate', 'Main Course', 'Roasted chicken with sweet potato, zucchini, and Mediterranean herbs.', 14.49, 440, 40, 32, 15, 'https://images.unsplash.com/photo-1532550907401-a500c9a57435?w=900', 'Paleo', 1, '2026-05-12 20:50:31', '[\"Paleo\",\"High Protein\",\"Gluten-Free\",\"Mediterranean\"]', '[]', '[\"Chicken\",\"Sweet Potato\",\"Zucchini\",\"Olive Oil\",\"Herbs\"]'),
(18, 'Tofu Teriyaki Bowl', 'Main Course', 'Glazed tofu with brown rice, broccoli, carrots, and a light teriyaki sauce.', 12.49, 430, 22, 58, 12, 'https://images.unsplash.com/photo-1764674963000-0d113663bc0d?w=900', 'Vegan', 1, '2026-05-12 20:50:31', '[\"Vegan\",\"Vegetarian\",\"Balanced\",\"Pescatarian\",\"High Protein\"]', '[\"Soy\",\"Gluten\"]', '[\"Tofu\",\"Brown Rice\",\"Broccoli\",\"Carrots\",\"Teriyaki Sauce\"]'),
(19, 'Mediterranean Falafel Plate', 'Main Course', 'Baked falafel with hummus, tabbouleh, cucumber, and warm whole-wheat pita.', 12.99, 450, 17, 62, 15, 'https://images.unsplash.com/photo-1547058881-aa0edd92aab3?w=900', 'Vegan', 1, '2026-05-12 20:50:31', '[\"Vegan\",\"Vegetarian\",\"Balanced\",\"Pescatarian\",\"Mediterranean\"]', '[\"Gluten\",\"Sesame\"]', '[\"Falafel\",\"Hummus\",\"Tabbouleh\",\"Cucumber\",\"Pita\"]'),
(20, 'Zucchini Noodle Chicken Alfredo', 'Main Course', 'Zucchini noodles with grilled chicken and a light, creamy Alfredo sauce.', 14.99, 370, 41, 14, 18, 'https://images.unsplash.com/photo-1720931782210-4ffd1f836b63?w=900', 'Low Carb', 1, '2026-05-12 20:50:31', '[\"Low Carb\",\"High Protein\",\"Keto\",\"Gluten-Free\"]', '[\"Dairy\"]', '[\"Chicken\",\"Zucchini Noodles\",\"Light Alfredo\",\"Parsley\"]'),
(21, 'Vegan Lentil Curry', 'Main Course', 'Lentils simmered with curry spices and coconut milk, served over brown rice.', 12.99, 470, 20, 68, 14, 'https://images.unsplash.com/photo-1585937421612-70a008356fbe?w=900', 'Vegan', 1, '2026-05-12 20:50:31', '[\"Vegan\",\"Vegetarian\",\"High Protein\",\"Gluten-Free\",\"Pescatarian\"]', '[\"Tree Nuts\"]', '[\"Lentils\",\"Coconut Milk\",\"Curry Spices\",\"Brown Rice\"]'),
(22, 'Cauliflower Rice Steak Bowl', 'Main Course', 'Lean steak strips with cauliflower rice, peppers, onions, and avocado.', 16.49, 460, 44, 15, 24, 'https://images.unsplash.com/photo-1682566509605-b5bb1ef7eac2?w=900', 'Keto', 1, '2026-05-12 20:50:31', '[\"Keto\",\"Low Carb\",\"High Protein\",\"Gluten-Free\"]', '[]', '[\"Steak\",\"Cauliflower Rice\",\"Peppers\",\"Onions\",\"Avocado\"]'),
(23, 'Tomato Basil Soup', 'Soups', 'Slow-simmered tomato soup with fresh basil, light cream, and a drizzle of olive oil.', 7.99, 180, 6, 24, 7, 'https://images.unsplash.com/photo-1547592166-23ac45744acd?w=900', 'Vegetarian', 1, '2026-05-12 20:50:31', '[\"Vegetarian\",\"Balanced\",\"Pescatarian\",\"Low Calorie\",\"Mediterranean\"]', '[\"Dairy\"]', '[\"Tomato\",\"Basil\",\"Cream\",\"Olive Oil\"]'),
(24, 'Chicken Vegetable Soup', 'Soups', 'Light chicken broth with carrots, celery, zucchini, and fresh herbs.', 8.99, 210, 22, 15, 7, 'https://images.unsplash.com/photo-1627880872609-f7ddd76616c2?w=900', 'High Protein', 1, '2026-05-12 20:50:31', '[\"High Protein\",\"Low Carb\",\"Gluten-Free\",\"Low Calorie\"]', '[]', '[\"Chicken\",\"Carrots\",\"Celery\",\"Zucchini\",\"Herbs\"]'),
(25, 'Lentil Detox Soup', 'Soups', 'Warming lentil soup with carrots, onion, cumin, and a bright squeeze of lemon.', 7.49, 240, 16, 38, 4, 'https://images.unsplash.com/photo-1604152135912-04a022e23696?w=900', 'Vegan', 1, '2026-05-12 20:50:31', '[\"Vegan\",\"Vegetarian\",\"Pescatarian\",\"Low Calorie\",\"Gluten-Free\",\"Mediterranean\"]', '[]', '[\"Lentils\",\"Carrots\",\"Onion\",\"Cumin\",\"Lemon\"]'),
(26, 'Pumpkin Ginger Soup', 'Soups', 'Smooth pumpkin soup with fresh ginger, coconut milk, and roasted pumpkin seeds.', 7.99, 190, 5, 28, 8, 'https://images.unsplash.com/photo-1476718406336-bb5a9690ee2a?w=900', 'Vegan', 1, '2026-05-12 20:50:31', '[\"Vegan\",\"Vegetarian\",\"Gluten-Free\",\"Pescatarian\",\"Low Calorie\"]', '[\"Tree Nuts\"]', '[\"Pumpkin\",\"Ginger\",\"Coconut Milk\",\"Pumpkin Seeds\"]'),
(27, 'Mushroom Protein Soup', 'Soups', 'Earthy mushroom soup blended with Greek yogurt, garlic, and parsley.', 8.49, 200, 13, 16, 9, 'https://images.unsplash.com/photo-1659603851579-17755833517e?w=900', 'Vegetarian', 1, '2026-05-12 20:50:31', '[\"Vegetarian\",\"Low Carb\",\"Pescatarian\",\"Low Calorie\",\"Gluten-Free\"]', '[\"Dairy\"]', '[\"Mushrooms\",\"Greek Yogurt\",\"Garlic\",\"Parsley\"]'),
(28, 'Spicy Black Bean Soup', 'Soups', 'Hearty black bean soup with peppers, tomato, cumin, and a touch of lime.', 7.49, 270, 17, 42, 5, 'https://images.unsplash.com/photo-1659603606213-cb19636f9f34?w=900', 'Vegan', 1, '2026-05-12 20:50:31', '[\"Vegan\",\"Vegetarian\",\"Gluten-Free\",\"Pescatarian\"]', '[]', '[\"Black Beans\",\"Peppers\",\"Tomato\",\"Cumin\",\"Lime\"]'),
(29, 'Chocolate Protein Cake', 'Desserts', 'Soft chocolate cake made with whey protein, dark cocoa, and Greek yogurt.', 6.99, 260, 18, 22, 11, 'https://images.unsplash.com/photo-1606313564200-e75d5e30476c?w=900', 'High Protein', 1, '2026-05-12 20:50:31', '[\"High Protein\",\"Balanced\",\"Vegetarian\",\"Pescatarian\",\"Gluten-Free\"]', '[\"Eggs\",\"Dairy\"]', '[\"Cocoa\",\"Protein Powder\",\"Eggs\",\"Greek Yogurt\"]'),
(30, 'Vegan Chia Pudding', 'Desserts', 'Chia seeds soaked in almond milk with mixed berries and toasted coconut flakes.', 5.49, 210, 7, 24, 10, 'https://images.unsplash.com/photo-1552528352-59648b345866?w=900', 'Vegan', 1, '2026-05-12 20:50:31', '[\"Vegan\",\"Vegetarian\",\"Gluten-Free\",\"Pescatarian\",\"Low Calorie\"]', '[\"Tree Nuts\"]', '[\"Chia Seeds\",\"Almond Milk\",\"Berries\",\"Coconut\"]'),
(31, 'Keto Peanut Butter Bites', 'Desserts', 'Low-carb peanut butter bites coated in dark chocolate and a touch of sea salt.', 4.99, 190, 9, 8, 14, 'https://images.unsplash.com/photo-1734773487516-078839ea277f?w=900', 'Keto', 1, '2026-05-12 20:50:31', '[\"Keto\",\"Low Carb\",\"Gluten-Free\",\"Vegetarian\",\"Vegan\",\"Pescatarian\",\"Low Calorie\"]', '[\"Peanuts\"]', '[\"Peanut Butter\",\"Dark Chocolate\",\"Coconut Flour\"]'),
(32, 'Avocado Chocolate Mousse', 'Desserts', 'Creamy vegan mousse blended from avocado, raw cocoa, maple syrup, and vanilla.', 5.99, 240, 5, 28, 13, 'https://images.unsplash.com/photo-1673551494277-92204546b504?w=900', 'Vegan', 1, '2026-05-12 20:50:31', '[\"Vegan\",\"Vegetarian\",\"Gluten-Free\",\"Pescatarian\",\"Low Calorie\"]', '[]', '[\"Avocado\",\"Cocoa\",\"Maple Syrup\",\"Vanilla\"]'),
(33, 'Protein Cheesecake Cup', 'Desserts', 'Light cheesecake cup made with Greek yogurt, oat crust, and fresh berry topping.', 6.49, 250, 20, 24, 8, 'https://images.unsplash.com/photo-1533134242443-d4fd215305ad?w=900', 'High Protein', 1, '2026-05-12 20:50:31', '[\"High Protein\",\"Vegetarian\",\"Balanced\",\"Pescatarian\",\"Low Calorie\"]', '[\"Dairy\",\"Gluten\"]', '[\"Greek Yogurt\",\"Cream Cheese\",\"Berries\",\"Oat Crust\"]'),
(34, 'Low-Carb Lemon Bars', 'Desserts', 'Tangy lemon bars made with almond flour and a light natural sweetener.', 5.49, 190, 6, 10, 13, 'https://images.unsplash.com/photo-1628878639854-cdd283c9149b?w=900', 'Keto', 1, '2026-05-12 20:50:31', '[\"Keto\",\"Low Carb\",\"Vegetarian\",\"Gluten-Free\",\"Pescatarian\",\"Low Calorie\"]', '[\"Tree Nuts\",\"Eggs\"]', '[\"Lemon\",\"Almond Flour\",\"Eggs\",\"Natural Sweetener\"]'),
(35, 'Mixed Nuts & Seeds Pack', 'Snacks', 'A balanced mix of almonds, walnuts, pumpkin seeds, and sunflower seeds.', 3.99, 200, 7, 8, 17, 'https://images.unsplash.com/photo-1543158181-1274e5362710?w=900', 'Vegan', 1, '2026-05-12 20:50:31', '[\"Vegan\",\"Vegetarian\",\"Keto\",\"Low Carb\",\"Gluten-Free\",\"Pescatarian\",\"Low Calorie\",\"Mediterranean\"]', '[\"Tree Nuts\"]', '[\"Almonds\",\"Walnuts\",\"Pumpkin Seeds\",\"Sunflower Seeds\"]'),
(37, 'Apple & Almond Butter Pack', 'Snacks', 'Crisp apple slices paired with a portion of natural almond butter.', 3.49, 220, 6, 26, 12, 'https://images.unsplash.com/photo-1642339800118-eb551cfa1434?w=900', 'Vegan', 1, '2026-05-12 20:50:31', '[\"Vegan\",\"Vegetarian\",\"Gluten-Free\",\"Balanced\",\"Pescatarian\",\"Low Calorie\"]', '[\"Tree Nuts\"]', '[\"Apple\",\"Almond Butter\"]'),
(38, 'Protein Energy Balls', 'Snacks', 'No-bake bites made with oats, dates, peanut butter, and dark cocoa.', 4.49, 210, 9, 24, 9, 'https://images.unsplash.com/photo-1678554500191-3885a6fbf8c2?w=900', 'Vegan', 1, '2026-05-12 20:50:31', '[\"Vegan\",\"Vegetarian\",\"Pescatarian\",\"Low Calorie\"]', '[\"Peanuts\",\"Gluten\"]', '[\"Oats\",\"Dates\",\"Peanut Butter\",\"Cocoa\"]'),
(39, 'Roasted Edamame', 'Snacks', 'Crunchy oven-roasted edamame seasoned with sea salt and a touch of chili.', 3.99, 160, 14, 12, 7, 'https://images.unsplash.com/photo-1649257171206-37625b1f3b2f?w=900', 'Vegan', 1, '2026-05-12 20:50:31', '[\"Vegan\",\"Vegetarian\",\"Gluten-Free\",\"Pescatarian\",\"Low Calorie\",\"Low Carb\"]', '[\"Soy\"]', '[\"Edamame\",\"Sea Salt\",\"Chili\"]'),
(40, 'Cottage Cheese & Berry Cup', 'Snacks', 'High-protein cottage cheese topped with mixed berries and chia seeds.', 4.49, 190, 18, 14, 6, 'https://images.unsplash.com/photo-1720356778303-6cdc6d2e95ce?w=900', 'Vegetarian', 1, '2026-05-12 20:50:31', '[\"Vegetarian\",\"High Protein\",\"Low Carb\",\"Pescatarian\",\"Low Calorie\",\"Gluten-Free\"]', '[\"Dairy\"]', '[\"Cottage Cheese\",\"Berries\",\"Chia Seeds\"]'),
(41, 'Berry Smoothie Bowl', 'Breakfast', 'Thick mixed-berry smoothie topped with banana, granola, and chia seeds.', 8.49, 310, 12, 48, 8, 'https://images.unsplash.com/photo-1627308594190-a057cd4bfac8?w=900', 'Vegan', 1, '2026-05-12 20:50:31', '[\"Vegan\",\"Vegetarian\",\"Balanced\",\"Pescatarian\"]', '[\"Tree Nuts\",\"Gluten\"]', '[\"Mixed Berries\",\"Banana\",\"Granola\",\"Chia Seeds\",\"Almond Milk\"]'),
(42, 'Whole Grain Granola Bowl', 'Breakfast', 'Crunchy oat granola served with cold milk and seasonal fruit.', 6.99, 340, 10, 52, 11, 'https://images.unsplash.com/photo-1559951447-af08e6797a0c?w=900', 'Vegetarian', 1, '2026-05-12 20:50:31', '[\"Vegetarian\",\"Balanced\",\"Pescatarian\"]', '[\"Tree Nuts\",\"Gluten\",\"Dairy\"]', '[\"Oats\",\"Honey\",\"Almonds\",\"Milk\",\"Seasonal Fruit\"]'),
(43, 'Spinach Mushroom Frittata', 'Breakfast', 'Oven-baked frittata with spinach, mushrooms, feta, and fresh herbs.', 9.49, 290, 22, 9, 18, 'https://images.unsplash.com/photo-1587900437942-8758241767ef?w=900', 'Vegetarian', 1, '2026-05-12 20:50:31', '[\"Vegetarian\",\"High Protein\",\"Low Carb\",\"Gluten-Free\",\"Pescatarian\",\"Mediterranean\",\"Keto\"]', '[\"Eggs\",\"Dairy\"]', '[\"Eggs\",\"Spinach\",\"Mushrooms\",\"Feta\",\"Herbs\"]'),
(44, 'Quinoa Tabbouleh', 'Salads', 'Fluffy quinoa with parsley, tomato, cucumber, mint, and lemon dressing.', 10.99, 290, 9, 42, 9, 'https://images.unsplash.com/photo-1754652327512-3a4166c84cce?w=900', 'Vegan', 1, '2026-05-12 20:50:31', '[\"Vegan\",\"Vegetarian\",\"Balanced\",\"Gluten-Free\",\"Pescatarian\",\"Mediterranean\"]', '[]', '[\"Quinoa\",\"Parsley\",\"Tomato\",\"Cucumber\",\"Lemon\"]'),
(45, 'Asian Cabbage Slaw', 'Salads', 'Crisp cabbage and carrot slaw with edamame, sesame, and ginger-lime dressing.', 9.99, 260, 11, 28, 12, 'https://images.unsplash.com/photo-1537784969314-05a37106f68e?w=900', 'Vegan', 1, '2026-05-12 20:50:31', '[\"Vegan\",\"Vegetarian\",\"Gluten-Free\",\"Pescatarian\"]', '[\"Soy\",\"Sesame\"]', '[\"Cabbage\",\"Carrots\",\"Edamame\",\"Sesame\",\"Ginger\"]'),
(46, 'Beetroot Goat Cheese Salad', 'Salads', 'Roasted beets and arugula with creamy goat cheese, walnuts, and balsamic.', 11.49, 320, 12, 22, 19, 'https://images.unsplash.com/photo-1761305155084-7c4555b2d8b5?w=900', 'Vegetarian', 1, '2026-05-12 20:50:31', '[\"Vegetarian\",\"Gluten-Free\",\"Pescatarian\",\"Mediterranean\"]', '[\"Dairy\",\"Tree Nuts\"]', '[\"Beetroot\",\"Arugula\",\"Goat Cheese\",\"Walnuts\",\"Balsamic\"]'),
(47, 'Sweet Potato Lentil Soup', 'Soups', 'Comforting blend of sweet potato, red lentils, ginger, and warm spices.', 8.49, 280, 14, 44, 5, 'https://images.unsplash.com/photo-1510431198580-7727c9fa1e3a?w=900', 'Vegan', 1, '2026-05-12 20:50:31', '[\"Vegan\",\"Vegetarian\",\"Gluten-Free\",\"Pescatarian\"]', '[\"Tree Nuts\"]', '[\"Sweet Potato\",\"Red Lentils\",\"Ginger\",\"Cumin\",\"Coconut Milk\"]'),
(48, 'Roasted Cauliflower Garlic Soup', 'Soups', 'Velvety roasted cauliflower soup with garlic, thyme, and a swirl of olive oil.', 7.99, 200, 7, 18, 11, 'https://images.unsplash.com/photo-1578859318509-62790b079366?w=900', 'Vegan', 1, '2026-05-12 20:50:31', '[\"Vegan\",\"Vegetarian\",\"Low Carb\",\"Gluten-Free\",\"Pescatarian\",\"Low Calorie\",\"Mediterranean\"]', '[]', '[\"Cauliflower\",\"Garlic\",\"Thyme\",\"Olive Oil\"]'),
(49, 'Miso Tofu Soup', 'Soups', 'Light Japanese-style miso broth with silken tofu, seaweed, and green onion.', 7.49, 150, 11, 16, 5, 'https://images.unsplash.com/photo-1680137248903-7af5d51a3350?w=900', 'Vegan', 1, '2026-05-12 20:50:31', '[\"Vegan\",\"Vegetarian\",\"Low Carb\",\"Pescatarian\",\"Low Calorie\"]', '[\"Soy\"]', '[\"Miso\",\"Tofu\",\"Seaweed\",\"Green Onion\"]'),
(50, 'Frozen Yogurt with Berries', 'Desserts', 'Tart frozen Greek yogurt topped with mixed berries and a touch of honey.', 5.49, 180, 12, 24, 4, 'https://images.unsplash.com/photo-1723491922263-190acbde53d9?w=900', 'Vegetarian', 1, '2026-05-12 20:50:31', '[\"Vegetarian\",\"Gluten-Free\",\"Pescatarian\",\"Low Calorie\"]', '[\"Dairy\"]', '[\"Greek Yogurt\",\"Berries\",\"Honey\"]'),
(51, 'Coconut Date Truffles', 'Desserts', 'Bite-sized truffles made with dates, almonds, and shredded coconut.', 4.99, 200, 5, 28, 9, 'https://images.unsplash.com/photo-1596723455658-72ebb0d12edd?w=900', 'Vegan', 1, '2026-05-12 20:50:31', '[\"Vegan\",\"Vegetarian\",\"Gluten-Free\",\"Pescatarian\",\"Low Calorie\"]', '[\"Tree Nuts\"]', '[\"Dates\",\"Almonds\",\"Coconut\",\"Cocoa\"]'),
(52, 'Pistachio Bliss Bar', 'Desserts', 'No-bake bar with pistachios, oats, almond butter, and dark chocolate drizzle.', 5.49, 230, 8, 22, 13, 'https://images.unsplash.com/photo-1633360821154-1935fb5671e6?w=900', 'Vegan', 1, '2026-05-12 20:50:31', '[\"Vegan\",\"Vegetarian\",\"Pescatarian\",\"Low Calorie\"]', '[\"Tree Nuts\",\"Gluten\"]', '[\"Pistachios\",\"Oats\",\"Almond Butter\",\"Dark Chocolate\"]'),
(53, 'Rice Cake with Avocado', 'Snacks', 'Whole-grain rice cakes topped with mashed avocado, lemon, and chili flakes.', 3.99, 180, 4, 22, 9, 'https://images.unsplash.com/photo-1767876728081-446db5577f72?w=900', 'Vegan', 1, '2026-05-12 20:50:31', '[\"Vegan\",\"Vegetarian\",\"Gluten-Free\",\"Pescatarian\",\"Low Calorie\"]', '[]', '[\"Rice Cakes\",\"Avocado\",\"Lemon\",\"Chili\"]'),
(54, 'Greek Yogurt Crunch Cup', 'Snacks', 'Greek yogurt with chopped almonds, oat clusters, and a touch of honey.', 4.49, 220, 16, 22, 8, 'https://images.unsplash.com/photo-1567769541495-338ee7203e3c?w=900', 'Vegetarian', 1, '2026-05-12 20:50:31', '[\"Vegetarian\",\"Balanced\",\"Pescatarian\",\"Low Calorie\",\"Mediterranean\"]', '[\"Dairy\",\"Tree Nuts\",\"Gluten\"]', '[\"Greek Yogurt\",\"Almonds\",\"Oats\",\"Honey\"]'),
(55, 'Lean Beef Jerky Pack', 'Snacks', 'High-protein lean beef jerky lightly seasoned with herbs and pepper.', 5.99, 170, 22, 6, 6, 'https://images.unsplash.com/photo-1681711092928-859bddd5548b?w=900', 'Low Carb', 1, '2026-05-12 20:50:31', '[\"Low Carb\",\"High Protein\",\"Gluten-Free\",\"Paleo\",\"Low Calorie\"]', '[]', '[\"Lean Beef\",\"Sea Salt\",\"Pepper\",\"Herbs\"]'),
(56, 'Keto Bacon & Avocado Breakfast', 'Breakfast', 'Crispy bacon with sunny-side eggs, avocado slices, and spinach sautéed in butter.', 10.99, 480, 28, 6, 38, 'https://images.unsplash.com/photo-1608475861994-cf7af0f0c1be?w=900', 'Keto', 1, '2026-05-12 20:50:31', '[\"Keto\",\"Low Carb\",\"High Protein\",\"Gluten-Free\"]', '[\"Eggs\",\"Dairy\"]', '[\"Bacon\",\"Eggs\",\"Avocado\",\"Spinach\",\"Butter\"]'),
(57, 'Mediterranean Egg White Bowl', 'Breakfast', 'Fluffy egg whites with cherry tomatoes, cucumber, olives, feta, and a drizzle of olive oil.', 9.49, 240, 22, 9, 14, 'https://images.unsplash.com/photo-1584974341893-3733f225430f?w=900', 'Vegetarian', 1, '2026-05-12 20:50:31', '[\"Vegetarian\",\"Pescatarian\",\"Mediterranean\",\"Low Carb\",\"Gluten-Free\",\"Low Calorie\",\"High Protein\",\"Keto\"]', '[\"Eggs\",\"Dairy\"]', '[\"Egg Whites\",\"Cherry Tomato\",\"Cucumber\",\"Olives\",\"Feta\",\"Olive Oil\"]'),
(58, 'Avocado Coconut Smoothie', 'Breakfast', 'Creamy smoothie blended with avocado, coconut milk, almond butter, cocoa, and vanilla.', 7.99, 310, 7, 10, 26, 'https://images.unsplash.com/photo-1687117792196-b19360597d67?w=900', 'Vegan', 1, '2026-05-12 20:50:31', '[\"Vegan\",\"Vegetarian\",\"Pescatarian\",\"Keto\",\"Low Carb\",\"Gluten-Free\"]', '[\"Tree Nuts\"]', '[\"Avocado\",\"Coconut Milk\",\"Almond Butter\",\"Cocoa\",\"Vanilla\"]'),
(59, 'Spicy Tuna Tartare', 'Salads', 'Diced raw tuna with avocado, sesame oil, lime, and a touch of sriracha over fresh greens.', 14.49, 240, 30, 5, 13, 'https://images.unsplash.com/photo-1597958792579-bd3517df6399?w=900', 'Pescatarian', 1, '2026-05-12 20:50:31', '[\"Pescatarian\",\"Keto\",\"Low Carb\",\"High Protein\",\"Gluten-Free\",\"Low Calorie\"]', '[\"Fish\",\"Sesame\"]', '[\"Tuna\",\"Avocado\",\"Sesame Oil\",\"Lime\",\"Sriracha\"]'),
(60, 'Grilled Sea Bass Plate', 'Main Course', 'Pan-seared sea bass with olive oil, lemon, fresh herbs, and grilled asparagus.', 18.99, 420, 42, 8, 24, 'https://images.unsplash.com/photo-1519708227418-c8fd9a32b7a2?w=900', 'Pescatarian', 1, '2026-05-12 20:50:31', '[\"Pescatarian\",\"High Protein\",\"Low Carb\",\"Gluten-Free\",\"Mediterranean\",\"Keto\"]', '[\"Fish\"]', '[\"Sea Bass\",\"Asparagus\",\"Olive Oil\",\"Lemon\",\"Herbs\"]'),
(61, 'Mediterranean Stuffed Peppers', 'Main Course', 'Bell peppers stuffed with quinoa, feta, tomato, pine nuts, and Mediterranean herbs.', 13.49, 380, 14, 48, 14, 'https://images.unsplash.com/photo-1596464716059-f81da526557b?w=900', 'Vegetarian', 1, '2026-05-12 20:50:31', '[\"Vegetarian\",\"Pescatarian\",\"Mediterranean\",\"Gluten-Free\",\"Balanced\"]', '[\"Dairy\",\"Tree Nuts\"]', '[\"Bell Peppers\",\"Quinoa\",\"Feta\",\"Tomato\",\"Pine Nuts\",\"Olive Oil\"]'),
(62, 'Chicken Souvlaki Bowl', 'Main Course', 'Grilled chicken souvlaki with tzatziki, cucumber, tomato, feta, and olive oil.', 14.99, 430, 42, 14, 22, 'https://images.unsplash.com/photo-1777891257551-bd5ecdb71c7e?w=900', 'High Protein', 1, '2026-05-12 20:50:31', '[\"High Protein\",\"Mediterranean\",\"Gluten-Free\",\"Low Carb\"]', '[\"Dairy\"]', '[\"Chicken\",\"Tzatziki\",\"Cucumber\",\"Tomato\",\"Feta\",\"Olive Oil\"]'),
(63, 'Cauliflower Cream Keto Soup', 'Soups', 'Velvety cauliflower soup blended with cream, butter, garlic, and parmesan.', 8.49, 240, 9, 8, 18, 'https://images.unsplash.com/photo-1612292699631-65af4d4a0be9?w=900', 'Keto', 1, '2026-05-12 20:50:31', '[\"Keto\",\"Low Carb\",\"Vegetarian\",\"Pescatarian\",\"Gluten-Free\",\"Low Calorie\"]', '[\"Dairy\"]', '[\"Cauliflower\",\"Cream\",\"Butter\",\"Garlic\",\"Parmesan\"]'),
(64, 'Almond Plant Protein Bites', 'Snacks', 'No-bake bites with almond butter, plant protein, dark chocolate, coconut, and chia seeds.', 5.49, 200, 14, 10, 13, 'https://images.unsplash.com/photo-1678554427018-3d8beeeaf08b?w=900', 'Vegan', 1, '2026-05-12 20:50:31', '[\"Vegan\",\"Vegetarian\",\"Pescatarian\",\"Gluten-Free\",\"Low Calorie\",\"Low Carb\",\"Keto\"]', '[\"Tree Nuts\"]', '[\"Almond Butter\",\"Plant Protein\",\"Dark Chocolate\",\"Coconut\",\"Chia Seeds\"]'),
(65, 'Olive & Feta Mezze Pack', 'Snacks', 'Mediterranean snack pack with kalamata olives, feta, cucumber, and cherry tomatoes.', 5.99, 200, 8, 8, 15, 'https://images.unsplash.com/photo-1749819400297-3f34695154a9?w=900', 'Vegetarian', 1, '2026-05-12 20:50:31', '[\"Vegetarian\",\"Pescatarian\",\"Mediterranean\",\"Gluten-Free\",\"Low Carb\",\"Low Calorie\",\"Keto\"]', '[\"Dairy\"]', '[\"Kalamata Olives\",\"Feta\",\"Cucumber\",\"Cherry Tomato\",\"Olive Oil\"]');

-- --------------------------------------------------------

--
-- Table structure for table `orders`
--

CREATE TABLE `orders` (
  `id` int(11) NOT NULL,
  `user_id` int(11) NOT NULL,
  `full_name` varchar(100) DEFAULT NULL,
  `phone` varchar(20) DEFAULT NULL,
  `delivery_address` text DEFAULT NULL,
  `delivery_time` varchar(100) DEFAULT NULL,
  `payment_method` varchar(50) DEFAULT NULL,
  `subtotal` decimal(10,2) DEFAULT NULL,
  `delivery_fee` decimal(10,2) DEFAULT 2.00,
  `total` decimal(10,2) DEFAULT NULL,
  `status` varchar(50) DEFAULT 'Order Received',
  `created_at` timestamp NOT NULL DEFAULT current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `orders`
--

INSERT INTO `orders` (`id`, `user_id`, `full_name`, `phone`, `delivery_address`, `delivery_time`, `payment_method`, `subtotal`, `delivery_fee`, `total`, `status`, `created_at`) VALUES
(1, 5, 'omar najjar', '70140362', 'Tripoli,Beb El Ramel', 'ASAP (30–45 min)', 'Cash on Delivery', 9.99, 2.50, 12.49, 'pending', '2026-05-07 11:10:27'),
(2, 6, 'elsy', '703004200', 'dfdgh', 'ASAP (30–45 min)', 'Cash on Delivery', 9.99, 2.50, 12.49, 'pending', '2026-05-08 18:42:49');

-- --------------------------------------------------------

--
-- Table structure for table `order_item`
--

CREATE TABLE `order_item` (
  `id` int(11) NOT NULL,
  `order_id` int(11) NOT NULL,
  `menu_item_id` int(11) NOT NULL,
  `quantity` int(11) NOT NULL,
  `price` decimal(10,2) NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

-- --------------------------------------------------------

--
-- Table structure for table `order_tracking`
--

CREATE TABLE `order_tracking` (
  `id` int(11) NOT NULL,
  `order_id` int(11) DEFAULT NULL,
  `stage` varchar(50) DEFAULT NULL,
  `stage_at` timestamp NOT NULL DEFAULT current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `order_tracking`
--

INSERT INTO `order_tracking` (`id`, `order_id`, `stage`, `stage_at`) VALUES
(1, 1, 'pending', '2026-05-07 11:10:27'),
(2, 2, 'pending', '2026-05-08 18:42:49');

-- --------------------------------------------------------

--
-- Table structure for table `password_reset_token`
--

CREATE TABLE `password_reset_token` (
  `id` int(11) NOT NULL,
  `user_id` int(11) NOT NULL,
  `token` varchar(255) NOT NULL,
  `expires_at` datetime NOT NULL,
  `used_at` datetime DEFAULT NULL,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `password_reset_token`
--

INSERT INTO `password_reset_token` (`id`, `user_id`, `token`, `expires_at`, `used_at`, `created_at`) VALUES
(1, 4, '455a06e6d6f95c88188ce29e754e8dd417c2f1bc8db348d79d92a5301b7c23c8', '2026-05-05 13:03:35', NULL, '2026-05-05 10:48:35'),
(2, 6, '97102062b3aea00c822f8ac6b0c90fcb9ffa27bd7ea44c1c4711fd306d2c7f52', '2026-05-08 21:16:23', NULL, '2026-05-08 18:01:23'),
(3, 6, '6415ac0b1d4431f18ad9ca976f1acd012ed140aef24e5d21f7e6edcf191c235b', '2026-05-08 21:18:08', '2026-05-08 21:04:29', '2026-05-08 18:03:08'),
(4, 6, 'a76a97596761a3537af71ed21338c780409b7d9ea499fb44ae3b04b2890480e0', '2026-05-08 22:44:38', '2026-05-08 22:30:18', '2026-05-08 19:29:38'),
(5, 6, '239f8f8e0f8e67a60368e905674d52cc32041c9b918f0f8ae0dbecd5bec8d4ae', '2026-05-08 22:50:36', NULL, '2026-05-08 19:35:36'),
(6, 6, 'bb0973d38ffa0cf20a3c8dea612962bfd61fd03a39eb5796c206ba6753d02c4a', '2026-05-09 22:35:20', '2026-05-09 22:21:01', '2026-05-09 19:20:20');

-- --------------------------------------------------------

--
-- Table structure for table `review`
--

CREATE TABLE `review` (
  `id` int(11) NOT NULL,
  `user_id` int(11) NOT NULL,
  `review_type` enum('general','item','catering','corporate_meal') DEFAULT 'item',
  `menu_item_id` int(11) DEFAULT NULL,
  `corporate_meal_id` int(11) DEFAULT NULL,
  `catering_request_id` int(11) DEFAULT NULL,
  `rating` int(11) NOT NULL,
  `comment` text DEFAULT NULL,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

-- --------------------------------------------------------

--
-- Table structure for table `subscription`
--

CREATE TABLE `subscription` (
  `id` int(11) NOT NULL,
  `user_id` int(11) NOT NULL,
  `plan_type` varchar(50) DEFAULT NULL,
  `status` varchar(50) DEFAULT 'active',
  `selection_mode` enum('custom','auto') NOT NULL DEFAULT 'custom',
  `preferred_delivery_day` varchar(50) DEFAULT NULL,
  `start_date` date DEFAULT NULL,
  `end_date` date DEFAULT NULL,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `subscription`
--

INSERT INTO `subscription` (`id`, `user_id`, `plan_type`, `status`, `selection_mode`, `preferred_delivery_day`, `start_date`, `end_date`, `created_at`) VALUES
(1, 4, 'weekly', 'cancelled', 'custom', NULL, '2026-05-04', '2026-05-11', '2026-05-05 05:32:03'),
(2, 4, 'weekly', 'active', 'custom', NULL, '2026-05-05', '2026-05-12', '2026-05-05 05:44:27'),
(3, 4, 'monthly', 'active', 'custom', NULL, '2026-05-05', '2026-06-04', '2026-05-05 05:44:56'),
(4, 6, 'monthly', 'cancelled', 'custom', NULL, '2026-05-08', '2026-06-07', '2026-05-08 17:14:25'),
(5, 6, 'weekly', 'active', 'auto', NULL, '2026-05-08', '2026-05-15', '2026-05-08 18:30:14');

-- --------------------------------------------------------

--
-- Table structure for table `subscription_item`
--

CREATE TABLE `subscription_item` (
  `id` int(11) NOT NULL,
  `subscription_id` int(11) NOT NULL,
  `menu_item_id` int(11) NOT NULL,
  `quantity` int(11) DEFAULT 1,
  `day_index` tinyint(4) DEFAULT NULL,
  `section` varchar(50) DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `subscription_item`
--

INSERT INTO `subscription_item` (`id`, `subscription_id`, `menu_item_id`, `quantity`, `day_index`, `section`) VALUES
(1, 1, 1, 2, NULL, NULL),
(2, 1, 2, 1, NULL, NULL),
(3, 2, 1, 2, NULL, NULL),
(4, 3, 1, 2, NULL, NULL),
(5, 4, 1, 1, NULL, NULL),
(6, 4, 4, 1, NULL, NULL),
(7, 4, 5, 1, NULL, NULL),
(8, 4, 2, 1, NULL, NULL),
(9, 4, 3, 1, NULL, NULL),
(10, 4, 6, 1, NULL, NULL),
(11, 4, 8, 1, NULL, NULL),
(12, 4, 9, 1, NULL, NULL),
(13, 4, 12, 1, NULL, NULL),
(14, 4, 15, 1, NULL, NULL),
(15, 4, 14, 1, NULL, NULL),
(16, 4, 11, 1, NULL, NULL),
(17, 4, 13, 1, NULL, NULL),
(18, 4, 10, 1, NULL, NULL),
(19, 4, 7, 1, NULL, NULL),
(20, 4, 27, 1, NULL, NULL),
(21, 4, 24, 1, NULL, NULL),
(22, 4, 21, 1, NULL, NULL),
(23, 4, 18, 1, NULL, NULL),
(24, 4, 17, 1, NULL, NULL),
(25, 4, 20, 1, NULL, NULL),
(26, 5, 41, 1, 1, 'Breakfast'),
(27, 5, 44, 1, 1, 'Salads'),
(28, 5, 47, 1, 1, 'Soups'),
(29, 5, 20, 1, 1, 'Main Course'),
(30, 5, 55, 1, 1, 'Snacks'),
(31, 5, 1, 1, 2, 'Breakfast'),
(32, 5, 8, 1, 2, 'Salads'),
(33, 5, 24, 1, 2, 'Soups'),
(34, 5, 15, 1, 2, 'Main Course'),
(35, 5, 39, 1, 2, 'Snacks'),
(36, 5, 43, 1, 3, 'Breakfast'),
(37, 5, 45, 1, 3, 'Salads'),
(38, 5, 49, 1, 3, 'Soups'),
(39, 5, 13, 1, 3, 'Main Course'),
(40, 5, 38, 1, 3, 'Snacks'),
(41, 5, 1, 1, 4, 'Breakfast'),
(42, 5, 44, 1, 4, 'Salads'),
(43, 5, 47, 1, 4, 'Soups'),
(44, 5, 17, 1, 4, 'Main Course'),
(45, 5, 38, 1, 4, 'Snacks'),
(46, 5, 1, 1, 5, 'Breakfast'),
(47, 5, 10, 1, 5, 'Salads'),
(48, 5, 27, 1, 5, 'Soups'),
(49, 5, 12, 1, 5, 'Main Course'),
(50, 5, 39, 1, 5, 'Snacks'),
(51, 5, 41, 1, 6, 'Breakfast'),
(52, 5, 8, 1, 6, 'Salads'),
(53, 5, 23, 1, 6, 'Soups'),
(54, 5, 22, 1, 6, 'Main Course'),
(55, 5, 38, 1, 6, 'Snacks'),
(56, 5, 5, 1, 7, 'Breakfast'),
(57, 5, 45, 1, 7, 'Salads'),
(58, 5, 23, 1, 7, 'Soups'),
(59, 5, 15, 1, 7, 'Main Course'),
(60, 5, 54, 1, 7, 'Snacks'),
(61, 5, 52, 1, 7, 'Desserts');

-- --------------------------------------------------------

--
-- Table structure for table `user`
--

CREATE TABLE `user` (
  `id` int(11) NOT NULL,
  `full_name` varchar(100) DEFAULT NULL,
  `email` varchar(100) DEFAULT NULL,
  `phone` varchar(20) DEFAULT NULL,
  `password_hash` varchar(255) DEFAULT NULL,
  `avatar_url` text DEFAULT NULL,
  `is_active` tinyint(1) DEFAULT 1,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp(),
  `last_login` timestamp NULL DEFAULT NULL,
  `role` enum('customer','admin') NOT NULL DEFAULT 'customer'
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `user`
--

INSERT INTO `user` (`id`, `full_name`, `email`, `phone`, `password_hash`, `avatar_url`, `is_active`, `created_at`, `last_login`, `role`) VALUES
(4, 'Fatima Updated', 'fatima@test.com', '999999', '$2b$10$/31HtEt/zSV6AL4Zt9TMWOs6kkA7jf3v/pYo0fLW3X4EneuBrJbdu', NULL, 1, '2026-04-28 17:30:14', NULL, 'customer'),
(5, 'omar najjar', 'omarjohnwick@gmai.com', '70140362', '$2b$10$Ud18YJ.jP8nTHjG7QgdDueiDDSFdADAOWGxskPRZbxm7d6Or66QKe', NULL, 1, '2026-05-07 11:08:31', NULL, 'customer'),
(6, 'Elsy Chami', 'elsy@gmail.com', '70552334', '$2b$10$CSychDBh4em0lnZsXqPgAOLOFasuU8taCH8t3iH5AFzq9xUNIZBOK', NULL, 1, '2026-05-08 17:11:54', NULL, 'customer'),
(7, 'Admin', 'admin@freshfit.com', NULL, '$2b$10$YOklub4bWcqnOrcGxCbOHOeIU7Q0TlUa7sQ6ARRwQ26LcAnGaOGNm', NULL, 1, '2026-05-14 20:01:14', NULL, 'admin');

-- --------------------------------------------------------

--
-- Table structure for table `user_allergies`
--

CREATE TABLE `user_allergies` (
  `id` int(11) NOT NULL,
  `user_id` int(11) NOT NULL,
  `allergy_id` int(11) NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `user_allergies`
--

INSERT INTO `user_allergies` (`id`, `user_id`, `allergy_id`) VALUES
(1, 4, 8);

--
-- Indexes for dumped tables
--

--
-- Indexes for table `allergies`
--
ALTER TABLE `allergies`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `name` (`name`);

--
-- Indexes for table `cart`
--
ALTER TABLE `cart`
  ADD PRIMARY KEY (`id`),
  ADD KEY `user_id` (`user_id`);

--
-- Indexes for table `cart_item`
--
ALTER TABLE `cart_item`
  ADD PRIMARY KEY (`id`),
  ADD KEY `cart_id` (`cart_id`),
  ADD KEY `menu_item_id` (`menu_item_id`);

--
-- Indexes for table `catering_request`
--
ALTER TABLE `catering_request`
  ADD PRIMARY KEY (`id`),
  ADD KEY `user_id` (`user_id`);

--
-- Indexes for table `catering_request_history`
--
ALTER TABLE `catering_request_history`
  ADD PRIMARY KEY (`id`),
  ADD KEY `idx_request` (`catering_request_id`,`changed_at`),
  ADD KEY `changed_by` (`changed_by`);

--
-- Indexes for table `coupon`
--
ALTER TABLE `coupon`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `code` (`code`);

--
-- Indexes for table `coupon_usage`
--
ALTER TABLE `coupon_usage`
  ADD PRIMARY KEY (`id`),
  ADD KEY `user_id` (`user_id`),
  ADD KEY `coupon_id` (`coupon_id`);

--
-- Indexes for table `dietary_profile`
--
ALTER TABLE `dietary_profile`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `user_id` (`user_id`);

--
-- Indexes for table `favorite`
--
ALTER TABLE `favorite`
  ADD PRIMARY KEY (`id`),
  ADD KEY `user_id` (`user_id`),
  ADD KEY `menu_item_id` (`menu_item_id`);

--
-- Indexes for table `loyalty_account`
--
ALTER TABLE `loyalty_account`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `user_id` (`user_id`);

--
-- Indexes for table `menu_item`
--
ALTER TABLE `menu_item`
  ADD PRIMARY KEY (`id`);

--
-- Indexes for table `orders`
--
ALTER TABLE `orders`
  ADD PRIMARY KEY (`id`),
  ADD KEY `user_id` (`user_id`);

--
-- Indexes for table `order_item`
--
ALTER TABLE `order_item`
  ADD PRIMARY KEY (`id`),
  ADD KEY `order_id` (`order_id`),
  ADD KEY `menu_item_id` (`menu_item_id`);

--
-- Indexes for table `order_tracking`
--
ALTER TABLE `order_tracking`
  ADD PRIMARY KEY (`id`),
  ADD KEY `order_id` (`order_id`);

--
-- Indexes for table `password_reset_token`
--
ALTER TABLE `password_reset_token`
  ADD PRIMARY KEY (`id`),
  ADD KEY `user_id` (`user_id`);

--
-- Indexes for table `review`
--
ALTER TABLE `review`
  ADD PRIMARY KEY (`id`),
  ADD KEY `user_id` (`user_id`),
  ADD KEY `menu_item_id` (`menu_item_id`),
  ADD KEY `catering_request_id` (`catering_request_id`);

--
-- Indexes for table `subscription`
--
ALTER TABLE `subscription`
  ADD PRIMARY KEY (`id`),
  ADD KEY `user_id` (`user_id`);

--
-- Indexes for table `subscription_item`
--
ALTER TABLE `subscription_item`
  ADD PRIMARY KEY (`id`),
  ADD KEY `subscription_id` (`subscription_id`),
  ADD KEY `menu_item_id` (`menu_item_id`);

--
-- Indexes for table `user`
--
ALTER TABLE `user`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `email` (`email`);

--
-- Indexes for table `user_allergies`
--
ALTER TABLE `user_allergies`
  ADD PRIMARY KEY (`id`),
  ADD KEY `user_id` (`user_id`),
  ADD KEY `allergy_id` (`allergy_id`);

--
-- AUTO_INCREMENT for dumped tables
--

--
-- AUTO_INCREMENT for table `allergies`
--
ALTER TABLE `allergies`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=11;

--
-- AUTO_INCREMENT for table `cart`
--
ALTER TABLE `cart`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=5;

--
-- AUTO_INCREMENT for table `cart_item`
--
ALTER TABLE `cart_item`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=4;

--
-- AUTO_INCREMENT for table `catering_request`
--
ALTER TABLE `catering_request`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=14;

--
-- AUTO_INCREMENT for table `catering_request_history`
--
ALTER TABLE `catering_request_history`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=2;

--
-- AUTO_INCREMENT for table `coupon`
--
ALTER TABLE `coupon`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=3;

--
-- AUTO_INCREMENT for table `coupon_usage`
--
ALTER TABLE `coupon_usage`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=2;

--
-- AUTO_INCREMENT for table `dietary_profile`
--
ALTER TABLE `dietary_profile`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=3;

--
-- AUTO_INCREMENT for table `favorite`
--
ALTER TABLE `favorite`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=2;

--
-- AUTO_INCREMENT for table `loyalty_account`
--
ALTER TABLE `loyalty_account`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=5;

--
-- AUTO_INCREMENT for table `menu_item`
--
ALTER TABLE `menu_item`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=66;

--
-- AUTO_INCREMENT for table `orders`
--
ALTER TABLE `orders`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=3;

--
-- AUTO_INCREMENT for table `order_item`
--
ALTER TABLE `order_item`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=3;

--
-- AUTO_INCREMENT for table `order_tracking`
--
ALTER TABLE `order_tracking`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=3;

--
-- AUTO_INCREMENT for table `password_reset_token`
--
ALTER TABLE `password_reset_token`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=7;

--
-- AUTO_INCREMENT for table `review`
--
ALTER TABLE `review`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=3;

--
-- AUTO_INCREMENT for table `subscription`
--
ALTER TABLE `subscription`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=6;

--
-- AUTO_INCREMENT for table `subscription_item`
--
ALTER TABLE `subscription_item`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=62;

--
-- AUTO_INCREMENT for table `user`
--
ALTER TABLE `user`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=8;

--
-- AUTO_INCREMENT for table `user_allergies`
--
ALTER TABLE `user_allergies`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=2;

--
-- Constraints for dumped tables
--

--
-- Constraints for table `cart`
--
ALTER TABLE `cart`
  ADD CONSTRAINT `cart_ibfk_1` FOREIGN KEY (`user_id`) REFERENCES `user` (`id`);

--
-- Constraints for table `cart_item`
--
ALTER TABLE `cart_item`
  ADD CONSTRAINT `cart_item_ibfk_1` FOREIGN KEY (`cart_id`) REFERENCES `cart` (`id`),
  ADD CONSTRAINT `cart_item_ibfk_2` FOREIGN KEY (`menu_item_id`) REFERENCES `menu_item` (`id`);

--
-- Constraints for table `catering_request`
--
ALTER TABLE `catering_request`
  ADD CONSTRAINT `catering_request_ibfk_1` FOREIGN KEY (`user_id`) REFERENCES `user` (`id`) ON DELETE CASCADE;

--
-- Constraints for table `catering_request_history`
--
ALTER TABLE `catering_request_history`
  ADD CONSTRAINT `catering_request_history_ibfk_1` FOREIGN KEY (`catering_request_id`) REFERENCES `catering_request` (`id`) ON DELETE CASCADE,
  ADD CONSTRAINT `catering_request_history_ibfk_2` FOREIGN KEY (`changed_by`) REFERENCES `user` (`id`) ON DELETE SET NULL;

--
-- Constraints for table `coupon_usage`
--
ALTER TABLE `coupon_usage`
  ADD CONSTRAINT `coupon_usage_ibfk_1` FOREIGN KEY (`user_id`) REFERENCES `user` (`id`) ON DELETE CASCADE,
  ADD CONSTRAINT `coupon_usage_ibfk_2` FOREIGN KEY (`coupon_id`) REFERENCES `coupon` (`id`) ON DELETE CASCADE;

--
-- Constraints for table `dietary_profile`
--
ALTER TABLE `dietary_profile`
  ADD CONSTRAINT `dietary_profile_ibfk_1` FOREIGN KEY (`user_id`) REFERENCES `user` (`id`) ON DELETE CASCADE;

--
-- Constraints for table `favorite`
--
ALTER TABLE `favorite`
  ADD CONSTRAINT `favorite_ibfk_1` FOREIGN KEY (`user_id`) REFERENCES `user` (`id`) ON DELETE CASCADE,
  ADD CONSTRAINT `favorite_ibfk_2` FOREIGN KEY (`menu_item_id`) REFERENCES `menu_item` (`id`) ON DELETE CASCADE;

--
-- Constraints for table `loyalty_account`
--
ALTER TABLE `loyalty_account`
  ADD CONSTRAINT `loyalty_account_ibfk_1` FOREIGN KEY (`user_id`) REFERENCES `user` (`id`) ON DELETE CASCADE;

--
-- Constraints for table `orders`
--
ALTER TABLE `orders`
  ADD CONSTRAINT `orders_ibfk_1` FOREIGN KEY (`user_id`) REFERENCES `user` (`id`);

--
-- Constraints for table `order_item`
--
ALTER TABLE `order_item`
  ADD CONSTRAINT `order_item_ibfk_1` FOREIGN KEY (`order_id`) REFERENCES `orders` (`id`),
  ADD CONSTRAINT `order_item_ibfk_2` FOREIGN KEY (`menu_item_id`) REFERENCES `menu_item` (`id`);

--
-- Constraints for table `order_tracking`
--
ALTER TABLE `order_tracking`
  ADD CONSTRAINT `order_tracking_ibfk_1` FOREIGN KEY (`order_id`) REFERENCES `orders` (`id`);

--
-- Constraints for table `password_reset_token`
--
ALTER TABLE `password_reset_token`
  ADD CONSTRAINT `password_reset_token_ibfk_1` FOREIGN KEY (`user_id`) REFERENCES `user` (`id`) ON DELETE CASCADE;

--
-- Constraints for table `review`
--
ALTER TABLE `review`
  ADD CONSTRAINT `review_ibfk_1` FOREIGN KEY (`user_id`) REFERENCES `user` (`id`) ON DELETE CASCADE,
  ADD CONSTRAINT `review_ibfk_2` FOREIGN KEY (`menu_item_id`) REFERENCES `menu_item` (`id`) ON DELETE CASCADE,
  ADD CONSTRAINT `review_ibfk_3` FOREIGN KEY (`catering_request_id`) REFERENCES `catering_request` (`id`) ON DELETE CASCADE;

--
-- Constraints for table `subscription`
--
ALTER TABLE `subscription`
  ADD CONSTRAINT `subscription_ibfk_1` FOREIGN KEY (`user_id`) REFERENCES `user` (`id`) ON DELETE CASCADE;

--
-- Constraints for table `subscription_item`
--
ALTER TABLE `subscription_item`
  ADD CONSTRAINT `subscription_item_ibfk_1` FOREIGN KEY (`subscription_id`) REFERENCES `subscription` (`id`) ON DELETE CASCADE,
  ADD CONSTRAINT `subscription_item_ibfk_2` FOREIGN KEY (`menu_item_id`) REFERENCES `menu_item` (`id`) ON DELETE CASCADE;

--
-- Constraints for table `user_allergies`
--
ALTER TABLE `user_allergies`
  ADD CONSTRAINT `user_allergies_ibfk_1` FOREIGN KEY (`user_id`) REFERENCES `user` (`id`) ON DELETE CASCADE,
  ADD CONSTRAINT `user_allergies_ibfk_2` FOREIGN KEY (`allergy_id`) REFERENCES `allergies` (`id`) ON DELETE CASCADE;
COMMIT;

/*!40101 SET CHARACTER_SET_CLIENT=@OLD_CHARACTER_SET_CLIENT */;
/*!40101 SET CHARACTER_SET_RESULTS=@OLD_CHARACTER_SET_RESULTS */;
/*!40101 SET COLLATION_CONNECTION=@OLD_COLLATION_CONNECTION */;
