-- MySQL dump 10.13  Distrib 8.0.44, for Win64 (x86_64)
--
-- Host: localhost    Database: hospital_management
-- ------------------------------------------------------
-- Server version	8.0.44

/*!40101 SET @OLD_CHARACTER_SET_CLIENT=@@CHARACTER_SET_CLIENT */;
/*!40101 SET @OLD_CHARACTER_SET_RESULTS=@@CHARACTER_SET_RESULTS */;
/*!40101 SET @OLD_COLLATION_CONNECTION=@@COLLATION_CONNECTION */;
/*!50503 SET NAMES utf8mb4 */;
/*!40103 SET @OLD_TIME_ZONE=@@TIME_ZONE */;
/*!40103 SET TIME_ZONE='+00:00' */;
/*!40014 SET @OLD_UNIQUE_CHECKS=@@UNIQUE_CHECKS, UNIQUE_CHECKS=0 */;
/*!40014 SET @OLD_FOREIGN_KEY_CHECKS=@@FOREIGN_KEY_CHECKS, FOREIGN_KEY_CHECKS=0 */;
/*!40101 SET @OLD_SQL_MODE=@@SQL_MODE, SQL_MODE='NO_AUTO_VALUE_ON_ZERO' */;
/*!40111 SET @OLD_SQL_NOTES=@@SQL_NOTES, SQL_NOTES=0 */;

--
-- Table structure for table `admins`
--

