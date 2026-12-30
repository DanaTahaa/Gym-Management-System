CREATE DATABASE  IF NOT EXISTS `gymmanagementdb` /*!40100 DEFAULT CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci */ /*!80016 DEFAULT ENCRYPTION='N' */;
USE `gymmanagementdb`;
-- MySQL dump 10.13  Distrib 8.0.46, for Win64 (x86_64)
--
-- Host: localhost    Database: gymmanagementdb
-- ------------------------------------------------------
-- Server version	8.0.46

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
-- Table structure for table `classbookings`
--

DROP TABLE IF EXISTS `classbookings`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `classbookings` (
  `MemberID` int NOT NULL,
  `ClassID` int NOT NULL,
  `BookingDate` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `BookingStatus` varchar(20) NOT NULL DEFAULT 'Confirmed',
  PRIMARY KEY (`MemberID`,`ClassID`),
  KEY `FK_Booking_Class` (`ClassID`),
  CONSTRAINT `FK_Booking_Class` FOREIGN KEY (`ClassID`) REFERENCES `fitnessclasses` (`ClassID`) ON DELETE RESTRICT ON UPDATE RESTRICT,
  CONSTRAINT `FK_Booking_Member` FOREIGN KEY (`MemberID`) REFERENCES `members` (`MemberID`) ON DELETE RESTRICT ON UPDATE RESTRICT,
  CONSTRAINT `CHK_Booking_Status` CHECK ((`BookingStatus` in (_utf8mb4'Confirmed',_utf8mb4'Cancelled',_utf8mb4'Attended')))
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `classbookings`
--

LOCK TABLES `classbookings` WRITE;
/*!40000 ALTER TABLE `classbookings` DISABLE KEYS */;
INSERT INTO `classbookings` VALUES (1,1,'2026-12-28 09:00:00','Confirmed'),(1,3,'2026-12-28 11:00:00','Confirmed'),(1,15,'2026-12-19 09:00:00','Attended'),(2,1,'2026-12-28 09:10:00','Confirmed'),(2,3,'2026-12-28 11:10:00','Confirmed'),(2,16,'2026-12-21 10:00:00','Attended'),(3,1,'2026-12-28 09:20:00','Confirmed'),(3,4,'2026-12-28 12:00:00','Confirmed'),(3,15,'2026-12-19 09:10:00','Attended'),(4,1,'2026-12-28 09:30:00','Confirmed'),(4,5,'2026-12-29 09:00:00','Confirmed'),(4,17,'2026-12-23 11:00:00','Attended'),(5,2,'2026-12-28 10:00:00','Confirmed'),(5,6,'2026-12-29 10:00:00','Confirmed'),(5,18,'2026-12-27 12:00:00','Attended'),(6,2,'2026-12-28 10:10:00','Confirmed'),(6,7,'2026-12-29 11:00:00','Confirmed'),(7,2,'2026-12-28 10:20:00','Confirmed'),(7,8,'2026-12-29 11:10:00','Confirmed'),(8,2,'2026-12-28 10:30:00','Confirmed'),(8,9,'2026-12-29 12:00:00','Confirmed'),(9,2,'2026-12-28 10:40:00','Confirmed'),(9,10,'2026-12-29 12:10:00','Confirmed'),(10,3,'2026-12-28 11:20:00','Confirmed'),(10,11,'2026-12-29 13:00:00','Cancelled'),(11,4,'2026-12-28 12:10:00','Confirmed'),(11,12,'2026-12-29 13:10:00','Cancelled'),(12,5,'2026-12-29 09:10:00','Confirmed'),(12,13,'2026-12-29 13:20:00','Cancelled'),(13,6,'2026-12-29 10:10:00','Confirmed');
/*!40000 ALTER TABLE `classbookings` ENABLE KEYS */;
UNLOCK TABLES;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
/*!50003 CREATE*/ /*!50017 DEFINER=`root`@`localhost`*/ /*!50003 TRIGGER `trg_booking_before_insert` BEFORE INSERT ON `classbookings` FOR EACH ROW BEGIN

    IF NOT EXISTS (
        SELECT 1
        FROM FitnessClasses
        WHERE ClassID = NEW.ClassID
        AND NEW.BookingDate < StartDateTime
    ) THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Invalid class or booking date';
    END IF;

    IF NEW.BookingStatus IN ('Confirmed', 'Attended') THEN

        IF NOT EXISTS (
            SELECT 1
            FROM Members
            WHERE MemberID = NEW.MemberID
            AND IsActive = TRUE
        ) THEN
            SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Member is not active';
        END IF;

        IF NOT EXISTS (
            SELECT 1
            FROM Subscriptions s
            JOIN FitnessClasses f
                ON f.ClassID = NEW.ClassID
            WHERE s.MemberID = NEW.MemberID
            AND s.Status <> 'Cancelled'
            AND DATE(f.StartDateTime) >= s.StartDate
            AND DATE(f.StartDateTime) < s.EndDate
        ) THEN
            SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Valid subscription is required';
        END IF;

        IF (
            SELECT COUNT(*)
            FROM ClassBookings
            WHERE ClassID = NEW.ClassID
            AND BookingStatus IN ('Confirmed', 'Attended')
        ) >= (
            SELECT Capacity
            FROM FitnessClasses
            WHERE ClassID = NEW.ClassID
        ) THEN
            SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Fitness class is full';
        END IF;

    END IF;

END */;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
/*!50003 CREATE*/ /*!50017 DEFINER=`root`@`localhost`*/ /*!50003 TRIGGER `trg_booking_before_update` BEFORE UPDATE ON `classbookings` FOR EACH ROW BEGIN

    IF NEW.MemberID <> OLD.MemberID
       OR NEW.ClassID <> OLD.ClassID THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Booking identifiers cannot be changed';
    END IF;

    IF NEW.BookingStatus = 'Confirmed'
       AND OLD.BookingStatus <> 'Confirmed' THEN
        SET NEW.BookingDate = CURRENT_TIMESTAMP;
    END IF;

    IF NOT EXISTS (
        SELECT 1
        FROM FitnessClasses
        WHERE ClassID = NEW.ClassID
        AND NEW.BookingDate < StartDateTime
    ) THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Invalid booking date';
    END IF;

    IF NEW.BookingStatus = 'Confirmed' THEN

        IF NOT EXISTS (
            SELECT 1
            FROM Members
            WHERE MemberID = NEW.MemberID
            AND IsActive = TRUE
        ) THEN
            SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Member is not active';
        END IF;

        IF NOT EXISTS (
            SELECT 1
            FROM Subscriptions s
            JOIN FitnessClasses f
                ON f.ClassID = NEW.ClassID
            WHERE s.MemberID = NEW.MemberID
            AND s.Status <> 'Cancelled'
            AND DATE(f.StartDateTime) >= s.StartDate
            AND DATE(f.StartDateTime) < s.EndDate
        ) THEN
            SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Valid subscription is required';
        END IF;

    END IF;

    IF NEW.BookingStatus IN ('Confirmed', 'Attended') THEN

        IF (
            SELECT COUNT(*)
            FROM ClassBookings
            WHERE ClassID = NEW.ClassID
            AND MemberID <> OLD.MemberID
            AND BookingStatus IN ('Confirmed', 'Attended')
        ) >= (
            SELECT Capacity
            FROM FitnessClasses
            WHERE ClassID = NEW.ClassID
        ) THEN
            SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Fitness class is full';
        END IF;

    END IF;

END */;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;

--
-- Table structure for table `fitnessclasses`
--

DROP TABLE IF EXISTS `fitnessclasses`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `fitnessclasses` (
  `ClassID` int NOT NULL AUTO_INCREMENT,
  `TrainerID` int NOT NULL,
  `ClassName` varchar(100) NOT NULL,
  `StartDateTime` datetime NOT NULL,
  `EndDateTime` datetime NOT NULL,
  `Capacity` int NOT NULL,
  `Room` varchar(50) NOT NULL,
  PRIMARY KEY (`ClassID`),
  KEY `FK_Class_Trainer` (`TrainerID`),
  CONSTRAINT `FK_Class_Trainer` FOREIGN KEY (`TrainerID`) REFERENCES `trainers` (`TrainerID`) ON DELETE RESTRICT ON UPDATE RESTRICT,
  CONSTRAINT `CHK_Class_Capacity` CHECK ((`Capacity` > 0)),
  CONSTRAINT `CHK_Class_Dates` CHECK ((`EndDateTime` > `StartDateTime`))
) ENGINE=InnoDB AUTO_INCREMENT=19 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `fitnessclasses`
--

LOCK TABLES `fitnessclasses` WRITE;
/*!40000 ALTER TABLE `fitnessclasses` DISABLE KEYS */;
INSERT INTO `fitnessclasses` VALUES (1,1,'Strength Training','2027-01-02 09:00:00','2027-01-02 10:00:00',4,'Room A'),(2,2,'Morning Yoga','2027-01-02 09:00:00','2027-01-02 10:00:00',15,'Room B'),(3,3,'Boxing Basics','2027-01-03 10:00:00','2027-01-03 11:00:00',12,'Room A'),(4,4,'Pilates','2027-01-03 10:00:00','2027-01-03 11:00:00',15,'Room B'),(5,5,'CrossFit','2027-01-04 09:00:00','2027-01-04 10:00:00',10,'Room A'),(6,6,'Cardio Workout','2027-01-04 11:00:00','2027-01-04 12:00:00',20,'Room B'),(7,7,'Functional Training','2027-01-05 09:00:00','2027-01-05 10:00:00',12,'Room A'),(8,8,'Zumba Dance','2027-01-05 10:00:00','2027-01-05 11:00:00',20,'Room B'),(9,9,'Indoor Cycling','2027-01-06 09:00:00','2027-01-06 10:00:00',15,'Room C'),(10,10,'Full Body Stretching','2027-01-07 10:00:00','2027-01-07 11:00:00',15,'Room B'),(11,11,'HIIT Workout','2027-01-08 09:00:00','2027-01-08 10:00:00',12,'Room A'),(12,12,'Aerobics','2027-01-09 10:00:00','2027-01-09 11:00:00',20,'Room B'),(13,13,'Bodybuilding','2027-01-10 09:00:00','2027-01-10 10:00:00',10,'Room A'),(14,1,'Advanced Strength','2027-01-12 11:00:00','2027-01-12 12:00:00',10,'Room A'),(15,2,'Relaxation Yoga','2026-12-20 09:00:00','2026-12-20 10:00:00',15,'Room B'),(16,3,'Boxing Practice','2026-12-22 10:00:00','2026-12-22 11:00:00',12,'Room A'),(17,4,'Pilates Basics','2026-12-24 09:00:00','2026-12-24 10:00:00',15,'Room B'),(18,5,'CrossFit Session','2026-12-28 10:00:00','2026-12-28 11:00:00',10,'Room A');
/*!40000 ALTER TABLE `fitnessclasses` ENABLE KEYS */;
UNLOCK TABLES;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
/*!50003 CREATE*/ /*!50017 DEFINER=`root`@`localhost`*/ /*!50003 TRIGGER `trg_class_before_insert` BEFORE INSERT ON `fitnessclasses` FOR EACH ROW BEGIN

    IF NOT EXISTS (
        SELECT 1
        FROM Trainers
        WHERE TrainerID = NEW.TrainerID
        AND IsActive = TRUE
    ) THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Trainer is not active';
    END IF;

    IF EXISTS (
        SELECT 1
        FROM FitnessClasses
        WHERE TrainerID = NEW.TrainerID
        AND NEW.StartDateTime < EndDateTime
        AND NEW.EndDateTime > StartDateTime
    ) THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Trainer schedule conflict';
    END IF;

    IF EXISTS (
        SELECT 1
        FROM FitnessClasses
        WHERE Room = NEW.Room
        AND NEW.StartDateTime < EndDateTime
        AND NEW.EndDateTime > StartDateTime
    ) THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Room schedule conflict';
    END IF;

END */;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
/*!50003 CREATE*/ /*!50017 DEFINER=`root`@`localhost`*/ /*!50003 TRIGGER `trg_class_before_update` BEFORE UPDATE ON `fitnessclasses` FOR EACH ROW BEGIN

    IF NEW.TrainerID <> OLD.TrainerID THEN
        IF NOT EXISTS (
            SELECT 1
            FROM Trainers
            WHERE TrainerID = NEW.TrainerID
            AND IsActive = TRUE
        ) THEN
            SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Trainer is not active';
        END IF;
    END IF;

    IF EXISTS (
        SELECT 1
        FROM FitnessClasses
        WHERE TrainerID = NEW.TrainerID
        AND ClassID <> OLD.ClassID
        AND NEW.StartDateTime < EndDateTime
        AND NEW.EndDateTime > StartDateTime
    ) THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Trainer schedule conflict';
    END IF;

    IF EXISTS (
        SELECT 1
        FROM FitnessClasses
        WHERE Room = NEW.Room
        AND ClassID <> OLD.ClassID
        AND NEW.StartDateTime < EndDateTime
        AND NEW.EndDateTime > StartDateTime
    ) THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Room schedule conflict';
    END IF;

END */;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
/*!50003 CREATE*/ /*!50017 DEFINER=`root`@`localhost`*/ /*!50003 TRIGGER `trg_class_capacity_update` BEFORE UPDATE ON `fitnessclasses` FOR EACH ROW BEGIN

    IF NEW.Capacity < (
        SELECT COUNT(*)
        FROM ClassBookings
        WHERE ClassID = OLD.ClassID
        AND BookingStatus IN ('Confirmed', 'Attended')
    ) THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Capacity cannot be below current bookings';
    END IF;

    IF (
        NEW.StartDateTime <> OLD.StartDateTime
        OR NEW.EndDateTime <> OLD.EndDateTime
    ) AND EXISTS (
        SELECT 1
        FROM ClassBookings
        WHERE ClassID = OLD.ClassID
    ) THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Cannot reschedule a class with booking records';
    END IF;

END */;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;

--
-- Table structure for table `memberprofiles`
--

DROP TABLE IF EXISTS `memberprofiles`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `memberprofiles` (
  `MemberID` int NOT NULL,
  `HeightCM` decimal(5,2) DEFAULT NULL,
  `WeightKG` decimal(5,2) DEFAULT NULL,
  `FitnessGoal` varchar(150) NOT NULL,
  `FitnessLevel` varchar(20) NOT NULL,
  `UpdatedDate` date NOT NULL,
  PRIMARY KEY (`MemberID`),
  CONSTRAINT `FK_Profile_Member` FOREIGN KEY (`MemberID`) REFERENCES `members` (`MemberID`) ON DELETE CASCADE ON UPDATE RESTRICT,
  CONSTRAINT `CHK_Profile_Height` CHECK ((`HeightCM` > 0)),
  CONSTRAINT `CHK_Profile_Level` CHECK ((`FitnessLevel` in (_utf8mb4'Beginner',_utf8mb4'Intermediate',_utf8mb4'Advanced'))),
  CONSTRAINT `CHK_Profile_Weight` CHECK ((`WeightKG` > 0))
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `memberprofiles`
--

LOCK TABLES `memberprofiles` WRITE;
/*!40000 ALTER TABLE `memberprofiles` DISABLE KEYS */;
INSERT INTO `memberprofiles` VALUES (1,165.00,58.00,'Improve flexibility','Intermediate','2026-12-01'),(2,178.00,78.00,'Build muscle','Intermediate','2026-12-02'),(3,162.00,55.00,'Improve endurance','Beginner','2026-12-03'),(4,183.00,85.00,'Increase strength','Advanced','2026-12-04'),(5,168.00,62.00,'General fitness','Beginner','2026-12-05'),(6,175.00,74.00,'Improve endurance','Intermediate','2026-12-06'),(7,160.00,53.00,'Improve flexibility','Beginner','2026-12-07'),(8,185.00,88.00,'Build strength','Advanced','2026-12-08'),(9,167.00,60.00,'General fitness','Intermediate','2026-12-09'),(10,180.00,79.00,'Build muscle','Advanced','2026-12-10'),(11,164.00,57.00,'Improve mobility','Beginner','2026-12-11'),(12,177.00,76.00,'Improve endurance','Intermediate','2026-12-12'),(13,166.00,59.00,'Improve flexibility','Beginner','2026-12-13'),(14,181.00,83.00,'Increase strength','Advanced','2026-12-14'),(15,NULL,NULL,'General fitness','Beginner','2026-12-15');
/*!40000 ALTER TABLE `memberprofiles` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `members`
--

DROP TABLE IF EXISTS `members`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `members` (
  `MemberID` int NOT NULL AUTO_INCREMENT,
  `FirstName` varchar(50) NOT NULL,
  `LastName` varchar(50) NOT NULL,
  `Email` varchar(100) NOT NULL,
  `Phone` varchar(20) NOT NULL,
  `DateOfBirth` date NOT NULL,
  `JoinDate` date NOT NULL,
  `IsActive` tinyint(1) NOT NULL DEFAULT '1',
  PRIMARY KEY (`MemberID`),
  UNIQUE KEY `Email` (`Email`),
  CONSTRAINT `CHK_Member_IsActive` CHECK ((`IsActive` in (0,1)))
) ENGINE=InnoDB AUTO_INCREMENT=20 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `members`
--

LOCK TABLES `members` WRITE;
/*!40000 ALTER TABLE `members` DISABLE KEYS */;
INSERT INTO `members` VALUES (1,'Sara','Ahmad','sara@example.com','2025550101','2001-05-12','2026-09-01',1),(2,'Omar','Khalil','omar@example.com','2025550102','1998-03-21','2026-09-05',1),(3,'Lina','Hassan','lina@example.com','2025550103','2002-07-15','2026-09-10',1),(4,'Adam','Saleh','adam@example.com','2025550104','1997-11-08','2026-09-15',1),(5,'Maya','Nasser','maya@example.com','2025550105','2000-02-18','2026-09-20',1),(6,'Yousef','Ali','yousef@example.com','2025550106','1999-08-25','2026-10-01',1),(7,'Noor','Hamdan','noor@example.com','2025550107','2003-04-09','2026-10-03',1),(8,'Karim','Issa','karim@example.com','2025550108','1996-12-14','2026-10-07',1),(9,'Leen','Saeed','leen@example.com','2025550109','2001-06-30','2026-10-12',1),(10,'Amir','Mahmoud','amir@example.com','2025550110','1995-09-17','2026-10-15',1),(11,'Rana','Jaber','rana@example.com','2025550111','2000-01-25','2026-10-20',1),(12,'Zaid','Awad','zaid@example.com','2025550112','1998-10-11','2026-11-01',1),(13,'Hala','Qasem','hala@example.com','2025550113','2002-03-05','2026-11-05',1),(14,'Tamer','Odeh','tamer@example.com','2025550114','1994-07-23','2026-11-10',1),(15,'Jana','Sami','jana@example.com','2025550115','2004-02-16','2026-11-15',1),(16,'Rami','Yasin','rami@example.com','2025550116','1999-05-19','2026-12-01',1),(17,'Dima','Mansour','dima@example.com','2025550117','2001-08-12','2026-12-05',0),(18,'Nadine','Farah','nadine@example.com','2025550118','2003-06-07','2026-12-10',1);
/*!40000 ALTER TABLE `members` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `membershipplans`
--

DROP TABLE IF EXISTS `membershipplans`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `membershipplans` (
  `PlanID` int NOT NULL AUTO_INCREMENT,
  `PlanName` varchar(80) NOT NULL,
  `DurationDays` int NOT NULL,
  `Price` decimal(10,2) NOT NULL,
  `Description` varchar(255) DEFAULT NULL,
  `IsAvailable` tinyint(1) NOT NULL DEFAULT '1',
  PRIMARY KEY (`PlanID`),
  UNIQUE KEY `PlanName` (`PlanName`),
  CONSTRAINT `CHK_Plan_Availability` CHECK ((`IsAvailable` in (0,1))),
  CONSTRAINT `CHK_Plan_Duration` CHECK ((`DurationDays` > 0)),
  CONSTRAINT `CHK_Plan_Price` CHECK ((`Price` > 0))
) ENGINE=InnoDB AUTO_INCREMENT=16 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `membershipplans`
--

LOCK TABLES `membershipplans` WRITE;
/*!40000 ALTER TABLE `membershipplans` DISABLE KEYS */;
INSERT INTO `membershipplans` VALUES (1,'Basic Monthly',30,150.00,'Standard gym access',1),(2,'Premium Monthly',30,250.00,'Gym and fitness classes access',1),(3,'Student Monthly',30,120.00,'Discounted student membership',1),(4,'Basic Quarterly',90,400.00,'Three-month standard membership',1),(5,'Premium Quarterly',90,650.00,'Three-month premium membership',1),(6,'Basic Annual',365,1500.00,'Annual standard membership',1),(7,'Premium Annual',365,2200.00,'Annual premium membership',1),(8,'Weekly Pass',7,60.00,'Seven-day gym membership',1),(9,'Two Week Pass',14,95.00,'Fourteen-day gym membership',1),(10,'Student Quarterly',90,300.00,'Three-month student membership',1),(11,'Basic Semiannual',180,780.00,'Six-month standard membership',1),(12,'Premium Semiannual',180,1200.00,'Six-month premium membership',1),(13,'Weekend Monthly',30,90.00,'Weekend gym access',1),(14,'Summer Special',90,350.00,'Seasonal promotional membership',0),(15,'Winter Special',30,100.00,'Seasonal discounted membership',0);
/*!40000 ALTER TABLE `membershipplans` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `payments`
--

DROP TABLE IF EXISTS `payments`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `payments` (
  `PaymentID` int NOT NULL AUTO_INCREMENT,
  `SubscriptionID` int NOT NULL,
  `Amount` decimal(10,2) NOT NULL,
  `PaymentDate` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `PaymentMethod` varchar(20) NOT NULL,
  `TransactionRef` varchar(50) NOT NULL,
  PRIMARY KEY (`PaymentID`),
  UNIQUE KEY `TransactionRef` (`TransactionRef`),
  KEY `FK_Payment_Subscription` (`SubscriptionID`),
  CONSTRAINT `FK_Payment_Subscription` FOREIGN KEY (`SubscriptionID`) REFERENCES `subscriptions` (`SubscriptionID`) ON DELETE RESTRICT ON UPDATE RESTRICT,
  CONSTRAINT `CHK_Payment_Amount` CHECK ((`Amount` > 0)),
  CONSTRAINT `CHK_Payment_Method` CHECK ((`PaymentMethod` in (_utf8mb4'Cash',_utf8mb4'Card',_utf8mb4'Bank Transfer')))
) ENGINE=InnoDB AUTO_INCREMENT=23 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `payments`
--

LOCK TABLES `payments` WRITE;
/*!40000 ALTER TABLE `payments` DISABLE KEYS */;
INSERT INTO `payments` VALUES (1,1,250.00,'2026-12-15 09:00:00','Cash','TXN-001'),(2,2,300.00,'2026-12-15 10:00:00','Card','TXN-002'),(3,2,300.00,'2026-12-25 10:00:00','Card','TXN-003'),(4,3,120.00,'2026-12-15 11:00:00','Cash','TXN-004'),(5,4,1000.00,'2026-12-15 12:00:00','Bank Transfer','TXN-005'),(6,4,700.00,'2026-12-25 12:00:00','Bank Transfer','TXN-006'),(7,5,150.00,'2026-12-15 13:00:00','Cash','TXN-007'),(8,6,200.00,'2026-12-15 14:00:00','Card','TXN-008'),(9,6,200.00,'2026-12-26 14:00:00','Cash','TXN-009'),(10,7,300.00,'2026-12-15 15:00:00','Card','TXN-010'),(11,8,600.00,'2026-12-15 16:00:00','Bank Transfer','TXN-011'),(12,8,400.00,'2026-12-26 16:00:00','Bank Transfer','TXN-012'),(13,9,230.00,'2026-12-16 09:00:00','Cash','TXN-013'),(14,10,750.00,'2026-12-16 10:00:00','Bank Transfer','TXN-014'),(15,10,750.00,'2026-12-27 10:00:00','Bank Transfer','TXN-015'),(16,11,150.00,'2026-12-16 11:00:00','Cash','TXN-016'),(17,12,400.00,'2026-12-16 12:00:00','Card','TXN-017'),(18,12,380.00,'2026-12-27 12:00:00','Card','TXN-018'),(19,13,120.00,'2026-12-16 13:00:00','Cash','TXN-019'),(20,14,300.00,'2026-12-17 09:00:00','Card','TXN-020'),(21,16,60.00,'2026-11-01 10:00:00','Cash','TXN-021'),(22,17,95.00,'2026-11-10 11:00:00','Cash','TXN-022');
/*!40000 ALTER TABLE `payments` ENABLE KEYS */;
UNLOCK TABLES;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
/*!50003 CREATE*/ /*!50017 DEFINER=`root`@`localhost`*/ /*!50003 TRIGGER `trg_payment_before_insert` BEFORE INSERT ON `payments` FOR EACH ROW BEGIN

    DECLARE TotalPaid DECIMAL(12,2);
    DECLARE SubscriptionPrice DECIMAL(10,2);

    SELECT COALESCE(SUM(Amount), 0)
    INTO TotalPaid
    FROM Payments
    WHERE SubscriptionID = NEW.SubscriptionID;

    SELECT AgreedPrice
    INTO SubscriptionPrice
    FROM Subscriptions
    WHERE SubscriptionID = NEW.SubscriptionID;

    IF TotalPaid + NEW.Amount > SubscriptionPrice THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Payment exceeds subscription price';
    END IF;

END */;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
/*!50003 CREATE*/ /*!50017 DEFINER=`root`@`localhost`*/ /*!50003 TRIGGER `trg_payment_before_update` BEFORE UPDATE ON `payments` FOR EACH ROW BEGIN

    DECLARE TotalPaid DECIMAL(12,2);
    DECLARE SubscriptionPrice DECIMAL(10,2);

    SELECT COALESCE(SUM(Amount), 0)
    INTO TotalPaid
    FROM Payments
    WHERE SubscriptionID = NEW.SubscriptionID
    AND PaymentID <> OLD.PaymentID;

    SELECT AgreedPrice
    INTO SubscriptionPrice
    FROM Subscriptions
    WHERE SubscriptionID = NEW.SubscriptionID;

    IF TotalPaid + NEW.Amount > SubscriptionPrice THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Payment exceeds subscription price';
    END IF;

END */;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;

--
-- Table structure for table `subscriptions`
--

DROP TABLE IF EXISTS `subscriptions`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `subscriptions` (
  `SubscriptionID` int NOT NULL AUTO_INCREMENT,
  `MemberID` int NOT NULL,
  `PlanID` int NOT NULL,
  `StartDate` date NOT NULL,
  `EndDate` date NOT NULL,
  `AgreedPrice` decimal(10,2) NOT NULL,
  `Status` varchar(20) NOT NULL DEFAULT 'Active',
  PRIMARY KEY (`SubscriptionID`),
  KEY `FK_Subscription_Member` (`MemberID`),
  KEY `FK_Subscription_Plan` (`PlanID`),
  CONSTRAINT `FK_Subscription_Member` FOREIGN KEY (`MemberID`) REFERENCES `members` (`MemberID`) ON DELETE RESTRICT ON UPDATE RESTRICT,
  CONSTRAINT `FK_Subscription_Plan` FOREIGN KEY (`PlanID`) REFERENCES `membershipplans` (`PlanID`) ON DELETE RESTRICT ON UPDATE RESTRICT,
  CONSTRAINT `CHK_Subscription_Dates` CHECK ((`EndDate` > `StartDate`)),
  CONSTRAINT `CHK_Subscription_Price` CHECK ((`AgreedPrice` > 0)),
  CONSTRAINT `CHK_Subscription_Status` CHECK ((`Status` in (_utf8mb4'Active',_utf8mb4'Expired',_utf8mb4'Cancelled')))
) ENGINE=InnoDB AUTO_INCREMENT=19 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `subscriptions`
--

LOCK TABLES `subscriptions` WRITE;
/*!40000 ALTER TABLE `subscriptions` DISABLE KEYS */;
INSERT INTO `subscriptions` VALUES (1,1,2,'2026-12-15','2027-01-14',250.00,'Active'),(2,2,5,'2026-12-15','2027-03-15',650.00,'Active'),(3,3,3,'2026-12-15','2027-01-14',120.00,'Active'),(4,4,7,'2026-12-15','2027-12-15',2200.00,'Active'),(5,5,1,'2026-12-15','2027-01-14',150.00,'Active'),(6,6,4,'2026-12-15','2027-03-15',400.00,'Active'),(7,7,10,'2026-12-15','2027-03-15',300.00,'Active'),(8,8,12,'2026-12-15','2027-06-13',1200.00,'Active'),(9,9,2,'2026-12-15','2027-01-14',230.00,'Active'),(10,10,6,'2026-12-15','2027-12-15',1500.00,'Active'),(11,11,1,'2026-12-15','2027-01-14',150.00,'Active'),(12,12,11,'2026-12-15','2027-06-13',780.00,'Active'),(13,13,3,'2026-12-15','2027-01-14',120.00,'Active'),(14,14,5,'2026-12-15','2027-03-15',600.00,'Active'),(15,15,10,'2026-12-15','2027-03-15',300.00,'Active'),(16,1,8,'2026-11-01','2026-11-08',60.00,'Expired'),(17,2,9,'2026-11-10','2026-11-24',95.00,'Expired'),(18,16,13,'2026-12-01','2026-12-31',90.00,'Cancelled');
/*!40000 ALTER TABLE `subscriptions` ENABLE KEYS */;
UNLOCK TABLES;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
/*!50003 CREATE*/ /*!50017 DEFINER=`root`@`localhost`*/ /*!50003 TRIGGER `trg_subscription_before_insert` BEFORE INSERT ON `subscriptions` FOR EACH ROW BEGIN
    IF NOT EXISTS (
        SELECT 1
        FROM MembershipPlans
        WHERE PlanID = NEW.PlanID
        AND IsAvailable = TRUE
    ) THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Membership plan is not available';
    END IF;
END */;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
/*!50003 CREATE*/ /*!50017 DEFINER=`root`@`localhost`*/ /*!50003 TRIGGER `trg_subscription_before_update` BEFORE UPDATE ON `subscriptions` FOR EACH ROW BEGIN
    IF NEW.PlanID <> OLD.PlanID THEN
        IF NOT EXISTS (
            SELECT 1
            FROM MembershipPlans
            WHERE PlanID = NEW.PlanID
            AND IsAvailable = TRUE
        ) THEN
            SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Membership plan is not available';
        END IF;
    END IF;
END */;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
/*!50003 CREATE*/ /*!50017 DEFINER=`root`@`localhost`*/ /*!50003 TRIGGER `trg_subscription_integrity_update` BEFORE UPDATE ON `subscriptions` FOR EACH ROW BEGIN

    IF NEW.AgreedPrice < (
        SELECT COALESCE(SUM(Amount), 0)
        FROM Payments
        WHERE SubscriptionID = OLD.SubscriptionID
    ) THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Price cannot be below total payments';
    END IF;

    IF EXISTS (
        SELECT 1
        FROM ClassBookings b
        JOIN FitnessClasses f
            ON b.ClassID = f.ClassID
        WHERE b.MemberID = OLD.MemberID
        AND b.BookingStatus = 'Confirmed'
        AND f.StartDateTime > CURRENT_TIMESTAMP
        AND OLD.Status <> 'Cancelled'
        AND DATE(f.StartDateTime) >= OLD.StartDate
        AND DATE(f.StartDateTime) < OLD.EndDate
        AND NOT (
            NEW.MemberID = OLD.MemberID
            AND NEW.Status <> 'Cancelled'
            AND DATE(f.StartDateTime) >= NEW.StartDate
            AND DATE(f.StartDateTime) < NEW.EndDate
        )
        AND NOT EXISTS (
            SELECT 1
            FROM Subscriptions s
            WHERE s.MemberID = OLD.MemberID
            AND s.SubscriptionID <> OLD.SubscriptionID
            AND s.Status <> 'Cancelled'
            AND DATE(f.StartDateTime) >= s.StartDate
            AND DATE(f.StartDateTime) < s.EndDate
        )
    ) THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Update would invalidate a confirmed booking';
    END IF;

END */;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
/*!50003 CREATE*/ /*!50017 DEFINER=`root`@`localhost`*/ /*!50003 TRIGGER `trg_subscription_before_delete` BEFORE DELETE ON `subscriptions` FOR EACH ROW BEGIN

    IF EXISTS (
        SELECT 1
        FROM ClassBookings b
        JOIN FitnessClasses f
            ON b.ClassID = f.ClassID
        WHERE b.MemberID = OLD.MemberID
        AND b.BookingStatus = 'Confirmed'
        AND f.StartDateTime > CURRENT_TIMESTAMP
        AND OLD.Status <> 'Cancelled'
        AND DATE(f.StartDateTime) >= OLD.StartDate
        AND DATE(f.StartDateTime) < OLD.EndDate
        AND NOT EXISTS (
            SELECT 1
            FROM Subscriptions s
            WHERE s.MemberID = OLD.MemberID
            AND s.SubscriptionID <> OLD.SubscriptionID
            AND s.Status <> 'Cancelled'
            AND DATE(f.StartDateTime) >= s.StartDate
            AND DATE(f.StartDateTime) < s.EndDate
        )
    ) THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Subscription is required for a confirmed booking';
    END IF;

END */;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;

--
-- Table structure for table `trainers`
--

DROP TABLE IF EXISTS `trainers`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `trainers` (
  `TrainerID` int NOT NULL AUTO_INCREMENT,
  `FirstName` varchar(50) NOT NULL,
  `LastName` varchar(50) NOT NULL,
  `Email` varchar(100) NOT NULL,
  `Phone` varchar(20) NOT NULL,
  `Specialization` varchar(100) NOT NULL,
  `HireDate` date NOT NULL,
  `IsActive` tinyint(1) NOT NULL DEFAULT '1',
  PRIMARY KEY (`TrainerID`),
  UNIQUE KEY `Email` (`Email`),
  CONSTRAINT `CHK_Trainer_IsActive` CHECK ((`IsActive` in (0,1)))
) ENGINE=InnoDB AUTO_INCREMENT=16 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `trainers`
--

LOCK TABLES `trainers` WRITE;
/*!40000 ALTER TABLE `trainers` DISABLE KEYS */;
INSERT INTO `trainers` VALUES (1,'Ahmad','Hassan','ahmad.trainer@example.com','2025550121','Strength Training','2023-01-15',1),(2,'Layla','Omar','layla.trainer@example.com','2025550122','Yoga','2023-03-10',1),(3,'Mohammad','Saleh','mohammad.trainer@example.com','2025550123','Boxing','2023-05-20',1),(4,'Samar','Khalil','samar.trainer@example.com','2025550124','Pilates','2023-06-12',1),(5,'Khaled','Nasser','khaled.trainer@example.com','2025550125','CrossFit','2023-08-05',1),(6,'Mariam','Ali','mariam.trainer@example.com','2025550126','Cardio','2024-01-18',1),(7,'Fadi','Hamdan','fadi.trainer@example.com','2025550127','Functional Training','2024-02-10',1),(8,'Dalia','Issa','dalia.trainer@example.com','2025550128','Zumba','2024-04-15',1),(9,'Sami','Saeed','sami.trainer@example.com','2025550129','Indoor Cycling','2024-06-20',1),(10,'Hind','Mahmoud','hind.trainer@example.com','2025550130','Stretching','2024-08-12',1),(11,'Tariq','Jaber','tariq.trainer@example.com','2025550131','HIIT','2025-01-05',1),(12,'Reem','Awad','reem.trainer@example.com','2025550132','Aerobics','2025-03-15',1),(13,'Nabil','Qasem','nabil.trainer@example.com','2025550133','Bodybuilding','2025-06-10',1),(14,'Salma','Odeh','salma.trainer@example.com','2025550134','Mobility Training','2025-09-01',1),(15,'Hani','Mansour','hani.trainer@example.com','2025550135','Personal Training','2026-01-10',0);
/*!40000 ALTER TABLE `trainers` ENABLE KEYS */;
UNLOCK TABLES;
/*!40103 SET TIME_ZONE=@OLD_TIME_ZONE */;

/*!40101 SET SQL_MODE=@OLD_SQL_MODE */;
/*!40014 SET FOREIGN_KEY_CHECKS=@OLD_FOREIGN_KEY_CHECKS */;
/*!40014 SET UNIQUE_CHECKS=@OLD_UNIQUE_CHECKS */;
/*!40101 SET CHARACTER_SET_CLIENT=@OLD_CHARACTER_SET_CLIENT */;
/*!40101 SET CHARACTER_SET_RESULTS=@OLD_CHARACTER_SET_RESULTS */;
/*!40101 SET COLLATION_CONNECTION=@OLD_COLLATION_CONNECTION */;
/*!40111 SET SQL_NOTES=@OLD_SQL_NOTES */;

-- Dump completed on 2026-12-30 16:12:27
