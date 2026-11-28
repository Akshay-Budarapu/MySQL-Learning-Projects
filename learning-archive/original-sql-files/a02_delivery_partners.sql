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
-- Table structure for table `delivery_partners`
--

DROP TABLE IF EXISTS `delivery_partners`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `delivery_partners` (
  `partner_id` int NOT NULL,
  `name` varchar(50) DEFAULT NULL,
  `city` varchar(50) DEFAULT NULL,
  `rating` decimal(2,1) DEFAULT NULL,
  `joining_date` date DEFAULT NULL,
  `vehicle_type` varchar(20) DEFAULT NULL,
  PRIMARY KEY (`partner_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `delivery_partners`
--

LOCK TABLES `delivery_partners` WRITE;
/*!40000 ALTER TABLE `delivery_partners` DISABLE KEYS */;
INSERT INTO `delivery_partners` VALUES (201,'Amit','Ahmedabad',4.8,'2022-01-01','Bike'),(202,'Ramesh','Mumbai',NULL,'2022-02-01','Scooter'),(203,'Suresh','Surat',4.2,NULL,'Bike'),(204,'Raj','Delhi',4.5,'2022-03-01','Bike'),(205,'Kiran','Pune',NULL,'2022-04-01','Scooter'),(206,'Manoj','Jaipur',4.1,NULL,'Bike'),(207,'Anil','Ahmedabad',4.3,'2022-05-01','Bike'),(208,'Deep','Surat',NULL,'2022-06-01','Scooter'),(209,'Vijay','Mumbai',4.6,NULL,'Bike'),(210,'Sunil','Delhi',4.0,'2022-07-01','Bike'),(211,'Ajay','Pune',NULL,'2022-08-01','Scooter'),(212,'Ravi','Jaipur',4.4,NULL,'Bike'),(213,'Kamal','Ahmedabad',4.2,'2022-09-01','Bike'),(214,'Nitin','Surat',NULL,'2022-10-01','Scooter'),(215,'Pankaj','Mumbai',4.5,NULL,'Bike'),(216,'Tarun','Delhi',4.1,'2022-11-01','Bike'),(217,'Varun','Pune',NULL,'2022-12-01','Scooter'),(218,'Gaurav','Jaipur',4.3,NULL,'Bike'),(219,'Mohit','Ahmedabad',4.0,'2023-01-01','Bike'),(220,'Rohit','Surat',NULL,'2023-02-01','Scooter');
/*!40000 ALTER TABLE `delivery_partners` ENABLE KEYS */;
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
