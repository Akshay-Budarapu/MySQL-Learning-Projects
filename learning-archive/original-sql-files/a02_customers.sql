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
-- Table structure for table `customers`
--

DROP TABLE IF EXISTS `customers`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `customers` (
  `customer_id` int NOT NULL,
  `name` varchar(50) DEFAULT NULL,
  `city` varchar(50) DEFAULT NULL,
  `phone` varchar(15) DEFAULT NULL,
  `signup_date` date DEFAULT NULL,
  `referral_id` int DEFAULT NULL,
  PRIMARY KEY (`customer_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `customers`
--

LOCK TABLES `customers` WRITE;
/*!40000 ALTER TABLE `customers` DISABLE KEYS */;
INSERT INTO `customers` VALUES (1,'Kajal','Ahmedabad','9876543210','2023-01-01',NULL),(2,'Rahul','Surat',NULL,'2023-01-05',1),(3,'Neha','Mumbai','9999999999','2023-01-10',NULL),(4,'Amit','Delhi','8888888888','2023-01-12',2),(5,'Riya','Pune',NULL,'2023-01-15',NULL),(6,'Sohan','Jaipur','7777777777','2023-01-20',3),(7,'Priya','Ahmedabad','6666666666','2023-01-22',NULL),(8,'Ankit','Surat',NULL,'2023-01-25',2),(9,'Meena','Mumbai','5555555555','2023-01-28',NULL),(10,'Rohit','Delhi','4444444444','2023-02-01',5),(11,'Simran','Pune',NULL,'2023-02-05',NULL),(12,'Arjun','Jaipur','3333333333','2023-02-08',4),(13,'Pooja','Ahmedabad','2222222222','2023-02-10',NULL),(14,'Vikas','Surat',NULL,'2023-02-12',6),(15,'Sneha','Mumbai','1111111111','2023-02-15',NULL),(16,'Karan','Delhi',NULL,'2023-02-18',7),(17,'Tina','Pune','9998887777','2023-02-20',NULL),(18,'Nikhil','Jaipur',NULL,'2023-02-22',8),(19,'Deepak','Ahmedabad','8887776666','2023-02-25',NULL),(20,'Asha','Surat',NULL,'2023-02-28',9);
/*!40000 ALTER TABLE `customers` ENABLE KEYS */;
UNLOCK TABLES;
/*!40103 SET TIME_ZONE=@OLD_TIME_ZONE */;

/*!40101 SET SQL_MODE=@OLD_SQL_MODE */;
/*!40014 SET FOREIGN_KEY_CHECKS=@OLD_FOREIGN_KEY_CHECKS */;
/*!40014 SET UNIQUE_CHECKS=@OLD_UNIQUE_CHECKS */;
/*!40101 SET CHARACTER_SET_CLIENT=@OLD_CHARACTER_SET_CLIENT */;
/*!40101 SET CHARACTER_SET_RESULTS=@OLD_CHARACTER_SET_RESULTS */;
/*!40101 SET COLLATION_CONNECTION=@OLD_COLLATION_CONNECTION */;
/*!40111 SET SQL_NOTES=@OLD_SQL_NOTES */;

-- Dump completed on 2026-08-02 17:13:41
