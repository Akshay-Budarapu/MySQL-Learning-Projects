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
-- Table structure for table `restaurants`
--

DROP TABLE IF EXISTS `restaurants`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `restaurants` (
  `restaurant_id` int NOT NULL,
  `name` varchar(50) DEFAULT NULL,
  `city` varchar(50) DEFAULT NULL,
  `rating` decimal(2,1) DEFAULT NULL,
  `cuisine` varchar(50) DEFAULT NULL,
  `opening_date` date DEFAULT NULL,
  PRIMARY KEY (`restaurant_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `restaurants`
--

LOCK TABLES `restaurants` WRITE;
/*!40000 ALTER TABLE `restaurants` DISABLE KEYS */;
INSERT INTO `restaurants` VALUES (101,'Spice Hub','Ahmedabad',4.5,'Indian','2022-01-01'),(102,'Pizza Point','Surat',NULL,'Italian','2022-03-01'),(103,'Food Court','Mumbai',4.2,'Multi',NULL),(104,'Burger Zone','Delhi',4.0,'Fast Food','2022-05-01'),(105,'Royal Dine','Pune',NULL,'Indian','2022-06-01'),(106,'Tandoori Nights','Jaipur',4.3,'Indian',NULL),(107,'Cafe Coffee','Ahmedabad',4.1,'Cafe','2022-07-01'),(108,'Urban Bites','Surat',NULL,'Multi','2022-08-01'),(109,'Food Express','Mumbai',4.4,'Fast Food',NULL),(110,'Spicy Treat','Delhi',4.2,'Indian','2022-09-01'),(111,'Quick Eats','Pune',NULL,'Fast Food','2022-10-01'),(112,'Green Bowl','Jaipur',4.0,'Healthy',NULL),(113,'Desi Tadka','Ahmedabad',4.5,'Indian','2022-11-01'),(114,'Italiano','Surat',NULL,'Italian','2022-12-01'),(115,'Street Food','Mumbai',4.3,'Fast Food',NULL),(116,'King Meals','Delhi',4.1,'Multi','2023-01-01'),(117,'Food Plaza','Pune',NULL,'Multi','2023-02-01'),(118,'Rajasthani Taste','Jaipur',4.6,'Indian',NULL),(119,'Snack Hub','Ahmedabad',4.0,'Snacks','2023-03-01'),(120,'City Food','Surat',NULL,'Multi','2023-04-01');
/*!40000 ALTER TABLE `restaurants` ENABLE KEYS */;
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
