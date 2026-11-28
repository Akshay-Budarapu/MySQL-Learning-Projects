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
-- Table structure for table `employee_sales`
--

DROP TABLE IF EXISTS `employee_sales`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `employee_sales` (
  `emp_id` int NOT NULL,
  `emp_name` varchar(50) DEFAULT NULL,
  `department` varchar(30) DEFAULT NULL,
  `sales_amount` int DEFAULT NULL,
  `quantity_sold` int DEFAULT NULL,
  `joining_year` int DEFAULT NULL,
  `region` varchar(20) DEFAULT NULL,
  `incentive` int DEFAULT NULL,
  `performance_status` varchar(20) DEFAULT NULL,
  PRIMARY KEY (`emp_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `employee_sales`
--

LOCK TABLES `employee_sales` WRITE;
/*!40000 ALTER TABLE `employee_sales` DISABLE KEYS */;
INSERT INTO `employee_sales` VALUES (1,'Amit','Electronics',12000,8,2019,'North',500,NULL),(2,'Neha','Clothing',8000,5,2021,'South',1000,NULL),(3,'Rahul','Electronics',45000,20,2018,'East',1000,'Promotion Eligible'),(4,'Priya','Furniture',30000,12,2020,'West',2500,NULL),(5,'Karan','Clothing',6000,4,2022,'North',500,NULL),(6,'Sneha','Furniture',70000,30,2017,'South',5000,'Promotion Eligible'),(7,'Vikas','Electronics',15000,9,2019,'West',500,NULL),(8,'Anjali','Clothing',25000,15,2018,'East',2000,NULL);
/*!40000 ALTER TABLE `employee_sales` ENABLE KEYS */;
UNLOCK TABLES;
/*!40103 SET TIME_ZONE=@OLD_TIME_ZONE */;

/*!40101 SET SQL_MODE=@OLD_SQL_MODE */;
/*!40014 SET FOREIGN_KEY_CHECKS=@OLD_FOREIGN_KEY_CHECKS */;
/*!40014 SET UNIQUE_CHECKS=@OLD_UNIQUE_CHECKS */;
/*!40101 SET CHARACTER_SET_CLIENT=@OLD_CHARACTER_SET_CLIENT */;
/*!40101 SET CHARACTER_SET_RESULTS=@OLD_CHARACTER_SET_RESULTS */;
/*!40101 SET COLLATION_CONNECTION=@OLD_COLLATION_CONNECTION */;
/*!40111 SET SQL_NOTES=@OLD_SQL_NOTES */;

-- Dump completed on 2026-08-02 17:13:51