DROP TABLE IF EXISTS `admins`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `admins` (
  `admin_id` varchar(10) NOT NULL,
  `name` varchar(100) DEFAULT NULL,
  `phone` varchar(15) DEFAULT NULL,
  `email` varchar(100) DEFAULT NULL,
  PRIMARY KEY (`admin_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `admins`
--

LOCK TABLES `admins` WRITE;
/*!40000 ALTER TABLE `admins` DISABLE KEYS */;
INSERT INTO `admins` VALUES ('A001','Prachurjya','1234567890','ppk@gmail.com'),('A002','Siddharth','0987654321','sid@gmail.com');
/*!40000 ALTER TABLE `admins` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `appointments`
--

DROP TABLE IF EXISTS `appointments`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `appointments` (
  `appointment_id` int NOT NULL AUTO_INCREMENT,
  `patient_id` varchar(10) DEFAULT NULL,
  `doctor_id` varchar(10) DEFAULT NULL,
  `appointment_date` date DEFAULT NULL,
  `appointment_time` varchar(10) DEFAULT NULL,
  `reason` text,
  `created_by` varchar(10) DEFAULT NULL,
  PRIMARY KEY (`appointment_id`),
  KEY `patient_id` (`patient_id`),
  KEY `doctor_id` (`doctor_id`),
  KEY `created_by` (`created_by`),
  CONSTRAINT `appointments_ibfk_1` FOREIGN KEY (`patient_id`) REFERENCES `patients` (`patient_id`),
  CONSTRAINT `appointments_ibfk_2` FOREIGN KEY (`doctor_id`) REFERENCES `doctors` (`doctor_id`),
  CONSTRAINT `appointments_ibfk_3` FOREIGN KEY (`created_by`) REFERENCES `receptionists` (`receptionist_id`)
) ENGINE=InnoDB AUTO_INCREMENT=11 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `appointments`
--

LOCK TABLES `appointments` WRITE;
/*!40000 ALTER TABLE `appointments` DISABLE KEYS */;
INSERT INTO `appointments` VALUES (1,'P001','D001','2025-11-07','10:30','Routine Check-up','R001'),(2,'P002','D002','2025-11-07','11:00','Skin Rash','R001'),(3,'P003','D003','2025-11-08','12:00','Headache','R002'),(4,'P004','D004','2025-11-09','09:30','Child vaccination','R001'),(5,'P005','D005','2025-11-09','10:00','Back pain consultation','R002'),(6,'P006','D006','2025-11-10','11:15','Thyroid checkup','R001'),(7,'P007','D007','2025-11-10','14:00','Fever and fatigue','R001'),(8,'P008','D008','2025-11-11','12:45','Ear infection follow-up','R002'),(9,'P009','D009','2025-11-11','15:30','Vision blurriness','R002'),(10,'P010','D010','2025-11-12','09:15','Prenatal consultation','R001');
/*!40000 ALTER TABLE `appointments` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `doctors`
--

DROP TABLE IF EXISTS `doctors`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `doctors` (
  `doctor_id` varchar(10) NOT NULL,
  `name` varchar(100) DEFAULT NULL,
  `specialization` varchar(100) DEFAULT NULL,
  `phone` varchar(15) DEFAULT NULL,
  `email` varchar(100) DEFAULT NULL,
  `experience` int DEFAULT NULL,
  `fees` decimal(10,2) DEFAULT NULL,
  `availability` varchar(100) DEFAULT NULL,
  PRIMARY KEY (`doctor_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `doctors`
--

LOCK TABLES `doctors` WRITE;
/*!40000 ALTER TABLE `doctors` DISABLE KEYS */;
INSERT INTO `doctors` VALUES ('D001','Dr. Arjun Mehta','Cardiologist','9876001111','arjun.cardio@hms.com',10,600.00,'Mon-Fri 10AM-4PM'),('D002','Dr. Kavita Sharma','Dermatologist','9876002222','kavita.derma@hms.com',8,500.00,'Tue-Sat 11AM-6PM'),('D003','Dr. Rohan Gupta','Neurologist','9876003333','rohan.neuro@hms.com',12,700.00,'Mon-Fri 9AM-3PM'),('D004','Dr. Meera Singh','Pediatrician','9876500004','meera.singh@hms.com',9,550.00,'Mon-Wed 10AM-2PM'),('D005','Dr. Vikram Patel','Orthopedic','9876500005','vikram.patel@hms.com',14,650.00,'Tue-Fri 1PM-5PM'),('D006','Dr. Anjali Rao','Endocrinologist','9876500006','anjali.rao@hms.com',8,500.00,'Wed-Sat 9AM-1PM'),('D007','Dr. Sanjay Kumar','General Physician','9876500007','sanjay.kumar@hms.com',12,600.00,'Mon-Fri 11AM-4PM'),('D008','Dr. Nidhi Verma','ENT Specialist','9876500008','nidhi.verma@hms.com',7,450.00,'Tue-Sun 10AM-3PM'),('D009','Dr. Rajesh Mehra','Ophthalmologist','9876500009','rajesh.mehra@hms.com',15,700.00,'Mon-Fri 2PM-6PM'),('D010','Dr. Sneha Jain','Gynecologist','9876500010','sneha.jain@hms.com',10,500.00,'Sat-Sun 9AM-1PM');
/*!40000 ALTER TABLE `doctors` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `patients`
--

DROP TABLE IF EXISTS `patients`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `patients` (
  `patient_id` varchar(10) NOT NULL,
  `name` varchar(100) DEFAULT NULL,
  `age` int DEFAULT NULL,
  `gender` varchar(10) DEFAULT NULL,
  `phone` varchar(15) DEFAULT NULL,
  `email` varchar(100) DEFAULT NULL,
  `blood_group` varchar(10) DEFAULT NULL,
  `medical_history` text,
  PRIMARY KEY (`patient_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `patients`
--

LOCK TABLES `patients` WRITE;
/*!40000 ALTER TABLE `patients` DISABLE KEYS */;
INSERT INTO `patients` VALUES ('P001','Neha Agarwal',28,'Female','7896543210','neha.pat@hms.com','O+','Asthma'),('P002','Rahul Verma',35,'Male','7896543222','rahul.pat@hms.com','A+','High BP'),('P003','Sanya Roy',40,'Female','7896543333','sanya.pat@hms.com','B+','None'),('P004','Aarav Singh',30,'Male','7896543411','aarav.singh@hms.com','A+','None'),('P005','Riya Kulkarni',27,'Female','7896543412','riya.kul@hms.com','O-','Allergy'),('P006','Sahil Mehta',38,'Male','7896543413','sahil.mehta@hms.com','B+','Diabetes'),('P007','Divya Sharma',33,'Female','7896543414','divya.sharma@hms.com','AB+','Thyroid'),('P008','Mohit Kumar',45,'Male','7896543415','mohit.kumar@hms.com','O+','High BP'),('P009','Sneha Kapoor',29,'Female','7896543416','sneha.kapoor@hms.com','A-','Asthma'),('P010','Ankit Jain',35,'Male','7896543417','ankit.jain@hms.com','B-','None'),('P011','Pooja Nair',31,'Female','7896543418','pooja.nair@hms.com','O+','Migraine'),('P012','Tarun Bose',40,'Male','7896543419','tarun.bose@hms.com','AB-','Arthritis'),('P013','Megha Reddy',28,'Female','7896543420','megha.reddy@hms.com','A+','None'),('P014','Vikram Singh',36,'Male','7896543421','vikram.singh@hms.com','B+','None'),('P015','Nisha Patel',34,'Female','7896543422','nisha.patel@hms.com','O-','Thyroid'),('P016','Karan Arora',26,'Male','7896543423','karan.arora@hms.com','A-','Asthma'),('P017','Shruti Gupta',32,'Female','7896543424','shruti.gupta@hms.com','AB+','None'),('P018','Rohit Bansal',37,'Male','7896543425','rohit.bansal@hms.com','B-','None'),('P019','Ananya Iyer',29,'Female','7896543426','ananya.iyer@hms.com','O+','Diabetes'),('P020','Saurabh Singh',39,'Male','7896543427','saurabh.singh@hms.com','A+','None'),('P021','Tina Verma',30,'Female','7896543428','tina.verma@hms.com','B+','Migraine'),('P022','Deepak Joshi',43,'Male','7896543429','deepak.joshi@hms.com','O-','Arthritis'),('P023','Sakshi Gupta',33,'Female','7896543430','sakshi.gupta@hms.com','AB-','Thyroid'),('P024','Vikas Jain',36,'Male','7896543431','vikas.jain@hms.com','B-','None'),('P025','Meera Desai',24,'Female','7896543432','meera.desai@hms.com','O+','None'),('P026','Aditya Rao',40,'Male','7896543433','aditya.rao@hms.com','A-','High BP'),('P027','Saurabh Patel',35,'Male','7896543434','saurabh.patel@hms.com','O-','None'),('P028','Pooja Sharma',29,'Female','7896543435','pooja.sharma@hms.com','A+','Migraine'),('P029','Arjun Malhotra',32,'Male','7896543436','arjun.malhotra@hms.com','B+','Allergies'),('P030','Nisha Reddy',37,'Female','7896543437','nisha.reddy@hms.com','O+','None');
/*!40000 ALTER TABLE `patients` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `receptionists`
--

DROP TABLE IF EXISTS `receptionists`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `receptionists` (
  `receptionist_id` varchar(10) NOT NULL,
  `name` varchar(100) DEFAULT NULL,
  `phone` varchar(15) DEFAULT NULL,
  `email` varchar(100) DEFAULT NULL,
  `shift_time` varchar(50) DEFAULT NULL,
  PRIMARY KEY (`receptionist_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `receptionists`
--

LOCK TABLES `receptionists` WRITE;
/*!40000 ALTER TABLE `receptionists` DISABLE KEYS */;
INSERT INTO `receptionists` VALUES ('R001','Priya Das','9998887777','priya.recp@hms.com','9AM-5PM'),('R002','Rohit Singh','8887776666','rohit.recp@hms.com','2PM-10PM');
/*!40000 ALTER TABLE `receptionists` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `reports`
--

DROP TABLE IF EXISTS `reports`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `reports` (
  `report_id` int NOT NULL AUTO_INCREMENT,
  `patient_id` varchar(10) DEFAULT NULL,
  `doctor_id` varchar(10) DEFAULT NULL,
  `diagnosis` text,
  `prescribed_tests` text,
  `recommendations` text,
  `report_date` timestamp NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`report_id`),
  KEY `patient_id` (`patient_id`),
  KEY `doctor_id` (`doctor_id`),
  CONSTRAINT `reports_ibfk_1` FOREIGN KEY (`patient_id`) REFERENCES `patients` (`patient_id`),
  CONSTRAINT `reports_ibfk_2` FOREIGN KEY (`doctor_id`) REFERENCES `doctors` (`doctor_id`)
) ENGINE=InnoDB AUTO_INCREMENT=11 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `reports`
--

LOCK TABLES `reports` WRITE;
/*!40000 ALTER TABLE `reports` DISABLE KEYS */;
INSERT INTO `reports` VALUES (1,'P001','D001','Minor cholesterol elevation','Blood Test','Reduce oily foods, 30 mins walk daily','2025-11-06 17:15:23'),(2,'P002','D002','Mild Skin Allergy','None','Apply medicated cream, avoid dust','2025-11-06 17:15:23'),(3,'P003','D003','Stress-induced headache','MRI','Relaxation therapy, follow-up in 2 weeks','2025-11-06 17:15:23'),(4,'P004','D004','Routine child check-up and vaccination due','Blood Test','Complete vaccination schedule; next visit after 3 months','2025-11-06 17:15:23'),(5,'P005','D005','Lumbar muscle strain','X-Ray','Apply heat therapy; avoid heavy lifting for 2 weeks','2025-11-06 17:15:23'),(6,'P006','D006','Elevated TSH levels (Thyroid issue)','Thyroid Profile','Start medication as prescribed; repeat test after 6 weeks','2025-11-06 17:15:23'),(7,'P007','D007','Viral fever with mild dehydration','CBC Test','Hydration, paracetamol, and rest for 5 days','2025-11-06 17:15:23'),(8,'P008','D008','Mild ear infection (Otitis Media)','None','Continue antibiotics for 5 days; avoid water contact in ears','2025-11-06 17:15:23'),(9,'P009','D009','Refractive error detected','Vision Test','Use prescribed lenses; schedule follow-up in 1 month','2025-11-06 17:15:23'),(10,'P010','D010','Normal prenatal scan results','Ultrasound','Maintain balanced diet and rest; follow-up every 4 weeks','2025-11-06 17:15:23');
/*!40000 ALTER TABLE `reports` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `tests`
--

DROP TABLE IF EXISTS `tests`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `tests` (
  `test_id` int NOT NULL AUTO_INCREMENT,
  `test_name` varchar(100) DEFAULT NULL,
  `price` decimal(10,2) DEFAULT NULL,
  `description` text,
  `last_updated_by` varchar(10) DEFAULT NULL,
  PRIMARY KEY (`test_id`),
  KEY `last_updated_by` (`last_updated_by`),
  CONSTRAINT `tests_ibfk_1` FOREIGN KEY (`last_updated_by`) REFERENCES `receptionists` (`receptionist_id`)
) ENGINE=InnoDB AUTO_INCREMENT=11 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `tests`
--

LOCK TABLES `tests` WRITE;
/*!40000 ALTER TABLE `tests` DISABLE KEYS */;
INSERT INTO `tests` VALUES (1,'Blood Test',400.00,'Complete Blood Count and Glucose Level','R001'),(2,'ECG',700.00,'Heart Rhythm and Electrical Activity','R001'),(3,'X-Ray',600.00,'Chest and Bone Imaging','R002'),(4,'MRI',1500.00,'Brain and Spine Scans','R002'),(5,'Liver Function Test (LFT)',800.00,'Evaluates liver enzyme and bilirubin levels','R001'),(6,'Kidney Function Test (KFT)',850.00,'Checks creatinine, urea, and electrolyte balance','R002'),(7,'Thyroid Profile',700.00,'Measures T3, T4, and TSH hormone levels','R001'),(8,'Ultrasound',1200.00,'Used for imaging internal organs and pregnancy scans','R002'),(9,'Urine Test',300.00,'Analyzes urine for infections and metabolic disorders','R001'),(10,'Cholesterol Test',400.00,'Measures HDL, LDL, and triglyceride levels','R002');
/*!40000 ALTER TABLE `tests` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `users`
--

DROP TABLE IF EXISTS `users`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `users` (
  `userID` varchar(10) NOT NULL,
  `username` varchar(50) NOT NULL,
  `password` varchar(50) NOT NULL,
  `role` enum('admin','receptionist','doctor','patient') NOT NULL,
  PRIMARY KEY (`userID`),
  UNIQUE KEY `username` (`username`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `users`
--

LOCK TABLES `users` WRITE;
/*!40000 ALTER TABLE `users` DISABLE KEYS */;
INSERT INTO `users` VALUES ('A001','admin1','admin123','admin'),('A002','admin2','admin123','admin'),('D001','doc1','doc123','doctor'),('D002','doc2','doc234','doctor'),('D003','doc3','doc345','doctor'),('D004','doc4','doc456','doctor'),('D005','doc5','doc567','doctor'),('D006','doc6','doc678','doctor'),('D007','doc7','doc789','doctor'),('D008','doc8','doc890','doctor'),('D009','doc9','doc901','doctor'),('D010','doc10','doc012','doctor'),('P001','patient1','pat123','patient'),('P002','patient2','pat234','patient'),('P003','patient3','pat345','patient'),('P004','patient4','pat456','patient'),('P005','patient5','pat567','patient'),('P006','patient6','pat678','patient'),('P007','patient7','pat789','patient'),('P008','patient8','pat890','patient'),('P009','patient9','pat901','patient'),('P010','patient10','pat012','patient'),('P011','patient11','pat111','patient'),('P012','patient12','pat222','patient'),('P013','patient13','pat333','patient'),('P014','patient14','pat444','patient'),('P015','patient15','pat555','patient'),('P016','patient16','pat666','patient'),('P017','patient17','pat777','patient'),('P018','patient18','pat888','patient'),('P019','patient19','pat999','patient'),('P020','patient20','pat000','patient'),('P021','patient21','pat1111','patient'),('P022','patient22','pat2222','patient'),('P023','patient23','pat3333','patient'),('P024','patient24','pat4444','patient'),('P025','patient25','pat5555','patient'),('P026','patient26','pat6666','patient'),('P027','patient27','pat7777','patient'),('P028','patient28','pat8888','patient'),('P029','patient29','pat9999','patient'),('P030','patient30','pat0000','patient'),('R001','reception1','rec123','receptionist'),('R002','reception2','rec234','receptionist');
/*!40000 ALTER TABLE `users` ENABLE KEYS */;
UNLOCK TABLES;
/*!40103 SET TIME_ZONE=@OLD_TIME_ZONE */;

/*!40101 SET SQL_MODE=@OLD_SQL_MODE */;
/*!40014 SET FOREIGN_KEY_CHECKS=@OLD_FOREIGN_KEY_CHECKS */;
/*!40014 SET UNIQUE_CHECKS=@OLD_UNIQUE_CHECKS */;
/*!40101 SET CHARACTER_SET_CLIENT=@OLD_CHARACTER_SET_CLIENT */;
/*!40101 SET CHARACTER_SET_RESULTS=@OLD_CHARACTER_SET_RESULTS */;
/*!40101 SET COLLATION_CONNECTION=@OLD_COLLATION_CONNECTION */;
/*!40111 SET SQL_NOTES=@OLD_SQL_NOTES */;

-- Dump completed on 2025-11-07  0:42:42
