-- MySQL dump 10.13  Distrib 8.0.44, for Win64 (x86_64)
--
-- Host: localhost    Database: a02
-- ------------------------------------------------------
-- Server version	8.0.44

/*!40101 SET @OLD_CHARACTER_SET_CLIENT=@@CHARACTER_SET_CLIENT */;
/*!40101 SET @OLD_CHARACTER_SET_RESULTS=@@CHARACTER_SET_RESULTS */;
/*!40101 SET @OLD_COLLATION_CONNECTION=@@COLLATION_CONNECTION */;
/*!50503 SET NAMES utf8 */;
/*!40103 SET @OLD_TIME_ZONE=@@TIME_ZONE */;
/*!40103 SET TIME_ZONE='+00:00' */;
/*!40014 SET @OLD_UNIQUE_CHECKS=@@UNIQUE_CHECKS, UNIQUE_CHECKS=0 */;
/*!40014 SET @OLD_FOREIGN_KEY_CHECKS=@@FOREIGN_KEY_CHECKS, FOREIGN_KEY_CHECKS=0 */;
/*!40101 SET @OLD_SQL_MODE=@@SQL_MODE, SQL_MODE='NO_AUTO_VALUE_ON_ZERO' */;
/*!40111 SET @OLD_SQL_NOTES=@@SQL_NOTES, SQL_NOTES=0 */;

--
-- Table structure for table `menu_items`
--

DROP TABLE IF EXISTS `menu_items`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `menu_items` (
  `item_id` int NOT NULL,
  `restaurant_id` int DEFAULT NULL,
  `item_name` varchar(50) DEFAULT NULL,
  `price` int DEFAULT NULL,
  `category` varchar(50) DEFAULT NULL,
  `availability` varchar(10) DEFAULT NULL,
  PRIMARY KEY (`item_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `menu_items`
--

LOCK TABLES `menu_items` WRITE;
/*!40000 ALTER TABLE `menu_items` DISABLE KEYS */;
INSERT INTO `menu_items` VALUES (1,101,'Paneer Tikka',250,'Starter','Yes'),(2,101,'Dal Makhani',300,'Main',NULL),(3,102,'Margherita',400,'Pizza','Yes'),(4,103,'Pasta',350,'Italian','Yes'),(5,104,'Burger',200,'Fast Food','Yes'),(6,105,'Thali',500,'Main',NULL),(7,106,'Chicken Curry',450,'Main','Yes'),(8,107,'Cold Coffee',150,'Beverage','Yes'),(9,108,'Sandwich',180,'Fast Food',NULL),(10,109,'Fries',120,'Snacks','Yes'),(11,110,'Biryani',300,'Main','Yes'),(12,111,'Pizza Combo',600,'Combo',NULL),(13,112,'Salad',200,'Healthy','Yes'),(14,113,'Butter Naan',50,'Bread','Yes'),(15,114,'White Sauce Pasta',350,'Italian',NULL),(16,115,'Vada Pav',80,'Snacks','Yes'),(17,116,'Meal Combo',700,'Combo','Yes'),(18,117,'Wrap',150,'Fast Food',NULL),(19,118,'Dal Baati',400,'Main','Yes'),(20,119,'Samosa',30,'Snacks','Yes');
/*!40000 ALTER TABLE `menu_items` ENABLE KEYS */;
UNLOCK TABLES;
/*!40103 SET TIME_ZONE=@OLD_TIME_ZONE */;

/*!40101 SET SQL_MODE=@OLD_SQL_MODE */;
/*!40014 SET FOREIGN_KEY_CHECKS=@OLD_FOREIGN_KEY_CHECKS */;
/*!40014 SET UNIQUE_CHECKS=@OLD_UNIQUE_CHECKS */;
/*!40101 SET CHARACTER_SET_CLIENT=@OLD_CHARACTER_SET_CLIENT */;
/*!40101 SET CHARACTER_SET_RESULTS=@OLD_CHARACTER_SET_RESULTS */;
/*!40101 SET COLLATION_CONNECTION=@OLD_COLLATION_CONNECTION */;
/*!40111 SET SQL_NOTES=@OLD_SQL_NOTES */;

-- Dump completed on 2026-08-02 17:13:42
