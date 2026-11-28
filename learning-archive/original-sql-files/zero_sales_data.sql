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
-- Table structure for table `sales_data`
--

DROP TABLE IF EXISTS `sales_data`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `sales_data` (
  `Sale_ID` int NOT NULL,
  `Sale_Date` date DEFAULT NULL,
  `Region` varchar(20) DEFAULT NULL,
  `Sales_Rep` varchar(30) DEFAULT NULL,
  `Product_Category` varchar(30) DEFAULT NULL,
  `Quantity_Sold` int DEFAULT NULL,
  `Unit_Price` decimal(10,2) DEFAULT NULL,
  `Unit_Cost` decimal(10,2) DEFAULT NULL,
  `Sales_Amount` decimal(10,2) DEFAULT NULL,
  `Discount` decimal(10,2) DEFAULT NULL,
  `Customer_Type` varchar(20) DEFAULT NULL,
  `Payment_Method` varchar(20) DEFAULT NULL,
  `Sales_Channel` varchar(20) DEFAULT NULL,
  PRIMARY KEY (`Sale_ID`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `sales_data`
--

LOCK TABLES `sales_data` WRITE;
/*!40000 ALTER TABLE `sales_data` DISABLE KEYS */;
INSERT INTO `sales_data` VALUES (1,'2024-01-05','North','Rahul','Electronics',5,20000.00,15000.00,100000.00,5000.00,'Retail','Card','Online'),(2,'2024-01-06','South','Anita','Furniture',2,30000.00,22000.00,60000.00,3000.00,'Corporate','UPI','Offline'),(3,'2024-01-07','East','Rahul','Electronics',3,18000.00,14000.00,54000.00,2000.00,'Retail','Cash','Online'),(4,'2024-01-08','West','Vikas','Clothing',10,2000.00,1200.00,20000.00,1000.00,'Retail','Card','Offline'),(5,'2024-01-08','North','Anita','Furniture',1,35000.00,25000.00,35000.00,2500.00,'Corporate','NetBanking','Online'),(6,'2024-01-09','South','Rahul','Clothing',8,2500.00,1500.00,20000.00,800.00,'Retail','UPI','Offline'),(7,'2024-01-09','East','Vikas','Electronics',4,22000.00,16000.00,88000.00,4000.00,'Corporate','Card','Online'),(8,'2024-01-10','West','Anita','Clothing',6,1800.00,1000.00,10800.00,600.00,'Retail','Cash','Offline');
/*!40000 ALTER TABLE `sales_data` ENABLE KEYS */;
UNLOCK TABLES;
/*!40103 SET TIME_ZONE=@OLD_TIME_ZONE */;

/*!40101 SET SQL_MODE=@OLD_SQL_MODE */;
/*!40014 SET FOREIGN_KEY_CHECKS=@OLD_FOREIGN_KEY_CHECKS */;
/*!40014 SET UNIQUE_CHECKS=@OLD_UNIQUE_CHECKS */;
/*!40101 SET CHARACTER_SET_CLIENT=@OLD_CHARACTER_SET_CLIENT */;
/*!40101 SET CHARACTER_SET_RESULTS=@OLD_CHARACTER_SET_RESULTS */;
/*!40101 SET COLLATION_CONNECTION=@OLD_COLLATION_CONNECTION */;
/*!40111 SET SQL_NOTES=@OLD_SQL_NOTES */;

-- Dump completed on 2026-08-02 17:13:29
