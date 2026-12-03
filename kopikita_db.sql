-- MySQL dump 10.13  Distrib 8.0.46, for Win64 (x86_64)
--
-- Host: 127.0.0.1    Database: kopikita_db
-- ------------------------------------------------------
-- Server version	8.4.3

/*!40101 SET @OLD_CHARACTER_SET_CLIENT=@@CHARACTER_SET_CLIENT */;
/*!40101 SET @OLD_CHARACTER_SET_RESULTS=@@CHARACTER_SET_RESULTS */;
/*!40101 SET @OLD_COLLATION_CONNECTION=@@COLLATION_CONNECTION */;
/*!50503 SET NAMES utf8mb4 */;
/*!40103 SET @OLD_TIME_ZONE=@@TIME_ZONE */;
/*!40103 SET TIME_ZONE='+00:00' */;
/*!40014 SET @OLD_UNIQUE_CHECKS=@@UNIQUE_CHECKS, UNIQUE_CHECKS=0 */;
/*!40014 SET @OLD_FOREIGN_KEY_CHECKS=@@FOREIGN_KEY_CHECKS, FOREIGN_KEY_CHECKS=0 */;
/*!40101 SET @OLD_SQL_MODE=@@SQL_MODE, SQL_MODE='NO_AUTO_VALUE_ON_ZERO' */;
/*!40111 SET @OLD_SQL_NOTES=@@SQL_NOTES, SQL_NOTES=0 */;

--
-- Table structure for table `cart_items`
--

DROP TABLE IF EXISTS `cart_items`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `cart_items` (
  `id` int NOT NULL AUTO_INCREMENT,
  `user_id` int NOT NULL,
  `product_id` int NOT NULL,
  `quantity` int NOT NULL DEFAULT '1',
  `created_at` timestamp NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  UNIQUE KEY `unique_user_product` (`user_id`,`product_id`),
  KEY `fk_cart_product` (`product_id`),
  CONSTRAINT `fk_cart_product` FOREIGN KEY (`product_id`) REFERENCES `products` (`id`) ON DELETE CASCADE ON UPDATE CASCADE,
  CONSTRAINT `fk_cart_user` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`) ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=43 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `cart_items`
--

LOCK TABLES `cart_items` WRITE;
/*!40000 ALTER TABLE `cart_items` DISABLE KEYS */;
INSERT INTO `cart_items` VALUES (27,4,16,1,'2026-11-29 04:24:55'),(42,7,17,1,'2026-12-03 09:56:59');
/*!40000 ALTER TABLE `cart_items` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `categories`
--

DROP TABLE IF EXISTS `categories`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `categories` (
  `id` int NOT NULL AUTO_INCREMENT,
  `name` varchar(100) NOT NULL,
  `description` text,
  `created_at` timestamp NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`)
) ENGINE=InnoDB AUTO_INCREMENT=9 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `categories`
--

