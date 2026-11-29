-- ==========================================================
-- Database: db_kopi_asik
-- SMK Taruna Bhakti - Uji Level Kompetensi Keahlian RPL
-- ==========================================================

CREATE DATABASE IF NOT EXISTS `db_kopi_asik`;
USE `db_kopi_asik`;

-- 1. Table Users
DROP TABLE IF EXISTS `order_items`;
DROP TABLE IF EXISTS `orders`;
DROP TABLE IF EXISTS `products`;
DROP TABLE IF EXISTS `categories`;
DROP TABLE IF EXISTS `users`;

CREATE TABLE `users` (
  `id` INT AUTO_INCREMENT PRIMARY KEY,
  `name` VARCHAR(100) NOT NULL,
  `email` VARCHAR(100) NOT NULL UNIQUE,
  `password` VARCHAR(255) NOT NULL,
  `role` ENUM('admin', 'costumer') NOT NULL DEFAULT 'costumer',
  `phone` VARCHAR(20) DEFAULT NULL,
  `created_at` TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  `updated_at` TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- 2. Table Categories
CREATE TABLE `categories` (
  `id` INT AUTO_INCREMENT PRIMARY KEY,
  `name` VARCHAR(100) NOT NULL,
  `description` VARCHAR(255) DEFAULT NULL,
  `created_at` TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  `updated_at` TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- 3. Table Products
CREATE TABLE `products` (
  `id` INT AUTO_INCREMENT PRIMARY KEY,
  `category_id` INT NOT NULL,
  `name` VARCHAR(150) NOT NULL,
  `description` TEXT DEFAULT NULL,
  `price` DECIMAL(12, 2) NOT NULL DEFAULT 0.00,
  `stock` INT NOT NULL DEFAULT 0,
  `image` TEXT DEFAULT NULL,
  `created_at` TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  `updated_at` TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  CONSTRAINT `fk_products_category` FOREIGN KEY (`category_id`) REFERENCES `categories`(`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- 4. Table Orders
CREATE TABLE `orders` (
  `id` INT AUTO_INCREMENT PRIMARY KEY,
  `order_number` VARCHAR(50) NOT NULL UNIQUE,
  `user_id` INT NOT NULL,
  `customer_name` VARCHAR(100) NOT NULL,
  `total_amount` DECIMAL(12, 2) NOT NULL DEFAULT 0.00,
  `payment_method` VARCHAR(50) NOT NULL DEFAULT 'Cash',
  `notes` TEXT DEFAULT NULL,
  `status` ENUM('pending', 'processing', 'completed', 'cancelled') NOT NULL DEFAULT 'pending',
  `created_at` TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  `updated_at` TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  CONSTRAINT `fk_orders_user` FOREIGN KEY (`user_id`) REFERENCES `users`(`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- 5. Table Order Items
CREATE TABLE `order_items` (
  `id` INT AUTO_INCREMENT PRIMARY KEY,
  `order_id` INT NOT NULL,
  `product_id` INT NOT NULL,
  `quantity` INT NOT NULL DEFAULT 1,
  `price` DECIMAL(12, 2) NOT NULL DEFAULT 0.00,
  `subtotal` DECIMAL(12, 2) NOT NULL DEFAULT 0.00,
  CONSTRAINT `fk_order_items_order` FOREIGN KEY (`order_id`) REFERENCES `orders`(`id`) ON DELETE CASCADE,
  CONSTRAINT `fk_order_items_product` FOREIGN KEY (`product_id`) REFERENCES `products`(`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- ==========================================================
-- SEED DATA AWAL & TERBARU
-- ==========================================================

-- Seed Akun Pengujian
INSERT INTO `users` (`id`, `name`, `email`, `password`, `role`, `phone`) VALUES
(1, 'Rakha Kautsar (Admin)', 'admin@kopiasik.com', '$2b$10$cCVODyRQwD8Qtua0MD/6jOI6Dcpny4wm3eKD0uVOL3CQWrrVQEtv2', 'admin', '089876543210'),
(2, 'Rakha Kautsar', 'user@kopiasik.com', '$2b$10$Gr9ve8Ce6uhn9wULSSR.a.NNrfAAIg6ZoWkLh2pVrKOaQZvz5S20C', 'costumer', '089876543210');

-- Seed Kategori
INSERT INTO `categories` (`id`, `name`, `description`) VALUES
(1, 'Coffee', 'Aneka seduhan kopi espresso dan susu pilihan'),
(2, 'Non-Coffee', 'Minuman segar teh, cokelat, dan matcha'),
(3, 'Pastry & Bakery', 'Kue dan roti pelengkap santai'),
(4, 'Snack', 'Camilan gurih dan renyah');

-- Seed Produk Menu
INSERT INTO `products` (`id`, `category_id`, `name`, `description`, `price`, `stock`, `image`) VALUES
(1, 1, 'Cafe Latte', 'Espresso klasik berpadu dengan steamed milk lembut dan busa tipis di atasnya.', 24000.00, 35, 'latte.jpg'),
(2, 1, 'Caramel Macchiato', 'Espresso dipadu sirup vanilla, susu hangat, dan drizzle saus karamel lezat.', 28000.00, 25, 'caramel_macchiato.jpg'),
(3, 1, 'Americano', 'Double shot espresso murni dengan air panas, aroma kopi bold dan segar.', 18000.00, 40, 'americano.jpg'),
(4, 1, 'Cappuccino', 'Keseimbangan seimbang antara espresso kaya rasa, steamed milk, dan busa tebal.', 24000.00, 30, 'cappuccino.jpg'),
(5, 2, 'Matcha Green Tea Latte', 'Bubuk matcha murni dari Jepang dengan susu segar yang creamy dan harum.', 26000.00, 20, 'matcha.jpg'),
(6, 2, 'Signature Chocolate', 'Cokelat belgia pekat dipadukan susu manis gurih yang menenangkan.', 25000.00, 25, 'chocolate.jpg'),
(7, 3, 'Butter Croissant', 'Croissant renyah berlapis dengan aroma butter prancis yang wangi.', 22000.00, 15, 'croissant.jpg'),
(8, 4, 'Truffle French Fries', 'Kentang goreng renyah dengan taburan bumbu rempah dan aroma minyak truffle.', 20000.00, 30, 'fries.jpg');

-- Seed Transaksi Dummy Awal
INSERT INTO `orders` (`id`, `order_number`, `user_id`, `customer_name`, `total_amount`, `payment_method`, `notes`, `status`) VALUES
(1, 'ORD-20261113-001', 2, 'Rakha Kautsar', 48000.00, 'Cash', 'Less ice ya kak', 'completed');

-- Seed Rincian Pesanan
INSERT INTO `order_items` (`id`, `order_id`, `product_id`, `quantity`, `price`, `subtotal`) VALUES
(1, 1, 1, 2, 24000.00, 48000.00);
