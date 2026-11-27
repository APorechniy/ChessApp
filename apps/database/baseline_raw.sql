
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
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `attendance` (
  `id` varchar(36) COLLATE utf8mb4_unicode_ci NOT NULL,
  `student_id` varchar(36) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `students_group_id` varchar(36) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `learning_topic_id` varchar(36) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `coach_id` varchar(36) COLLATE utf8mb4_unicode_ci NOT NULL,
  `quality_id` varchar(36) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `is_online` tinyint(1) DEFAULT '0',
  `meet_link` varchar(200) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `is_freeze` tinyint(1) DEFAULT '0',
  `type` enum('REGULAR','TRIAL','GROUP') COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `is_deleted` tinyint(1) DEFAULT '0',
  `start_date` timestamp NULL DEFAULT NULL,
  `end_date` timestamp NULL DEFAULT NULL,
  `preset_id` varchar(36) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `learning_topic_id` (`learning_topic_id`),
  KEY `student_id` (`student_id`),
  KEY `coach_id` (`coach_id`),
  KEY `quality_id` (`quality_id`),
  KEY `fk_attendance_group` (`students_group_id`),
  KEY `preset_id` (`preset_id`),
  CONSTRAINT `attendance_ibfk_1` FOREIGN KEY (`learning_topic_id`) REFERENCES `learning_topics` (`id`),
  CONSTRAINT `attendance_ibfk_2` FOREIGN KEY (`student_id`) REFERENCES `students` (`id`),
  CONSTRAINT `attendance_ibfk_3` FOREIGN KEY (`coach_id`) REFERENCES `users` (`id`),
  CONSTRAINT `attendance_ibfk_4` FOREIGN KEY (`quality_id`) REFERENCES `quality` (`id`),
  CONSTRAINT `attendance_ibfk_5` FOREIGN KEY (`preset_id`) REFERENCES `attendance_preset` (`id`),
  CONSTRAINT `fk_attendance_group` FOREIGN KEY (`students_group_id`) REFERENCES `students_groups` (`id`),
  CONSTRAINT `chk_attendance_type_requirements` CHECK ((((`type` in (_utf8mb4'REGULAR',_utf8mb4'TRIAL')) and (`student_id` is not null) and (`students_group_id` is null)) or ((`type` = _utf8mb4'GROUP') and (`student_id` is null) and (`students_group_id` is not null))))
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `attendance_additional_tasks` (
  `id` varchar(36) COLLATE utf8mb4_unicode_ci NOT NULL,
  `attendance_id` varchar(36) COLLATE utf8mb4_unicode_ci NOT NULL,
  `task_id` varchar(36) COLLATE utf8mb4_unicode_ci NOT NULL,
  PRIMARY KEY (`id`),
  KEY `task_id` (`task_id`),
  KEY `attendance_additional_tasks_ibfk_1` (`attendance_id`),
  CONSTRAINT `attendance_additional_tasks_ibfk_1` FOREIGN KEY (`attendance_id`) REFERENCES `attendance` (`id`) ON DELETE CASCADE,
  CONSTRAINT `attendance_additional_tasks_ibfk_2` FOREIGN KEY (`task_id`) REFERENCES `tasks` (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
SET @saved_cs_client     = @@character_set_client;
/*!50503 SET character_set_client = utf8mb4 */;
/*!50001 CREATE VIEW `attendance_additional_tasks_view` AS SELECT 
 1 AS `attendance_id`,
 1 AS `additional_tasks`*/;
SET character_set_client = @saved_cs_client;
SET @saved_cs_client     = @@character_set_client;
/*!50503 SET character_set_client = utf8mb4 */;
/*!50001 CREATE VIEW `attendance_base_view` AS SELECT 
 1 AS `id`,
 1 AS `startDate`,
 1 AS `endDate`,
 1 AS `isOnline`,
 1 AS `meetLink`,
 1 AS `isFreeze`,
 1 AS `type`,
 1 AS `isDeleted`,
 1 AS `presetId`,
 1 AS `learningTopic`,
 1 AS `student`,
 1 AS `group`,
 1 AS `coach`,
 1 AS `quality`,
 1 AS `tasks`,
 1 AS `additionalTasks`*/;
SET character_set_client = @saved_cs_client;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `attendance_main_tasks` (
  `id` varchar(36) COLLATE utf8mb4_unicode_ci NOT NULL,
  `attendance_id` varchar(36) COLLATE utf8mb4_unicode_ci NOT NULL,
  `task_id` varchar(36) COLLATE utf8mb4_unicode_ci NOT NULL,
  PRIMARY KEY (`id`),
  KEY `task_id` (`task_id`),
  KEY `attendance_main_tasks_ibfk_1` (`attendance_id`),
  CONSTRAINT `attendance_main_tasks_ibfk_1` FOREIGN KEY (`attendance_id`) REFERENCES `attendance` (`id`) ON DELETE CASCADE,
  CONSTRAINT `attendance_main_tasks_ibfk_2` FOREIGN KEY (`task_id`) REFERENCES `tasks` (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
SET @saved_cs_client     = @@character_set_client;
/*!50503 SET character_set_client = utf8mb4 */;
/*!50001 CREATE VIEW `attendance_main_tasks_view` AS SELECT 
 1 AS `attendance_id`,
 1 AS `main_tasks`*/;
SET character_set_client = @saved_cs_client;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `attendance_preset` (
  `id` varchar(36) COLLATE utf8mb4_unicode_ci NOT NULL,
  `student_id` varchar(36) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `students_group_id` varchar(36) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `type` enum('REGULAR','GROUP') COLLATE utf8mb4_unicode_ci DEFAULT 'REGULAR',
  `start_time_local` time NOT NULL,
  `end_time_local` time NOT NULL,
  `timezone` varchar(50) COLLATE utf8mb4_unicode_ci NOT NULL,
  `excluded_dates` json NOT NULL DEFAULT (json_array()),
  `end_date` timestamp NOT NULL,
  `rrule` varchar(500) COLLATE utf8mb4_unicode_ci NOT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `id` (`id`),
  KEY `student_id` (`student_id`),
  KEY `students_group_id` (`students_group_id`),
  CONSTRAINT `attendance_preset_ibfk_1` FOREIGN KEY (`student_id`) REFERENCES `students` (`id`),
  CONSTRAINT `attendance_preset_ibfk_2` FOREIGN KEY (`students_group_id`) REFERENCES `students_groups` (`id`),
  CONSTRAINT `chk_attendance_preset_type_requirements` CHECK ((((`type` = _utf8mb4'REGULAR') and (`student_id` is not null) and (`students_group_id` is null)) or ((`type` = _utf8mb4'GROUP') and (`student_id` is null) and (`students_group_id` is not null))))
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
SET @saved_cs_client     = @@character_set_client;
/*!50503 SET character_set_client = utf8mb4 */;
/*!50001 CREATE VIEW `attendance_preset_view` AS SELECT 
 1 AS `id`,
 1 AS `startTimeLocal`,
 1 AS `endTimeLocal`,
 1 AS `timezone`,
 1 AS `type`,
 1 AS `rrule`,
 1 AS `endDate`,
 1 AS `excludedDates`,
 1 AS `student`,
 1 AS `group`*/;
SET character_set_client = @saved_cs_client;
SET @saved_cs_client     = @@character_set_client;
/*!50503 SET character_set_client = utf8mb4 */;
/*!50001 CREATE VIEW `chess_game_view` AS SELECT 
 1 AS `id`,
 1 AS `whitePlayer`,
 1 AS `blackPlayer`,
 1 AS `year`,
 1 AS `chessOpening`*/;
SET character_set_client = @saved_cs_client;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `chess_games` (
  `id` varchar(36) COLLATE utf8mb4_unicode_ci NOT NULL,
  `white_player` varchar(100) COLLATE utf8mb4_unicode_ci NOT NULL,
  `black_player` varchar(100) COLLATE utf8mb4_unicode_ci NOT NULL,
  `year` varchar(50) COLLATE utf8mb4_unicode_ci NOT NULL,
  `chess_opening_id` varchar(36) COLLATE utf8mb4_unicode_ci NOT NULL,
  PRIMARY KEY (`id`),
  KEY `chess_opening_id` (`chess_opening_id`),
  CONSTRAINT `chess_games_ibfk_1` FOREIGN KEY (`chess_opening_id`) REFERENCES `chess_openings` (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `chess_openings` (
  `id` varchar(36) COLLATE utf8mb4_unicode_ci NOT NULL,
  `name` varchar(100) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  PRIMARY KEY (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
SET @saved_cs_client     = @@character_set_client;
/*!50503 SET character_set_client = utf8mb4 */;
/*!50001 CREATE VIEW `coach_view` AS SELECT 
 1 AS `id`,
 1 AS `firstName`,
 1 AS `lastName`,
 1 AS `birthDate`,
 1 AS `avatar`,
 1 AS `fshrId`,
 1 AS `fideId`,
 1 AS `phone`,
 1 AS `email`,
 1 AS `biography`,
 1 AS `joinDate`,
 1 AS `isFired`*/;
SET character_set_client = @saved_cs_client;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `coaches` (
  `id` varchar(36) COLLATE utf8mb4_unicode_ci NOT NULL,
  `first_name` varchar(100) COLLATE utf8mb4_unicode_ci NOT NULL,
  `last_name` varchar(100) COLLATE utf8mb4_unicode_ci NOT NULL,
  `birth_date` varchar(50) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `avatar` varchar(200) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `phone` varchar(20) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `email` varchar(100) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `biography` text COLLATE utf8mb4_unicode_ci,
  `fshr_id` int DEFAULT NULL,
  `fide_id` int DEFAULT NULL,
  `join_date` date DEFAULT (curdate()),
  `is_fired` tinyint(1) DEFAULT '0',
  PRIMARY KEY (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
SET @saved_cs_client     = @@character_set_client;
/*!50503 SET character_set_client = utf8mb4 */;
/*!50001 CREATE VIEW `homework_solution_view` AS SELECT 
 1 AS `id`,
 1 AS `student`,
 1 AS `homework`,
 1 AS `status`,
 1 AS `startedAt`,
 1 AS `finishedAt`*/;
SET character_set_client = @saved_cs_client;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `homework_solutions` (
  `id` varchar(36) COLLATE utf8mb4_unicode_ci NOT NULL,
  `student_id` varchar(36) COLLATE utf8mb4_unicode_ci NOT NULL,
  `homework_id` varchar(36) COLLATE utf8mb4_unicode_ci NOT NULL,
  `status` enum('new','in_progress','solved','checked') COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'new',
  `started_at` timestamp NULL DEFAULT NULL,
  `finished_at` timestamp NULL DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `id` (`id`,`homework_id`),
  UNIQUE KEY `uq_solution_homework_student` (`homework_id`,`student_id`),
  KEY `student_id` (`student_id`),
  CONSTRAINT `homework_solutions_ibfk_1` FOREIGN KEY (`student_id`) REFERENCES `students` (`id`) ON DELETE CASCADE ON UPDATE CASCADE,
  CONSTRAINT `homework_solutions_ibfk_2` FOREIGN KEY (`homework_id`) REFERENCES `homeworks` (`id`) ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `homework_tasks` (
  `id` varchar(36) COLLATE utf8mb4_unicode_ci NOT NULL,
  `order_index` int NOT NULL,
  `homework_id` varchar(36) COLLATE utf8mb4_unicode_ci NOT NULL,
  `task_id` varchar(36) COLLATE utf8mb4_unicode_ci NOT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `id` (`id`,`homework_id`),
  UNIQUE KEY `uq_homework_task` (`homework_id`,`task_id`),
  KEY `task_id` (`task_id`),
  CONSTRAINT `homework_tasks_ibfk_1` FOREIGN KEY (`homework_id`) REFERENCES `homeworks` (`id`) ON DELETE CASCADE ON UPDATE CASCADE,
  CONSTRAINT `homework_tasks_ibfk_2` FOREIGN KEY (`task_id`) REFERENCES `tasks` (`id`) ON DELETE RESTRICT ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
SET @saved_cs_client     = @@character_set_client;
/*!50503 SET character_set_client = utf8mb4 */;
/*!50001 CREATE VIEW `homework_tasks_view` AS SELECT 
 1 AS `id`,
 1 AS `orderIndex`,
 1 AS `homeworkId`,
 1 AS `task`*/;
SET character_set_client = @saved_cs_client;
SET @saved_cs_client     = @@character_set_client;
/*!50503 SET character_set_client = utf8mb4 */;
/*!50001 CREATE VIEW `homework_view` AS SELECT 
 1 AS `id`,
 1 AS `name`,
 1 AS `expiresAt`,
 1 AS `attendanceId`,
 1 AS `tasks`*/;
SET character_set_client = @saved_cs_client;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `homeworks` (
  `id` varchar(36) COLLATE utf8mb4_unicode_ci NOT NULL,
  `attendance_id` varchar(36) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `name` text COLLATE utf8mb4_unicode_ci NOT NULL,
  `expires_at` timestamp NOT NULL,
  PRIMARY KEY (`id`),
  KEY `attendance_id` (`attendance_id`),
  CONSTRAINT `homeworks_ibfk_1` FOREIGN KEY (`attendance_id`) REFERENCES `attendance` (`id`) ON DELETE SET NULL ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
SET @saved_cs_client     = @@character_set_client;
/*!50503 SET character_set_client = utf8mb4 */;
/*!50001 CREATE VIEW `learning_topic_view` AS SELECT 
 1 AS `id`,
 1 AS `name`,
 1 AS `description`,
 1 AS `level`*/;
SET character_set_client = @saved_cs_client;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `learning_topics` (
  `id` varchar(36) COLLATE utf8mb4_unicode_ci NOT NULL,
  `name` varchar(150) COLLATE utf8mb4_unicode_ci NOT NULL,
  `description` mediumtext COLLATE utf8mb4_unicode_ci,
  `level_id` varchar(36) COLLATE utf8mb4_unicode_ci NOT NULL,
  PRIMARY KEY (`id`),
  KEY `level_id` (`level_id`),
  CONSTRAINT `learning_topics_ibfk_1` FOREIGN KEY (`level_id`) REFERENCES `levels` (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
SET @saved_cs_client     = @@character_set_client;
/*!50503 SET character_set_client = utf8mb4 */;
/*!50001 CREATE VIEW `level_view` AS SELECT 
 1 AS `id`,
 1 AS `name`,
 1 AS `description`,
 1 AS `hoursRequired`*/;
SET character_set_client = @saved_cs_client;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `levels` (
  `id` varchar(36) COLLATE utf8mb4_unicode_ci NOT NULL,
  `name` varchar(100) COLLATE utf8mb4_unicode_ci NOT NULL,
  `hours_required` int NOT NULL,
  `description` mediumtext COLLATE utf8mb4_unicode_ci,
  PRIMARY KEY (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `payments` (
  `id` varchar(36) COLLATE utf8mb4_unicode_ci NOT NULL,
  `status` enum('pending','waiting_for_capture','succeeded','canceled') COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `amount_value` varchar(50) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `amount_currency` varchar(5) COLLATE utf8mb4_unicode_ci DEFAULT 'RUB',
  `description` mediumtext COLLATE utf8mb4_unicode_ci,
  `recipient_account_id` varchar(50) COLLATE utf8mb4_unicode_ci NOT NULL,
  `recipient_gateway_id` varchar(50) COLLATE utf8mb4_unicode_ci NOT NULL,
  `confirmation_type` varchar(30) COLLATE utf8mb4_unicode_ci NOT NULL,
  `confirmation_token` varchar(100) COLLATE utf8mb4_unicode_ci NOT NULL,
  `test` tinyint(1) DEFAULT '1',
  `paid` tinyint(1) DEFAULT '0',
  `refundable` tinyint(1) DEFAULT '0',
  `metadata` mediumtext COLLATE utf8mb4_unicode_ci,
  `created_at` timestamp NULL DEFAULT NULL,
  PRIMARY KEY (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `quality` (
  `id` varchar(36) COLLATE utf8mb4_unicode_ci NOT NULL,
  `name` varchar(100) COLLATE utf8mb4_unicode_ci NOT NULL,
  `label` varchar(50) COLLATE utf8mb4_unicode_ci NOT NULL,
  `label_for` varchar(50) COLLATE utf8mb4_unicode_ci NOT NULL,
  `light_color` varchar(9) COLLATE utf8mb4_unicode_ci NOT NULL,
  `dark_color` varchar(9) COLLATE utf8mb4_unicode_ci NOT NULL,
  PRIMARY KEY (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
SET @saved_cs_client     = @@character_set_client;
/*!50503 SET character_set_client = utf8mb4 */;
/*!50001 CREATE VIEW `quality_view` AS SELECT 
 1 AS `id`,
 1 AS `name`,
 1 AS `label`,
 1 AS `labelFor`,
 1 AS `lightColor`,
 1 AS `darkColor`*/;
SET character_set_client = @saved_cs_client;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `settings` (
  `id` varchar(36) COLLATE utf8mb4_unicode_ci NOT NULL,
  `name` varchar(100) COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'Клуб',
  `logo` varchar(200) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `vk_link` varchar(100) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `email` varchar(50) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `phone` varchar(12) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `legal_name` varchar(200) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `itin` varchar(12) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `ukassa_id` varchar(10) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `ukassa_api_key` varchar(100) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `ukassa_is_connected` tinyint(1) DEFAULT '0',
  PRIMARY KEY (`id`),
  UNIQUE KEY `id` (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
SET @saved_cs_client     = @@character_set_client;
/*!50503 SET character_set_client = utf8mb4 */;
/*!50001 CREATE VIEW `settings_view` AS SELECT 
 1 AS `id`,
 1 AS `name`,
 1 AS `logo`,
 1 AS `vkLink`,
 1 AS `email`,
 1 AS `phone`,
 1 AS `legalName`,
 1 AS `itin`,
 1 AS `ukassaId`,
 1 AS `ukassaApiKey`,
 1 AS `ukassaIsConnected`*/;
SET character_set_client = @saved_cs_client;
SET @saved_cs_client     = @@character_set_client;
/*!50503 SET character_set_client = utf8mb4 */;
/*!50001 CREATE VIEW `solution_answer_view` AS SELECT 
 1 AS `id`,
 1 AS `homeworkId`,
 1 AS `homeworkSolutionId`,
 1 AS `homeworkTask`,
 1 AS `answerText`,
 1 AS `startedAt`,
 1 AS `submittedAt`,
 1 AS `checkedAt`,
 1 AS `status`,
 1 AS `coachComment`*/;
SET character_set_client = @saved_cs_client;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `solution_answers` (
  `id` varchar(36) COLLATE utf8mb4_unicode_ci NOT NULL,
  `homework_id` varchar(36) COLLATE utf8mb4_unicode_ci NOT NULL,
  `homework_solution_id` varchar(36) COLLATE utf8mb4_unicode_ci NOT NULL,
  `homework_task_id` varchar(36) COLLATE utf8mb4_unicode_ci NOT NULL,
  `answer_text` text COLLATE utf8mb4_unicode_ci,
  `started_at` timestamp NULL DEFAULT NULL,
  `submitted_at` timestamp NULL DEFAULT NULL,
  `checked_at` timestamp NULL DEFAULT NULL,
  `status` enum('not_solved','check','error','almost','success') COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'not_solved',
  `coach_comment` text COLLATE utf8mb4_unicode_ci,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uq_answer_solution_task` (`homework_solution_id`,`homework_task_id`),
  KEY `homework_solution_id` (`homework_solution_id`,`homework_id`),
  KEY `homework_task_id` (`homework_task_id`,`homework_id`),
  CONSTRAINT `solution_answers_ibfk_1` FOREIGN KEY (`homework_solution_id`, `homework_id`) REFERENCES `homework_solutions` (`id`, `homework_id`) ON DELETE CASCADE ON UPDATE CASCADE,
  CONSTRAINT `solution_answers_ibfk_2` FOREIGN KEY (`homework_task_id`, `homework_id`) REFERENCES `homework_tasks` (`id`, `homework_id`) ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
SET @saved_cs_client     = @@character_set_client;
/*!50503 SET character_set_client = utf8mb4 */;
/*!50001 CREATE VIEW `student_statistic` AS SELECT 
 1 AS `studentId`,
 1 AS `activeDaysLastMonth`,
 1 AS `lessons`,
 1 AS `topics`,
 1 AS `tasksSolvedCount`*/;
SET character_set_client = @saved_cs_client;
SET @saved_cs_client     = @@character_set_client;
/*!50503 SET character_set_client = utf8mb4 */;
/*!50001 CREATE VIEW `student_view` AS SELECT 
 1 AS `id`,
 1 AS `firstName`,
 1 AS `lastName`,
 1 AS `birthDate`,
 1 AS `level`,
 1 AS `fshrId`,
 1 AS `fideId`,
 1 AS `phone`,
 1 AS `email`,
 1 AS `joinDate`,
 1 AS `notes`,
 1 AS `paidLessons`,
 1 AS `isExcluded`,
 1 AS `balance`*/;
SET character_set_client = @saved_cs_client;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `students` (
  `id` varchar(36) COLLATE utf8mb4_unicode_ci NOT NULL,
  `first_name` varchar(100) COLLATE utf8mb4_unicode_ci NOT NULL,
  `last_name` varchar(100) COLLATE utf8mb4_unicode_ci NOT NULL,
  `level_id` varchar(36) COLLATE utf8mb4_unicode_ci NOT NULL,
  `phone` varchar(20) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `email` varchar(100) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `join_date` date DEFAULT (curdate()),
  `notes` mediumtext COLLATE utf8mb4_unicode_ci,
  `paid_lessons` int DEFAULT '0',
  `fshr_id` int DEFAULT NULL,
  `fide_id` int DEFAULT NULL,
  `is_excluded` tinyint(1) DEFAULT '0',
  `avatar` varchar(200) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `birth_date` date DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `level_id` (`level_id`),
  CONSTRAINT `students_ibfk_1` FOREIGN KEY (`level_id`) REFERENCES `levels` (`id`),
  CONSTRAINT `students_ibfk_2` FOREIGN KEY (`id`) REFERENCES `users` (`id`) ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `students_attended` (
  `student_id` varchar(36) COLLATE utf8mb4_unicode_ci NOT NULL,
  `attendance_id` varchar(36) COLLATE utf8mb4_unicode_ci NOT NULL,
  `attended` tinyint(1) DEFAULT '0',
  PRIMARY KEY (`student_id`,`attendance_id`),
  KEY `attendance_id` (`attendance_id`),
  CONSTRAINT `students_attended_ibfk_1` FOREIGN KEY (`student_id`) REFERENCES `students` (`id`) ON DELETE CASCADE,
  CONSTRAINT `students_attended_ibfk_2` FOREIGN KEY (`attendance_id`) REFERENCES `attendance` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
SET @saved_cs_client     = @@character_set_client;
/*!50503 SET character_set_client = utf8mb4 */;
/*!50001 CREATE VIEW `students_attended_view` AS SELECT 
 1 AS `attendanceId`,
 1 AS `student`,
 1 AS `attended`*/;
SET character_set_client = @saved_cs_client;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `students_balance_transaction` (
  `id` varchar(36) COLLATE utf8mb4_unicode_ci NOT NULL,
  `student_id` varchar(36) COLLATE utf8mb4_unicode_ci NOT NULL,
  `attendance_id` varchar(36) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `payment_id` varchar(36) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `type` enum('REPLENISHMENT','WRITE-OFF') COLLATE utf8mb4_unicode_ci NOT NULL,
  `sum` int NOT NULL,
  `created_at` timestamp NOT NULL,
  PRIMARY KEY (`id`),
  KEY `student_id` (`student_id`),
  KEY `attendance_id` (`attendance_id`),
  KEY `payment_id` (`payment_id`),
  CONSTRAINT `students_balance_transaction_ibfk_1` FOREIGN KEY (`student_id`) REFERENCES `students` (`id`),
  CONSTRAINT `students_balance_transaction_ibfk_2` FOREIGN KEY (`attendance_id`) REFERENCES `attendance` (`id`),
  CONSTRAINT `students_balance_transaction_ibfk_3` FOREIGN KEY (`payment_id`) REFERENCES `payments` (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
SET @saved_cs_client     = @@character_set_client;
/*!50503 SET character_set_client = utf8mb4 */;
/*!50001 CREATE VIEW `students_balance_transaction_view` AS SELECT 
 1 AS `id`,
 1 AS `student`,
 1 AS `payment`,
 1 AS `attendanceId`,
 1 AS `type`,
 1 AS `sum`,
 1 AS `createdAt`*/;
SET character_set_client = @saved_cs_client;
SET @saved_cs_client     = @@character_set_client;
/*!50503 SET character_set_client = utf8mb4 */;
/*!50001 CREATE VIEW `students_group_view` AS SELECT 
 1 AS `id`,
 1 AS `name`,
 1 AS `description`,
 1 AS `color`,
 1 AS `students`*/;
SET character_set_client = @saved_cs_client;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `students_groups` (
  `id` varchar(36) COLLATE utf8mb4_unicode_ci NOT NULL,
  `name` varchar(50) COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'Группа',
  `description` varchar(200) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `color` varchar(6) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `is_deleted` tinyint(1) DEFAULT '0',
  PRIMARY KEY (`id`),
  UNIQUE KEY `id` (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
SET @saved_cs_client     = @@character_set_client;
/*!50503 SET character_set_client = utf8mb4 */;
/*!50001 CREATE VIEW `task_view` AS SELECT 
 1 AS `id`,
 1 AS `name`,
 1 AS `description`,
 1 AS `position`,
 1 AS `learningTopic`,
 1 AS `quality`*/;
SET character_set_client = @saved_cs_client;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `tasks` (
  `id` varchar(36) COLLATE utf8mb4_unicode_ci NOT NULL,
  `name` varchar(100) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `learning_topic_id` varchar(36) COLLATE utf8mb4_unicode_ci NOT NULL,
  `quality_id` varchar(36) COLLATE utf8mb4_unicode_ci NOT NULL,
  `is_removed` tinyint(1) DEFAULT '0',
  `position` varchar(87) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `description` text COLLATE utf8mb4_unicode_ci,
  PRIMARY KEY (`id`),
  UNIQUE KEY `name` (`name`),
  KEY `learning_topic_id` (`learning_topic_id`),
  KEY `quality_id` (`quality_id`),
  CONSTRAINT `tasks_ibfk_1` FOREIGN KEY (`learning_topic_id`) REFERENCES `learning_topics` (`id`),
  CONSTRAINT `tasks_ibfk_2` FOREIGN KEY (`quality_id`) REFERENCES `quality` (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `user_balance` (
  `user_id` varchar(36) COLLATE utf8mb4_unicode_ci NOT NULL,
  `balance` decimal(10,0) NOT NULL DEFAULT '0',
  UNIQUE KEY `user_id` (`user_id`),
  CONSTRAINT `user_balance_ibfk_1` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `user_groups` (
  `student_id` varchar(36) COLLATE utf8mb4_unicode_ci NOT NULL,
  `students_group_id` varchar(36) COLLATE utf8mb4_unicode_ci NOT NULL,
  PRIMARY KEY (`student_id`,`students_group_id`),
  KEY `students_group_id` (`students_group_id`),
  CONSTRAINT `user_groups_ibfk_1` FOREIGN KEY (`student_id`) REFERENCES `students` (`id`) ON DELETE CASCADE,
  CONSTRAINT `user_groups_ibfk_2` FOREIGN KEY (`students_group_id`) REFERENCES `students_groups` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `user_payments` (
  `user_id` varchar(36) COLLATE utf8mb4_unicode_ci NOT NULL,
  `payment_id` varchar(36) COLLATE utf8mb4_unicode_ci NOT NULL,
  KEY `user_id` (`user_id`),
  KEY `payment_id` (`payment_id`),
  CONSTRAINT `user_payments_ibfk_1` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`),
  CONSTRAINT `user_payments_ibfk_2` FOREIGN KEY (`payment_id`) REFERENCES `payments` (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
SET @saved_cs_client     = @@character_set_client;
/*!50503 SET character_set_client = utf8mb4 */;
/*!50001 CREATE VIEW `user_payments_view` AS SELECT 
 1 AS `user`,
 1 AS `payment`*/;
SET character_set_client = @saved_cs_client;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `users` (
  `id` varchar(36) COLLATE utf8mb4_unicode_ci NOT NULL,
  `username` varchar(50) COLLATE utf8mb4_unicode_ci NOT NULL,
  `password` varchar(100) COLLATE utf8mb4_unicode_ci NOT NULL,
  `role` enum('admin','coach','student','parent') COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  PRIMARY KEY (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'NO_AUTO_VALUE_ON_ZERO' */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` FUNCTION `get_chess_games_by_chess_opening_id`(`chess_opening_id` VARCHAR(36)) RETURNS json
BEGIN
    DECLARE result JSON;
    
    SELECT JSON_ARRAYAGG(JSON_OBJECT("id", cg.id, "whitePlayer", cg.white_player, "blackPlayer", cg.black_player, "year", cg.year, "chessOpening", JSON_OBJECT("id", co.id, "name", co.name))) INTO result    
    FROM chess_games cg

    LEFT JOIN chess_openings co ON co.id = cg.chess_opening_id
    WHERE cg.chess_opening_id = chess_opening_id;
    
    RETURN result;
END ;;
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
/*!50003 SET sql_mode              = 'NO_AUTO_VALUE_ON_ZERO' */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` FUNCTION `get_tasks_by_learning_topic_id`(`learning_topic_id` VARCHAR(36)) RETURNS json
BEGIN
    DECLARE result JSON;
    
    SELECT JSON_ARRAYAGG(
        JSON_OBJECT(
            "id", t.id, 
            "name", t.name, 
            "learningTopic", JSON_OBJECT("id", ltv.id, "name", ltv.name, "description", ltv.description, "level", ltv.level),
            "quality", JSON_OBJECT("id", q.id, "name", q.name, "label", q.label, "lightColor", q.lightColor, "darkColor", q.darkColor)
            )
        ) INTO result    
    FROM tasks t

    LEFT JOIN quality_view q ON q.id = t.quality_id
    LEFT JOIN learning_topic_view ltv ON ltv.id = t.learning_topic_id
    WHERE t.learning_topic_id = learning_topic_id;
    
    RETURN result;
END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50001 DROP VIEW IF EXISTS `attendance_additional_tasks_view`*/;
/*!50001 SET @saved_cs_client          = @@character_set_client */;
/*!50001 SET @saved_cs_results         = @@character_set_results */;
/*!50001 SET @saved_col_connection     = @@collation_connection */;
/*!50001 SET character_set_client      = utf8mb4 */;
/*!50001 SET character_set_results     = utf8mb4 */;
/*!50001 SET collation_connection      = utf8mb4_unicode_ci */;
/*!50001 CREATE ALGORITHM=UNDEFINED */
/*!50013 DEFINER=`root`@`%` SQL SECURITY DEFINER */
/*!50001 VIEW `attendance_additional_tasks_view` AS select `aat`.`attendance_id` AS `attendance_id`,json_arrayagg(json_object('id',`tv`.`id`,'name',`tv`.`name`,'description',`tv`.`description`,'learningTopic',`tv`.`learningTopic`,'quality',`tv`.`quality`)) AS `additional_tasks` from (`attendance_additional_tasks` `aat` left join `task_view` `tv` on((`tv`.`id` = `aat`.`task_id`))) group by `aat`.`attendance_id` */;
/*!50001 SET character_set_client      = @saved_cs_client */;
/*!50001 SET character_set_results     = @saved_cs_results */;
/*!50001 SET collation_connection      = @saved_col_connection */;
/*!50001 DROP VIEW IF EXISTS `attendance_base_view`*/;
/*!50001 SET @saved_cs_client          = @@character_set_client */;
/*!50001 SET @saved_cs_results         = @@character_set_results */;
/*!50001 SET @saved_col_connection     = @@collation_connection */;
/*!50001 SET character_set_client      = utf8mb4 */;
/*!50001 SET character_set_results     = utf8mb4 */;
/*!50001 SET collation_connection      = utf8mb4_unicode_ci */;
/*!50001 CREATE ALGORITHM=UNDEFINED */
/*!50013 DEFINER=`root`@`%` SQL SECURITY DEFINER */
/*!50001 VIEW `attendance_base_view` AS select `a`.`id` AS `id`,`a`.`start_date` AS `startDate`,`a`.`end_date` AS `endDate`,`a`.`is_online` AS `isOnline`,`a`.`meet_link` AS `meetLink`,`a`.`is_freeze` AS `isFreeze`,`a`.`type` AS `type`,`a`.`is_deleted` AS `isDeleted`,`a`.`preset_id` AS `presetId`,json_object('id',`ltv`.`id`,'name',`ltv`.`name`,'description',`ltv`.`description`,'level',`ltv`.`level`) AS `learningTopic`,nullif(json_object('id',`s`.`id`,'firstName',`s`.`firstName`,'lastName',`s`.`lastName`),json_object('id',NULL,'firstName',NULL,'lastName',NULL)) AS `student`,nullif(json_object('id',`sgv`.`id`,'name',`sgv`.`name`,'description',`sgv`.`description`,'color',`sgv`.`color`,'students',`sgv`.`students`),json_object('id',NULL,'name',NULL,'description',NULL,'color',NULL,'students',NULL)) AS `group`,json_object('id',`cv`.`id`,'firstName',`cv`.`firstName`,'lastName',`cv`.`lastName`) AS `coach`,json_object('id',`q`.`id`,'name',`q`.`name`,'label',`q`.`label`,'lightColor',`q`.`lightColor`,'darkColor',`q`.`darkColor`) AS `quality`,(select `amtv`.`main_tasks` from `attendance_main_tasks_view` `amtv` where (`amtv`.`attendance_id` = `a`.`id`)) AS `tasks`,(select `aatv`.`additional_tasks` from `attendance_additional_tasks_view` `aatv` where (`aatv`.`attendance_id` = `a`.`id`)) AS `additionalTasks` from (((((`attendance` `a` left join `student_view` `s` on((`s`.`id` = `a`.`student_id`))) left join `students_group_view` `sgv` on((`sgv`.`id` = `a`.`students_group_id`))) left join `coach_view` `cv` on((`cv`.`id` = `a`.`coach_id`))) left join `learning_topic_view` `ltv` on((`ltv`.`id` = `a`.`learning_topic_id`))) left join `quality_view` `q` on((`q`.`id` = `a`.`quality_id`))) where (`a`.`is_deleted` = 0) */;
/*!50001 SET character_set_client      = @saved_cs_client */;
/*!50001 SET character_set_results     = @saved_cs_results */;
/*!50001 SET collation_connection      = @saved_col_connection */;
/*!50001 DROP VIEW IF EXISTS `attendance_main_tasks_view`*/;
/*!50001 SET @saved_cs_client          = @@character_set_client */;
/*!50001 SET @saved_cs_results         = @@character_set_results */;
/*!50001 SET @saved_col_connection     = @@collation_connection */;
/*!50001 SET character_set_client      = utf8mb4 */;
/*!50001 SET character_set_results     = utf8mb4 */;
/*!50001 SET collation_connection      = utf8mb4_unicode_ci */;
/*!50001 CREATE ALGORITHM=UNDEFINED */
/*!50013 DEFINER=`root`@`%` SQL SECURITY DEFINER */
/*!50001 VIEW `attendance_main_tasks_view` AS select `amt`.`attendance_id` AS `attendance_id`,json_arrayagg(json_object('id',`tv`.`id`,'name',`tv`.`name`,'description',`tv`.`description`,'learningTopic',`tv`.`learningTopic`,'quality',`tv`.`quality`)) AS `main_tasks` from (`attendance_main_tasks` `amt` left join `task_view` `tv` on((`tv`.`id` = `amt`.`task_id`))) group by `amt`.`attendance_id` */;
/*!50001 SET character_set_client      = @saved_cs_client */;
/*!50001 SET character_set_results     = @saved_cs_results */;
/*!50001 SET collation_connection      = @saved_col_connection */;
/*!50001 DROP VIEW IF EXISTS `attendance_preset_view`*/;
/*!50001 SET @saved_cs_client          = @@character_set_client */;
/*!50001 SET @saved_cs_results         = @@character_set_results */;
/*!50001 SET @saved_col_connection     = @@collation_connection */;
/*!50001 SET character_set_client      = utf8mb4 */;
/*!50001 SET character_set_results     = utf8mb4 */;
/*!50001 SET collation_connection      = utf8mb4_unicode_ci */;
/*!50001 CREATE ALGORITHM=UNDEFINED */
/*!50013 DEFINER=`root`@`%` SQL SECURITY DEFINER */
/*!50001 VIEW `attendance_preset_view` AS select `ap`.`id` AS `id`,`ap`.`start_time_local` AS `startTimeLocal`,`ap`.`end_time_local` AS `endTimeLocal`,`ap`.`timezone` AS `timezone`,`ap`.`type` AS `type`,`ap`.`rrule` AS `rrule`,`ap`.`end_date` AS `endDate`,`ap`.`excluded_dates` AS `excludedDates`,nullif(json_object('id',`s`.`id`,'firstName',`s`.`firstName`,'lastName',`s`.`lastName`),json_object('id',NULL,'firstName',NULL,'lastName',NULL)) AS `student`,nullif(json_object('id',`sgv`.`id`,'name',`sgv`.`name`,'description',`sgv`.`description`,'color',`sgv`.`color`,'students',`sgv`.`students`),json_object('id',NULL,'name',NULL,'description',NULL,'color',NULL,'students',NULL)) AS `group` from ((`attendance_preset` `ap` left join `student_view` `s` on((`s`.`id` = `ap`.`student_id`))) left join `students_group_view` `sgv` on((`sgv`.`id` = `ap`.`students_group_id`))) */;
/*!50001 SET character_set_client      = @saved_cs_client */;
/*!50001 SET character_set_results     = @saved_cs_results */;
/*!50001 SET collation_connection      = @saved_col_connection */;
/*!50001 DROP VIEW IF EXISTS `chess_game_view`*/;
/*!50001 SET @saved_cs_client          = @@character_set_client */;
/*!50001 SET @saved_cs_results         = @@character_set_results */;
/*!50001 SET @saved_col_connection     = @@collation_connection */;
/*!50001 SET character_set_client      = utf8mb4 */;
/*!50001 SET character_set_results     = utf8mb4 */;
/*!50001 SET collation_connection      = utf8mb4_0900_ai_ci */;
/*!50001 CREATE ALGORITHM=UNDEFINED */
/*!50013 DEFINER=`root`@`localhost` SQL SECURITY DEFINER */
/*!50001 VIEW `chess_game_view` (`id`,`whitePlayer`,`blackPlayer`,`year`,`chessOpening`) AS select `cg`.`id` AS `id`,`cg`.`white_player` AS `white_player`,`cg`.`black_player` AS `black_player`,`cg`.`year` AS `year`,json_object('id',`co`.`id`,'name',`co`.`name`) AS `chessOpening` from (`chess_games` `cg` left join `chess_openings` `co` on((`cg`.`chess_opening_id` = `co`.`id`))) */;
/*!50001 SET character_set_client      = @saved_cs_client */;
/*!50001 SET character_set_results     = @saved_cs_results */;
/*!50001 SET collation_connection      = @saved_col_connection */;
/*!50001 DROP VIEW IF EXISTS `coach_view`*/;
/*!50001 SET @saved_cs_client          = @@character_set_client */;
/*!50001 SET @saved_cs_results         = @@character_set_results */;
/*!50001 SET @saved_col_connection     = @@collation_connection */;
/*!50001 SET character_set_client      = utf8mb4 */;
/*!50001 SET character_set_results     = utf8mb4 */;
/*!50001 SET collation_connection      = utf8mb4_unicode_ci */;
/*!50001 CREATE ALGORITHM=UNDEFINED */
/*!50013 DEFINER=`root`@`%` SQL SECURITY DEFINER */
/*!50001 VIEW `coach_view` (`id`,`firstName`,`lastName`,`birthDate`,`avatar`,`fshrId`,`fideId`,`phone`,`email`,`biography`,`joinDate`,`isFired`) AS select `c`.`id` AS `id`,`c`.`first_name` AS `first_name`,`c`.`last_name` AS `last_name`,`c`.`birth_date` AS `birth_date`,`c`.`avatar` AS `avatar`,`c`.`fshr_id` AS `fshr_id`,`c`.`fide_id` AS `fide_id`,`c`.`phone` AS `phone`,`c`.`email` AS `email`,`c`.`biography` AS `biography`,`c`.`join_date` AS `join_date`,`c`.`is_fired` AS `is_fired` from `coaches` `c` order by `c`.`last_name` */;
/*!50001 SET character_set_client      = @saved_cs_client */;
/*!50001 SET character_set_results     = @saved_cs_results */;
/*!50001 SET collation_connection      = @saved_col_connection */;
/*!50001 DROP VIEW IF EXISTS `homework_solution_view`*/;
/*!50001 SET @saved_cs_client          = @@character_set_client */;
/*!50001 SET @saved_cs_results         = @@character_set_results */;
/*!50001 SET @saved_col_connection     = @@collation_connection */;
/*!50001 SET character_set_client      = utf8mb4 */;
/*!50001 SET character_set_results     = utf8mb4 */;
/*!50001 SET collation_connection      = utf8mb4_unicode_ci */;
/*!50001 CREATE ALGORITHM=UNDEFINED */
/*!50013 DEFINER=`root`@`%` SQL SECURITY DEFINER */
/*!50001 VIEW `homework_solution_view` (`id`,`student`,`homework`,`status`,`startedAt`,`finishedAt`) AS select `hs`.`id` AS `id`,(case when (`sv`.`id` is null) then NULL else json_object('id',`sv`.`id`,'firstName',`sv`.`firstName`,'lastName',`sv`.`lastName`,'birthDate',`sv`.`birthDate`,'level',`sv`.`level`,'fshrId',`sv`.`fshrId`,'fideId',`sv`.`fideId`,'phone',`sv`.`phone`,'email',`sv`.`email`,'joinDate',`sv`.`joinDate`,'notes',`sv`.`notes`,'paidLessons',`sv`.`paidLessons`,'isExcluded',`sv`.`isExcluded`,'balance',`sv`.`balance`) end) AS `student`,(case when (`hw`.`id` is null) then NULL else json_object('id',`hw`.`id`,'name',`hw`.`name`,'expiresAt',`hw`.`expiresAt`,'attendanceId',`hw`.`attendanceId`,'tasks',cast(`hw`.`tasks` as json)) end) AS `homework`,`hs`.`status` AS `status`,`hs`.`started_at` AS `startedAt`,`hs`.`finished_at` AS `finishedAt` from ((`homework_solutions` `hs` left join `student_view` `sv` on((`hs`.`student_id` = `sv`.`id`))) left join `homework_view` `hw` on((`hs`.`homework_id` = `hw`.`id`))) */;
/*!50001 SET character_set_client      = @saved_cs_client */;
/*!50001 SET character_set_results     = @saved_cs_results */;
/*!50001 SET collation_connection      = @saved_col_connection */;
/*!50001 DROP VIEW IF EXISTS `homework_tasks_view`*/;
/*!50001 SET @saved_cs_client          = @@character_set_client */;
/*!50001 SET @saved_cs_results         = @@character_set_results */;
/*!50001 SET @saved_col_connection     = @@collation_connection */;
/*!50001 SET character_set_client      = utf8mb4 */;
/*!50001 SET character_set_results     = utf8mb4 */;
/*!50001 SET collation_connection      = utf8mb4_unicode_ci */;
/*!50001 CREATE ALGORITHM=UNDEFINED */
/*!50013 DEFINER=`root`@`%` SQL SECURITY DEFINER */
/*!50001 VIEW `homework_tasks_view` AS select `ht`.`id` AS `id`,`ht`.`order_index` AS `orderIndex`,`ht`.`homework_id` AS `homeworkId`,json_object('id',`tv`.`id`,'name',`tv`.`name`,'description',`tv`.`description`,'position',`tv`.`position`,'learningTopic',`tv`.`learningTopic`) AS `task` from (`homework_tasks` `ht` left join `task_view` `tv` on((`tv`.`id` = `ht`.`task_id`))) order by `ht`.`order_index` */;
/*!50001 SET character_set_client      = @saved_cs_client */;
/*!50001 SET character_set_results     = @saved_cs_results */;
/*!50001 SET collation_connection      = @saved_col_connection */;
/*!50001 DROP VIEW IF EXISTS `homework_view`*/;
/*!50001 SET @saved_cs_client          = @@character_set_client */;
/*!50001 SET @saved_cs_results         = @@character_set_results */;
/*!50001 SET @saved_col_connection     = @@collation_connection */;
/*!50001 SET character_set_client      = utf8mb4 */;
/*!50001 SET character_set_results     = utf8mb4 */;
/*!50001 SET collation_connection      = utf8mb4_unicode_ci */;
/*!50001 CREATE ALGORITHM=UNDEFINED */
/*!50013 DEFINER=`root`@`%` SQL SECURITY DEFINER */
/*!50001 VIEW `homework_view` AS select `h`.`id` AS `id`,`h`.`name` AS `name`,`h`.`expires_at` AS `expiresAt`,`h`.`attendance_id` AS `attendanceId`,coalesce(json_arrayagg(json_object('id',`t`.`id`,'name',`t`.`name`,'description',`t`.`description`,'position',`t`.`position`,'orderIndex',`ht`.`order_index`)),json_array()) AS `tasks` from ((`homeworks` `h` left join `homework_tasks` `ht` on((`ht`.`homework_id` = `h`.`id`))) left join `task_view` `t` on((`t`.`id` = `ht`.`task_id`))) group by `h`.`id`,`h`.`name`,`h`.`expires_at`,`h`.`attendance_id` */;
/*!50001 SET character_set_client      = @saved_cs_client */;
/*!50001 SET character_set_results     = @saved_cs_results */;
/*!50001 SET collation_connection      = @saved_col_connection */;
/*!50001 DROP VIEW IF EXISTS `learning_topic_view`*/;
/*!50001 SET @saved_cs_client          = @@character_set_client */;
/*!50001 SET @saved_cs_results         = @@character_set_results */;
/*!50001 SET @saved_col_connection     = @@collation_connection */;
/*!50001 SET character_set_client      = utf8mb4 */;
/*!50001 SET character_set_results     = utf8mb4 */;
/*!50001 SET collation_connection      = utf8mb4_0900_ai_ci */;
/*!50001 CREATE ALGORITHM=UNDEFINED */
/*!50013 DEFINER=`root`@`localhost` SQL SECURITY DEFINER */
/*!50001 VIEW `learning_topic_view` (`id`,`name`,`description`,`level`) AS select `lt`.`id` AS `id`,`lt`.`name` AS `name`,`lt`.`description` AS `description`,json_object('id',`lv`.`id`,'name',`lv`.`name`,'hoursRequired',`lv`.`hoursRequired`,'description',`lv`.`description`) AS `level` from (`learning_topics` `lt` left join `level_view` `lv` on((`lt`.`level_id` = `lv`.`id`))) */;
/*!50001 SET character_set_client      = @saved_cs_client */;
/*!50001 SET character_set_results     = @saved_cs_results */;
/*!50001 SET collation_connection      = @saved_col_connection */;
/*!50001 DROP VIEW IF EXISTS `level_view`*/;
/*!50001 SET @saved_cs_client          = @@character_set_client */;
/*!50001 SET @saved_cs_results         = @@character_set_results */;
/*!50001 SET @saved_col_connection     = @@collation_connection */;
/*!50001 SET character_set_client      = utf8mb4 */;
/*!50001 SET character_set_results     = utf8mb4 */;
/*!50001 SET collation_connection      = utf8mb4_0900_ai_ci */;
/*!50001 CREATE ALGORITHM=UNDEFINED */
/*!50013 DEFINER=`root`@`localhost` SQL SECURITY DEFINER */
/*!50001 VIEW `level_view` (`id`,`name`,`description`,`hoursRequired`) AS select `levels`.`id` AS `id`,`levels`.`name` AS `name`,`levels`.`description` AS `description`,`levels`.`hours_required` AS `hours_required` from `levels` */;
/*!50001 SET character_set_client      = @saved_cs_client */;
/*!50001 SET character_set_results     = @saved_cs_results */;
/*!50001 SET collation_connection      = @saved_col_connection */;
/*!50001 DROP VIEW IF EXISTS `quality_view`*/;
/*!50001 SET @saved_cs_client          = @@character_set_client */;
/*!50001 SET @saved_cs_results         = @@character_set_results */;
/*!50001 SET @saved_col_connection     = @@collation_connection */;
/*!50001 SET character_set_client      = utf8mb4 */;
/*!50001 SET character_set_results     = utf8mb4 */;
/*!50001 SET collation_connection      = utf8mb4_0900_ai_ci */;
/*!50001 CREATE ALGORITHM=UNDEFINED */
/*!50013 DEFINER=`root`@`localhost` SQL SECURITY DEFINER */
/*!50001 VIEW `quality_view` (`id`,`name`,`label`,`labelFor`,`lightColor`,`darkColor`) AS select `quality`.`id` AS `id`,`quality`.`name` AS `name`,`quality`.`label` AS `label`,`quality`.`label_for` AS `label_for`,`quality`.`light_color` AS `light_color`,`quality`.`dark_color` AS `dark_color` from `quality` */;
/*!50001 SET character_set_client      = @saved_cs_client */;
/*!50001 SET character_set_results     = @saved_cs_results */;
/*!50001 SET collation_connection      = @saved_col_connection */;
/*!50001 DROP VIEW IF EXISTS `settings_view`*/;
/*!50001 SET @saved_cs_client          = @@character_set_client */;
/*!50001 SET @saved_cs_results         = @@character_set_results */;
/*!50001 SET @saved_col_connection     = @@collation_connection */;
/*!50001 SET character_set_client      = utf8mb4 */;
/*!50001 SET character_set_results     = utf8mb4 */;
/*!50001 SET collation_connection      = utf8mb4_unicode_ci */;
/*!50001 CREATE ALGORITHM=UNDEFINED */
/*!50013 DEFINER=`root`@`%` SQL SECURITY DEFINER */
/*!50001 VIEW `settings_view` (`id`,`name`,`logo`,`vkLink`,`email`,`phone`,`legalName`,`itin`,`ukassaId`,`ukassaApiKey`,`ukassaIsConnected`) AS select `settings`.`id` AS `id`,`settings`.`name` AS `name`,`settings`.`logo` AS `logo`,`settings`.`vk_link` AS `vk_link`,`settings`.`email` AS `email`,`settings`.`phone` AS `phone`,`settings`.`legal_name` AS `legal_name`,`settings`.`itin` AS `itin`,`settings`.`ukassa_id` AS `ukassa_id`,`settings`.`ukassa_api_key` AS `ukassa_api_key`,`settings`.`ukassa_is_connected` AS `ukassa_is_connected` from `settings` */;
/*!50001 SET character_set_client      = @saved_cs_client */;
/*!50001 SET character_set_results     = @saved_cs_results */;
/*!50001 SET collation_connection      = @saved_col_connection */;
/*!50001 DROP VIEW IF EXISTS `solution_answer_view`*/;
/*!50001 SET @saved_cs_client          = @@character_set_client */;
/*!50001 SET @saved_cs_results         = @@character_set_results */;
/*!50001 SET @saved_col_connection     = @@collation_connection */;
/*!50001 SET character_set_client      = utf8mb4 */;
/*!50001 SET character_set_results     = utf8mb4 */;
/*!50001 SET collation_connection      = utf8mb4_unicode_ci */;
/*!50001 CREATE ALGORITHM=UNDEFINED */
/*!50013 DEFINER=`root`@`%` SQL SECURITY DEFINER */
/*!50001 VIEW `solution_answer_view` AS select `sa`.`id` AS `id`,`sa`.`homework_id` AS `homeworkId`,`sa`.`homework_solution_id` AS `homeworkSolutionId`,json_object('id',`htv`.`id`,'orderIndex',`htv`.`orderIndex`,'task',`htv`.`task`) AS `homeworkTask`,`sa`.`answer_text` AS `answerText`,`sa`.`started_at` AS `startedAt`,`sa`.`submitted_at` AS `submittedAt`,`sa`.`checked_at` AS `checkedAt`,`sa`.`status` AS `status`,`sa`.`coach_comment` AS `coachComment` from (`solution_answers` `sa` left join `homework_tasks_view` `htv` on((`htv`.`id` = `sa`.`homework_task_id`))) */;
/*!50001 SET character_set_client      = @saved_cs_client */;
/*!50001 SET character_set_results     = @saved_cs_results */;
/*!50001 SET collation_connection      = @saved_col_connection */;
/*!50001 DROP VIEW IF EXISTS `student_statistic`*/;
/*!50001 SET @saved_cs_client          = @@character_set_client */;
/*!50001 SET @saved_cs_results         = @@character_set_results */;
/*!50001 SET @saved_col_connection     = @@collation_connection */;
/*!50001 SET character_set_client      = utf8mb4 */;
/*!50001 SET character_set_results     = utf8mb4 */;
/*!50001 SET collation_connection      = utf8mb4_unicode_ci */;
/*!50001 CREATE ALGORITHM=UNDEFINED */
/*!50013 DEFINER=`root`@`%` SQL SECURITY DEFINER */
/*!50001 VIEW `student_statistic` AS with `level_topics_total` as (select `learning_topics`.`level_id` AS `level_id`,count(`learning_topics`.`id`) AS `total_level_topics` from `learning_topics` group by `learning_topics`.`level_id`), `student_lessons` as (select coalesce(`sa`.`student_id`,`a`.`student_id`) AS `student_id`,`a`.`id` AS `attendance_id`,`a`.`learning_topic_id` AS `learning_topic_id`,`a`.`start_date` AS `start_date`,max((case when (`sa`.`attended` = 1) then 1 else 0 end)) AS `is_visited` from (`attendance` `a` left join `students_attended` `sa` on((`a`.`id` = `sa`.`attendance_id`))) where (`a`.`is_deleted` = 0) group by coalesce(`sa`.`student_id`,`a`.`student_id`),`a`.`id`,`a`.`learning_topic_id`,`a`.`start_date`), `active_days_monthly` as (select distinct `student_lessons`.`student_id` AS `student_id`,dayofmonth(`student_lessons`.`start_date`) AS `day_num` from `student_lessons` where ((`student_lessons`.`is_visited` = 1) and (`student_lessons`.`start_date` >= (now() - interval 1 month))) order by `day_num`), `active_days_array` as (select `active_days_monthly`.`student_id` AS `student_id`,json_arrayagg(`active_days_monthly`.`day_num`) AS `active_days_json` from `active_days_monthly` group by `active_days_monthly`.`student_id`), `all_attendance_tasks` as (select `amt`.`attendance_id` AS `attendance_id`,`amt`.`task_id` AS `task_id` from (`attendance_main_tasks` `amt` join `tasks` `t` on((`amt`.`task_id` = `t`.`id`))) where (`t`.`is_removed` = 0) union select `aat`.`attendance_id` AS `attendance_id`,`aat`.`task_id` AS `task_id` from (`attendance_additional_tasks` `aat` join `tasks` `t` on((`aat`.`task_id` = `t`.`id`))) where (`t`.`is_removed` = 0)), `student_tasks` as (select `sl`.`student_id` AS `student_id`,count(distinct `at`.`task_id`) AS `tasks_solved_count` from (`student_lessons` `sl` join `all_attendance_tasks` `at` on((`sl`.`attendance_id` = `at`.`attendance_id`))) where (`sl`.`is_visited` = 1) group by `sl`.`student_id`) select `s`.`id` AS `studentId`,coalesce(`ada`.`active_days_json`,json_array()) AS `activeDaysLastMonth`,json_object('visited',count(distinct (case when (`sl`.`is_visited` = 1) then `sl`.`attendance_id` end)),'total',count(distinct `sl`.`attendance_id`)) AS `lessons`,json_object('learned',count(distinct (case when (`sl`.`is_visited` = 1) then `sl`.`learning_topic_id` end)),'total',coalesce(`ltt`.`total_level_topics`,0)) AS `topics`,coalesce(`st`.`tasks_solved_count`,0) AS `tasksSolvedCount` from ((((`students` `s` left join `level_topics_total` `ltt` on((`s`.`level_id` = `ltt`.`level_id`))) left join `student_lessons` `sl` on((`s`.`id` = `sl`.`student_id`))) left join `active_days_array` `ada` on((`s`.`id` = `ada`.`student_id`))) left join `student_tasks` `st` on((`s`.`id` = `st`.`student_id`))) group by `s`.`id`,`ltt`.`total_level_topics`,`ada`.`active_days_json`,`st`.`tasks_solved_count` */;
/*!50001 SET character_set_client      = @saved_cs_client */;
/*!50001 SET character_set_results     = @saved_cs_results */;
/*!50001 SET collation_connection      = @saved_col_connection */;
/*!50001 DROP VIEW IF EXISTS `student_view`*/;
/*!50001 SET @saved_cs_client          = @@character_set_client */;
/*!50001 SET @saved_cs_results         = @@character_set_results */;
/*!50001 SET @saved_col_connection     = @@collation_connection */;
/*!50001 SET character_set_client      = utf8mb4 */;
/*!50001 SET character_set_results     = utf8mb4 */;
/*!50001 SET collation_connection      = utf8mb4_unicode_ci */;
/*!50001 CREATE ALGORITHM=UNDEFINED */
/*!50013 DEFINER=`root`@`%` SQL SECURITY DEFINER */
/*!50001 VIEW `student_view` (`id`,`firstName`,`lastName`,`birthDate`,`level`,`fshrId`,`fideId`,`phone`,`email`,`joinDate`,`notes`,`paidLessons`,`isExcluded`,`balance`) AS select `s`.`id` AS `id`,`s`.`first_name` AS `first_name`,`s`.`last_name` AS `last_name`,`s`.`birth_date` AS `birth_date`,json_object('id',`lv`.`id`,'name',`lv`.`name`,'hoursRequired',`lv`.`hoursRequired`,'description',`lv`.`description`) AS `level`,`s`.`fshr_id` AS `fshr_id`,`s`.`fide_id` AS `fide_id`,`s`.`phone` AS `phone`,`s`.`email` AS `email`,`s`.`join_date` AS `joinDate`,`s`.`notes` AS `notes`,`s`.`paid_lessons` AS `paid_lessons`,`s`.`is_excluded` AS `is_excluded`,`ub`.`balance` AS `balance` from ((`students` `s` left join `level_view` `lv` on((`s`.`level_id` = `lv`.`id`))) left join `user_balance` `ub` on((`s`.`id` = `ub`.`user_id`))) order by `s`.`last_name` */;
/*!50001 SET character_set_client      = @saved_cs_client */;
/*!50001 SET character_set_results     = @saved_cs_results */;
/*!50001 SET collation_connection      = @saved_col_connection */;
/*!50001 DROP VIEW IF EXISTS `students_attended_view`*/;
/*!50001 SET @saved_cs_client          = @@character_set_client */;
/*!50001 SET @saved_cs_results         = @@character_set_results */;
/*!50001 SET @saved_col_connection     = @@collation_connection */;
/*!50001 SET character_set_client      = utf8mb4 */;
/*!50001 SET character_set_results     = utf8mb4 */;
/*!50001 SET collation_connection      = utf8mb4_unicode_ci */;
/*!50001 CREATE ALGORITHM=UNDEFINED */
/*!50013 DEFINER=`root`@`%` SQL SECURITY DEFINER */
/*!50001 VIEW `students_attended_view` (`attendanceId`,`student`,`attended`) AS select `sa`.`attendance_id` AS `attendance_id`,json_object('id',`sv`.`id`,'firstName',`sv`.`firstName`,'lastName',`sv`.`lastName`) AS `Name_exp_2`,`sa`.`attended` AS `attended` from (`students_attended` `sa` left join `student_view` `sv` on((`sa`.`student_id` = `sv`.`id`))) */;
/*!50001 SET character_set_client      = @saved_cs_client */;
/*!50001 SET character_set_results     = @saved_cs_results */;
/*!50001 SET collation_connection      = @saved_col_connection */;
/*!50001 DROP VIEW IF EXISTS `students_balance_transaction_view`*/;
/*!50001 SET @saved_cs_client          = @@character_set_client */;
/*!50001 SET @saved_cs_results         = @@character_set_results */;
/*!50001 SET @saved_col_connection     = @@collation_connection */;
/*!50001 SET character_set_client      = utf8mb4 */;
/*!50001 SET character_set_results     = utf8mb4 */;
/*!50001 SET collation_connection      = utf8mb4_unicode_ci */;
/*!50001 CREATE ALGORITHM=UNDEFINED */
/*!50013 DEFINER=`root`@`%` SQL SECURITY DEFINER */
/*!50001 VIEW `students_balance_transaction_view` AS select `sbt`.`id` AS `id`,json_object('id',`sv`.`id`,'firstName',`sv`.`firstName`,'lastName',`sv`.`lastName`) AS `student`,json_object('id',`p`.`id`,'amountValue',`p`.`amount_value`,'createdAt',`p`.`created_at`,'status',`p`.`status`) AS `payment`,`sbt`.`attendance_id` AS `attendanceId`,`sbt`.`type` AS `type`,`sbt`.`sum` AS `sum`,`sbt`.`created_at` AS `createdAt` from ((`students_balance_transaction` `sbt` left join `student_view` `sv` on((`sbt`.`student_id` = `sv`.`id`))) left join `payments` `p` on((`sbt`.`payment_id` = `p`.`id`))) */;
/*!50001 SET character_set_client      = @saved_cs_client */;
/*!50001 SET character_set_results     = @saved_cs_results */;
/*!50001 SET collation_connection      = @saved_col_connection */;
/*!50001 DROP VIEW IF EXISTS `students_group_view`*/;
/*!50001 SET @saved_cs_client          = @@character_set_client */;
/*!50001 SET @saved_cs_results         = @@character_set_results */;
/*!50001 SET @saved_col_connection     = @@collation_connection */;
/*!50001 SET character_set_client      = utf8mb4 */;
/*!50001 SET character_set_results     = utf8mb4 */;
/*!50001 SET collation_connection      = utf8mb4_unicode_ci */;
/*!50001 CREATE ALGORITHM=UNDEFINED */
/*!50013 DEFINER=`root`@`%` SQL SECURITY DEFINER */
/*!50001 VIEW `students_group_view` (`id`,`name`,`description`,`color`,`students`) AS select `sg`.`id` AS `id`,`sg`.`name` AS `name`,`sg`.`description` AS `description`,`sg`.`color` AS `color`,coalesce(json_arrayagg(json_object('id',`sv`.`id`,'firstName',`sv`.`firstName`,'lastName',`sv`.`lastName`)),json_array()) AS `students` from ((`students_groups` `sg` left join `user_groups` `ug` on((`sg`.`id` = `ug`.`students_group_id`))) left join `student_view` `sv` on((`ug`.`student_id` = `sv`.`id`))) where (`sg`.`is_deleted` = 0) group by `sg`.`id`,`sg`.`name`,`sg`.`description`,`sg`.`color` */;
/*!50001 SET character_set_client      = @saved_cs_client */;
/*!50001 SET character_set_results     = @saved_cs_results */;
/*!50001 SET collation_connection      = @saved_col_connection */;
/*!50001 DROP VIEW IF EXISTS `task_view`*/;
/*!50001 SET @saved_cs_client          = @@character_set_client */;
/*!50001 SET @saved_cs_results         = @@character_set_results */;
/*!50001 SET @saved_col_connection     = @@collation_connection */;
/*!50001 SET character_set_client      = utf8mb4 */;
/*!50001 SET character_set_results     = utf8mb4 */;
/*!50001 SET collation_connection      = utf8mb4_unicode_ci */;
/*!50001 CREATE ALGORITHM=UNDEFINED */
/*!50013 DEFINER=`root`@`%` SQL SECURITY DEFINER */
/*!50001 VIEW `task_view` AS select `t`.`id` AS `id`,`t`.`name` AS `name`,`t`.`description` AS `description`,`t`.`position` AS `position`,json_object('id',`ltv`.`id`,'name',`ltv`.`name`,'description',`ltv`.`description`,'level',`ltv`.`level`) AS `learningTopic`,json_object('id',`q`.`id`,'name',`q`.`name`,'label',`q`.`label`,'labelFor',`q`.`labelFor`,'lightColor',`q`.`lightColor`,'darkColor',`q`.`darkColor`) AS `quality` from ((`tasks` `t` left join `quality_view` `q` on((`q`.`id` = `t`.`quality_id`))) left join `learning_topic_view` `ltv` on((`ltv`.`id` = `t`.`learning_topic_id`))) where (`t`.`is_removed` = 0) */;
/*!50001 SET character_set_client      = @saved_cs_client */;
/*!50001 SET character_set_results     = @saved_cs_results */;
/*!50001 SET collation_connection      = @saved_col_connection */;
/*!50001 DROP VIEW IF EXISTS `user_payments_view`*/;
/*!50001 SET @saved_cs_client          = @@character_set_client */;
/*!50001 SET @saved_cs_results         = @@character_set_results */;
/*!50001 SET @saved_col_connection     = @@collation_connection */;
/*!50001 SET character_set_client      = utf8mb4 */;
/*!50001 SET character_set_results     = utf8mb4 */;
/*!50001 SET collation_connection      = utf8mb4_0900_ai_ci */;
/*!50001 CREATE ALGORITHM=UNDEFINED */
/*!50013 DEFINER=`root`@`localhost` SQL SECURITY DEFINER */
/*!50001 VIEW `user_payments_view` AS select json_object('id',`sv`.`id`,'firstName',`sv`.`firstName`,'lastName',`sv`.`lastName`) AS `user`,json_object('id',`p`.`id`,'amountValue',`p`.`amount_value`,'createdAt',`p`.`created_at`,'status',`p`.`status`) AS `payment` from ((`user_payments` `up` left join `student_view` `sv` on((`up`.`user_id` = `sv`.`id`))) left join `payments` `p` on((`up`.`payment_id` = `p`.`id`))) */;
/*!50001 SET character_set_client      = @saved_cs_client */;
/*!50001 SET character_set_results     = @saved_cs_results */;
/*!50001 SET collation_connection      = @saved_col_connection */;
/*!40103 SET TIME_ZONE=@OLD_TIME_ZONE */;

/*!40101 SET SQL_MODE=@OLD_SQL_MODE */;
/*!40014 SET FOREIGN_KEY_CHECKS=@OLD_FOREIGN_KEY_CHECKS */;
/*!40014 SET UNIQUE_CHECKS=@OLD_UNIQUE_CHECKS */;
/*!40101 SET CHARACTER_SET_CLIENT=@OLD_CHARACTER_SET_CLIENT */;
/*!40101 SET CHARACTER_SET_RESULTS=@OLD_CHARACTER_SET_RESULTS */;
/*!40101 SET COLLATION_CONNECTION=@OLD_COLLATION_CONNECTION */;
/*!40111 SET SQL_NOTES=@OLD_SQL_NOTES */;

