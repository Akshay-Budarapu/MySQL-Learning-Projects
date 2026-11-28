-- MySQL dump 10.13  Distrib 8.0.44, for Win64 (x86_64)
--
-- Host: localhost    Database: a01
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
-- Table structure for table `store_sales`
--

DROP TABLE IF EXISTS `store_sales`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `store_sales` (
  `order_id` int DEFAULT NULL,
  `customer_name` varchar(50) DEFAULT NULL,
  `product_category` varchar(30) DEFAULT NULL,
  `order_amount` int DEFAULT NULL,
  `quantity` int DEFAULT NULL,
  `order_year` int DEFAULT NULL,
  `region` varchar(20) DEFAULT NULL,
  `discount` int DEFAULT NULL,
  `loyalty_status` varchar(20) DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `store_sales`
--

LOCK TABLES `store_sales` WRITE;
/*!40000 ALTER TABLE `store_sales` DISABLE KEYS */;
INSERT INTO `store_sales` VALUES (1,'Amit','Electronics',12000,2,2022,'North',3000,'Silver'),(2,'Neha','Clothing',8000,4,2023,'South',NULL,'Gold'),(3,'Rahul','Electronics',45000,6,2021,'East',NULL,'Gold'),(4,'Priya','Furniture',30000,3,2022,'West',3000,'Silver'),(5,'Karan','Clothing',6000,1,2024,'North',NULL,'Silver'),(6,'Sneha','Furniture',70000,8,2020,'South',NULL,'Platinum'),(7,'Vikas','Electronics',15000,2,2021,'West',3000,'Silver'),(8,'Anjali','Clothing',25000,5,2022,'East',NULL,'Gold');
/*!40000 ALTER TABLE `store_sales` ENABLE KEYS */;
UNLOCK TABLES;
/*!40103 SET TIME_ZONE=@OLD_TIME_ZONE */;

/*!40101 SET SQL_MODE=@OLD_SQL_MODE */;
/*!40014 SET FOREIGN_KEY_CHECKS=@OLD_FOREIGN_KEY_CHECKS */;
/*!40014 SET UNIQUE_CHECKS=@OLD_UNIQUE_CHECKS */;
/*!40101 SET CHARACTER_SET_CLIENT=@OLD_CHARACTER_SET_CLIENT */;
/*!40101 SET CHARACTER_SET_RESULTS=@OLD_CHARACTER_SET_RESULTS */;
/*!40101 SET COLLATION_CONNECTION=@OLD_COLLATION_CONNECTION */;
/*!40111 SET SQL_NOTES=@OLD_SQL_NOTES */;

-- Dump completed on 2026-08-02 17:13:50
