-- MySQL 8.0.16+. Run only on a new/empty schema.
CREATE DATABASE IF NOT EXISTS gymmanagementdb CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci;
USE gymmanagementdb;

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
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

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
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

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
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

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
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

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
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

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
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