LOCK TABLES `categories` WRITE;
/*!40000 ALTER TABLE `categories` DISABLE KEYS */;
INSERT INTO `categories` VALUES (2,'Non-Coffee','Minuman tanpa kopi','2026-11-11 12:04:36'),(3,'Tea','Berbagai jenis minuman teh','2026-11-11 12:04:36'),(4,'Signature','Minuman khas KopiKita','2026-11-11 12:04:36'),(5,'Food','Makanan dan camilan KopiKita','2026-11-12 07:19:31'),(6,'Dessert','Aneka makanan penutup KopiKita','2026-11-12 13:36:59'),(7,'Coffee','Berbagai jenis minuman kopi','2026-11-12 13:42:03');
/*!40000 ALTER TABLE `categories` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `order_details`
--

DROP TABLE IF EXISTS `order_details`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `order_details` (
  `id` int NOT NULL AUTO_INCREMENT,
  `order_id` int NOT NULL,
  `product_id` int NOT NULL,
  `quantity` int NOT NULL,
  `price` decimal(12,2) NOT NULL,
  `subtotal` decimal(12,2) NOT NULL,
  PRIMARY KEY (`id`),
  KEY `order_id` (`order_id`),
  KEY `product_id` (`product_id`),
  CONSTRAINT `order_details_ibfk_1` FOREIGN KEY (`order_id`) REFERENCES `orders` (`id`) ON DELETE CASCADE ON UPDATE CASCADE,
  CONSTRAINT `order_details_ibfk_2` FOREIGN KEY (`product_id`) REFERENCES `products` (`id`) ON DELETE RESTRICT ON UPDATE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=33 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `order_details`
--

LOCK TABLES `order_details` WRITE;
/*!40000 ALTER TABLE `order_details` DISABLE KEYS */;
INSERT INTO `order_details` VALUES (1,1,1,2,18000.00,36000.00),(2,2,1,2,18000.00,36000.00),(3,3,1,1,18000.00,18000.00),(4,4,1,1,18000.00,18000.00),(5,5,1,2,18000.00,36000.00),(6,6,1,1,18000.00,18000.00),(7,6,2,1,20000.00,20000.00),(8,6,4,1,22000.00,22000.00),(9,6,9,1,28000.00,28000.00),(10,6,12,1,25000.00,25000.00),(11,7,16,1,20000.00,20000.00),(12,8,5,2,20000.00,40000.00),(13,8,16,1,20000.00,20000.00),(14,9,1,1,18000.00,18000.00),(15,10,16,1,20000.00,20000.00),(16,11,13,1,12000.00,12000.00),(17,12,17,1,20000.00,20000.00),(18,13,1,1,18000.00,18000.00),(19,13,12,2,25000.00,50000.00),(20,13,17,1,20000.00,20000.00),(21,14,17,2,20000.00,40000.00),(22,15,17,1,20000.00,20000.00),(23,16,15,1,15000.00,15000.00),(24,17,17,1,20000.00,20000.00),(25,18,76,1,25000.00,25000.00),(26,19,17,2,20000.00,40000.00),(27,20,15,1,15000.00,15000.00),(28,21,15,2,15000.00,30000.00),(29,21,76,2,25000.00,50000.00),(30,22,17,2,20000.00,40000.00),(31,23,16,1,20000.00,20000.00),(32,24,17,1,20000.00,20000.00);
/*!40000 ALTER TABLE `order_details` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `orders`
--

DROP TABLE IF EXISTS `orders`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `orders` (
  `id` int NOT NULL AUTO_INCREMENT,
  `user_id` int NOT NULL,
  `total_price` decimal(12,2) NOT NULL,
  `status` enum('Pending','Diproses','Selesai','Dibatalkan') DEFAULT 'Pending',
  `payment_method` varchar(50) DEFAULT 'Cash',
  `created_at` timestamp NULL DEFAULT CURRENT_TIMESTAMP,
  `customer_name` varchar(100) DEFAULT NULL,
  `customer_phone` varchar(20) DEFAULT NULL,
  `customer_address` text,
  PRIMARY KEY (`id`),
  KEY `user_id` (`user_id`),
  CONSTRAINT `orders_ibfk_1` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`) ON DELETE RESTRICT ON UPDATE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=25 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `orders`
--

LOCK TABLES `orders` WRITE;
/*!40000 ALTER TABLE `orders` DISABLE KEYS */;
INSERT INTO `orders` VALUES (1,3,36000.00,'Selesai','Cash','2026-11-12 01:44:08',NULL,NULL,NULL),(2,3,36000.00,'Diproses','Cash','2026-11-12 01:52:06',NULL,NULL,NULL),(3,3,18000.00,'Selesai','Cash','2026-11-12 02:26:49',NULL,NULL,NULL),(4,3,18000.00,'Pending','Cash','2026-11-12 02:27:01',NULL,NULL,NULL),(5,3,36000.00,'Selesai','Cash','2026-11-12 04:09:36',NULL,NULL,NULL),(6,3,113000.00,'Pending','Cash','2026-11-12 14:23:16',NULL,NULL,NULL),(7,3,20000.00,'Pending','QRIS','2026-11-12 14:30:20',NULL,NULL,NULL),(8,3,60000.00,'Pending','QRIS','2026-11-17 01:21:35',NULL,NULL,NULL),(9,3,18000.00,'Pending','Transfer','2026-11-23 04:18:02',NULL,NULL,NULL),(10,3,20000.00,'Pending','Cash','2026-11-24 01:06:04',NULL,NULL,NULL),(11,4,12000.00,'Selesai','QRIS','2026-11-24 01:14:44',NULL,NULL,NULL),(12,4,20000.00,'Dibatalkan','QRIS','2026-11-28 12:09:21',NULL,NULL,NULL),(13,5,88000.00,'Diproses','QRIS','2026-11-29 03:58:32',NULL,NULL,NULL),(14,4,40000.00,'Selesai','Cash','2026-11-29 04:24:37','ica','0812846445','jl mhsnaka'),(15,6,20000.00,'Pending','Cash','2026-12-01 06:48:39','ipa','09821811928','hsava'),(16,6,15000.00,'Selesai','Cash','2026-12-01 06:53:08','ipaaa','08123694852','jl msjajaj'),(17,7,20000.00,'Selesai','Cash','2026-12-01 07:21:20','nirmala','08121212121212','vahajaj'),(18,7,25000.00,'Pending','Cash','2026-12-02 07:16:45','nirmal','081284948191','vajajanjwjs'),(19,7,40000.00,'Selesai','Cash','2026-12-02 07:33:13','nirmala','0999999999999','tgrfgh'),(20,7,15000.00,'Diproses','Cash','2026-12-02 07:38:31','nirmala','099999654325','jssbvs'),(21,7,80000.00,'Selesai','Cash','2026-12-02 07:48:12','mala','091234456773','jdbsn s'),(22,7,40000.00,'Pending','Cash','2026-12-03 08:28:26','n n  kn','jkjkjkjkjkjkkj','jnjnjn'),(23,7,20000.00,'Pending','Cash','2026-12-03 08:45:44','jbssn','i1028328818','ebhsba'),(24,7,20000.00,'Pending','Cash','2026-12-03 08:57:09','djaj','023949u2929','jdbbjbnsb nb naja');
/*!40000 ALTER TABLE `orders` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `products`
--

DROP TABLE IF EXISTS `products`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `products` (
  `id` int NOT NULL AUTO_INCREMENT,
  `category_id` int NOT NULL,
  `name` varchar(150) NOT NULL,
  `description` text,
  `price` decimal(12,2) NOT NULL,
  `stock` int DEFAULT '0',
  `image` varchar(255) DEFAULT NULL,
  `created_at` timestamp NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  KEY `category_id` (`category_id`),
  CONSTRAINT `products_ibfk_1` FOREIGN KEY (`category_id`) REFERENCES `categories` (`id`) ON DELETE RESTRICT ON UPDATE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=77 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `products`
--

LOCK TABLES `products` WRITE;
/*!40000 ALTER TABLE `products` DISABLE KEYS */;
INSERT INTO `products` VALUES (1,4,'Kopi Susu Gula Aren','Kopi susu dengan gula aren',18000.00,14,'/uploads/1794447162264-702641428.jpg','2026-11-12 01:31:57'),(2,2,'Chocolate','Minuman cokelat dengan susu segar',20000.00,39,'/uploads/1794492823812-974443755.jpg','2026-11-12 13:42:33'),(3,2,'Matcha Latte','Matcha dengan susu creamy',22000.00,50,'/uploads/1794492814483-788216514.jpg','2026-11-12 13:42:33'),(4,2,'Red Velvet','Minuman red velvet dengan susu',22000.00,49,'/uploads/1794492803329-613494767.jpg','2026-11-12 13:42:33'),(5,2,'Taro Latte','Minuman taro lembut dan manis',20000.00,48,'/uploads/1794492794050-57210657.jpg','2026-11-12 13:42:33'),(6,5,'Chicken Sandwich','Roti isi ayam dan sayuran segar',25000.00,30,'/uploads/1794492784215-562009727.jpg','2026-11-12 13:42:33'),(7,5,'Beef Sandwich','Roti isi daging sapi dan sayuran',28000.00,30,'/uploads/1794492774333-277520550.jpg','2026-11-12 13:42:33'),(8,5,'French Fries','Kentang goreng renyah',18000.00,30,'/uploads/1794492762933-511480592.jpg','2026-11-12 13:42:33'),(9,5,'Chicken Rice Bowl','Nasi dengan ayam dan saus spesial',28000.00,29,'/uploads/1794492901255-194203401.jpg','2026-11-12 13:42:33'),(10,6,'Chocolate Brownies','Brownies cokelat lembut',18000.00,20,'/uploads/1794492749951-872362376.jpg','2026-11-12 13:42:33'),(11,6,'Croissant','Pastry renyah dan lembut',20000.00,20,'/uploads/1794492741082-447524252.jpg','2026-11-12 13:42:33'),(12,6,'Cheesecake','Kue keju dengan tekstur creamy',25000.00,17,'/uploads/1794492732852-676563440.jpg','2026-11-12 13:42:33'),(13,6,'Donut','Donat manis dengan topping cokelat',12000.00,19,'/uploads/1794492723253-359253307.jpg','2026-11-12 13:42:33'),(15,7,'Americano','Espresso dengan air dan es',15000.00,46,'/uploads/1794492862800-985281563.jpg','2026-11-12 13:42:33'),(16,7,'Cafe Latte','Espresso dengan susu creamy',20000.00,46,'/uploads/1794492695462-554463142.jpg','2026-11-12 13:42:33'),(17,7,'Cappuccino','Espresso dengan foam susu lembut',20000.00,39,'/uploads/1794492683451-999756735.jpg','2026-11-12 13:42:33'),(76,7,'latte','gsha',25000.00,25,'/uploads/1796109771778-948504023.jpg','2026-12-01 07:22:51');
/*!40000 ALTER TABLE `products` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `users`
--

DROP TABLE IF EXISTS `users`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `users` (
  `id` int NOT NULL AUTO_INCREMENT,
  `name` varchar(100) NOT NULL,
  `email` varchar(100) NOT NULL,
  `password` varchar(255) NOT NULL,
  `role` enum('admin','customer') DEFAULT 'customer',
  `created_at` timestamp NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  UNIQUE KEY `email` (`email`)
) ENGINE=InnoDB AUTO_INCREMENT=8 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `users`
--

LOCK TABLES `users` WRITE;
/*!40000 ALTER TABLE `users` DISABLE KEYS */;
INSERT INTO `users` VALUES (1,'Cipa','cipa@gmail.com','$2b$10$/Im20gR68xUJBUVMKUDtgeWZP/MokQGtJYHaX6vBrFifnOF9XjG8y','customer','2026-11-11 12:16:38'),(2,'gudut','gudut@gmail.com','$2b$10$eehMlDleF.0.fKMxO3WQm.QanWe96F4iAmhWNRcxrBKVvNKewvTmG','admin','2026-11-12 01:18:47'),(3,'cipuy','cipuy@gmail.com','$2b$10$hwevj95uKhFsOB9uH701a.n4AfX9VBnrIEjKz4.BAGMSf9s16JOBe','customer','2026-11-12 01:41:30'),(4,'ica','ica@gmail.com','$2b$10$zZeCgARYKNmQAIPCRJMoO.VU5qz4pVMDuXtJF9Lc8gCXQpgA5HGSq','customer','2026-11-24 01:14:16'),(5,'marsya','marsya@gmail.com','$2b$10$rt9tWVhJXZbsyPOF8WpBHOv7VYUHil9HQd1FrIFEBfd17EA3dSPxS','customer','2026-11-29 03:53:35'),(6,'ipa','ipa@gmail.com','$2b$10$VbJPvf3BO488bTvmykOGEO/8rZSXpyHGvKD3DzUo3TFXOssqt8BFe','customer','2026-12-01 06:45:05'),(7,'nirmala','nirmala@gmail.com','$2b$10$PHstN7q8HyUa1BRYPgGx2.4THE6D/zhOET73lQ7XOFeZnQGzAaZ4C','customer','2026-12-01 07:20:09');
/*!40000 ALTER TABLE `users` ENABLE KEYS */;
UNLOCK TABLES;
/*!40103 SET TIME_ZONE=@OLD_TIME_ZONE */;

/*!40101 SET SQL_MODE=@OLD_SQL_MODE */;
/*!40014 SET FOREIGN_KEY_CHECKS=@OLD_FOREIGN_KEY_CHECKS */;
/*!40014 SET UNIQUE_CHECKS=@OLD_UNIQUE_CHECKS */;
/*!40101 SET CHARACTER_SET_CLIENT=@OLD_CHARACTER_SET_CLIENT */;
/*!40101 SET CHARACTER_SET_RESULTS=@OLD_CHARACTER_SET_RESULTS */;
/*!40101 SET COLLATION_CONNECTION=@OLD_COLLATION_CONNECTION */;
/*!40111 SET SQL_NOTES=@OLD_SQL_NOTES */;

-- Dump completed on 2026-12-03 18:02:19
