-- MySQL dump 10.13  Distrib 8.0.44, for Win64 (x86_64)
--
-- Host: localhost    Database: zero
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
-- Table structure for table `employee_records`
--

DROP TABLE IF EXISTS `employee_records`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `employee_records` (
  `emp_id` int DEFAULT NULL,
  `emp_name` varchar(50) DEFAULT NULL,
  `department` varchar(30) DEFAULT NULL,
  `city` varchar(30) DEFAULT NULL,
  `salary` int DEFAULT NULL,
  `joining_date` date DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `employee_records`
--

LOCK TABLES `employee_records` WRITE;
/*!40000 ALTER TABLE `employee_records` DISABLE KEYS */;
INSERT INTO `employee_records` VALUES (101,'Rahul','IT','Delhi',60000,'2022-03-15'),(102,'Neha','HR','Mumbai',50000,'2021-06-10'),(103,'Amit','IT','Delhi',60000,'2022-03-15'),(104,'Pooja','Finance','Pune',70000,'2020-01-20'),(105,'Rahul','IT','Delhi',60000,'2022-03-15'),(106,'Karan','HR','Mumbai',52000,'2023-02-11'),(107,'Neha','HR','Mumbai',50000,'2021-06-10'),(108,'Amit','Finance','Delhi',75000,'2019-11-01'),(109,'Sneha','IT','Bangalore',65000,'2022-08-19'),(110,'Karan','HR','Mumbai',52000,'2023-02-11'),(101,'Rahul','IT','Delhi',60000,'2022-03-15'),(102,'Neha','HR','Mumbai',50000,'2021-06-10'),(103,'Amit','IT','Delhi',60000,'2022-03-15'),(104,'Pooja','Finance','Pune',70000,'2020-01-20'),(105,'Rahul','IT','Delhi',60000,'2022-03-15'),(106,'Karan','HR','Mumbai',52000,'2023-02-11'),(107,'Neha','HR','Mumbai',50000,'2021-06-10'),(108,'Amit','Finance','Delhi',75000,'2019-11-01'),(109,'Sneha','IT','Bangalore',65000,'2022-08-19'),(110,'Karan','HR','Mumbai',52000,'2023-02-11');
/*!40000 ALTER TABLE `employee_records` ENABLE KEYS */;
UNLOCK TABLES;
/*!40103 SET TIME_ZONE=@OLD_TIME_ZONE */;

/*!40101 SET SQL_MODE=@OLD_SQL_MODE */;
/*!40014 SET FOREIGN_KEY_CHECKS=@OLD_FOREIGN_KEY_CHECKS */;
/*!40014 SET UNIQUE_CHECKS=@OLD_UNIQUE_CHECKS */;
/*!40101 SET CHARACTER_SET_CLIENT=@OLD_CHARACTER_SET_CLIENT */;
/*!40101 SET CHARACTER_SET_RESULTS=@OLD_CHARACTER_SET_RESULTS */;
/*!40101 SET COLLATION_CONNECTION=@OLD_COLLATION_CONNECTION */;
/*!40111 SET SQL_NOTES=@OLD_SQL_NOTES */;

-- Dump completed on 2026-08-02 17:13:30
