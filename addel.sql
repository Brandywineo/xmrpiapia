/*M!999999\- enable the sandbox mode */ 
-- MariaDB dump 10.19  Distrib 10.11.14-MariaDB, for debian-linux-gnu (x86_64)
--
-- Host: localhost    Database: p2pmonero
-- ------------------------------------------------------
-- Server version	10.11.14-MariaDB-0ubuntu0.24.04.1

/*!40101 SET @OLD_CHARACTER_SET_CLIENT=@@CHARACTER_SET_CLIENT */;
/*!40101 SET @OLD_CHARACTER_SET_RESULTS=@@CHARACTER_SET_RESULTS */;
/*!40101 SET @OLD_COLLATION_CONNECTION=@@COLLATION_CONNECTION */;
/*!40101 SET NAMES utf8mb4 */;
/*!40103 SET @OLD_TIME_ZONE=@@TIME_ZONE */;
/*!40103 SET TIME_ZONE='+00:00' */;
/*!40014 SET @OLD_UNIQUE_CHECKS=@@UNIQUE_CHECKS, UNIQUE_CHECKS=0 */;
/*!40014 SET @OLD_FOREIGN_KEY_CHECKS=@@FOREIGN_KEY_CHECKS, FOREIGN_KEY_CHECKS=0 */;
/*!40101 SET @OLD_SQL_MODE=@@SQL_MODE, SQL_MODE='NO_AUTO_VALUE_ON_ZERO' */;
/*!40111 SET @OLD_SQL_NOTES=@@SQL_NOTES, SQL_NOTES=0 */;

--
-- Table structure for table `admin_actions`
--

DROP TABLE IF EXISTS `admin_actions`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `admin_actions` (
  `id` bigint(20) unsigned NOT NULL AUTO_INCREMENT,
  `actor_user_id` int(11) NOT NULL,
  `action_type` varchar(64) NOT NULL,
  `target_type` varchar(32) DEFAULT NULL,
  `target_id` bigint(20) DEFAULT NULL,
  `details_json` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL CHECK (json_valid(`details_json`)),
  `created_at` datetime NOT NULL DEFAULT current_timestamp(),
  PRIMARY KEY (`id`),
  KEY `idx_admin_actions_actor_created` (`actor_user_id`,`created_at`),
  KEY `idx_admin_actions_target` (`target_type`,`target_id`),
  CONSTRAINT `fk_admin_actions_actor` FOREIGN KEY (`actor_user_id`) REFERENCES `users` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=5 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `admin_actions`
--

LOCK TABLES `admin_actions` WRITE;
/*!40000 ALTER TABLE `admin_actions` DISABLE KEYS */;
INSERT INTO `admin_actions` VALUES
(1,1,'moderator_promote','user',2,'{\"reason\":\"manual role update\"}','2026-02-22 09:47:12'),
(2,1,'user_flag_scam','user',3,'{\"note\":\"admin review\"}','2026-02-22 12:40:58'),
(3,1,'user_unflag_scam','user',3,'{\"note\":\"admin review\"}','2026-02-22 12:41:53'),
(4,1,'moderator_promote','user',3,'{\"reason\":\"manual role update\"}','2026-02-24 11:16:15');
/*!40000 ALTER TABLE `admin_actions` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `audit_log`
--

DROP TABLE IF EXISTS `audit_log`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `audit_log` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `user_id` int(11) DEFAULT NULL,
  `event` varchar(100) NOT NULL,
  `ip_address` varchar(45) DEFAULT NULL,
  `created_at` timestamp NULL DEFAULT current_timestamp(),
  PRIMARY KEY (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `audit_log`
--

LOCK TABLES `audit_log` WRITE;
/*!40000 ALTER TABLE `audit_log` DISABLE KEYS */;
/*!40000 ALTER TABLE `audit_log` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `balance_ledger`
--

DROP TABLE IF EXISTS `balance_ledger`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `balance_ledger` (
  `id` bigint(20) NOT NULL AUTO_INCREMENT,
  `user_id` int(11) NOT NULL,
  `related_type` enum('deposit','withdrawal','escrow_lock','escrow_release','fee') NOT NULL,
  `related_id` int(11) DEFAULT NULL,
  `amount` decimal(20,12) NOT NULL,
  `direction` enum('credit','debit') NOT NULL,
  `status` enum('locked','unlocked') NOT NULL DEFAULT 'locked',
  `balance_after` decimal(20,12) NOT NULL,
  `created_at` timestamp NULL DEFAULT current_timestamp(),
  PRIMARY KEY (`id`),
  KEY `user_id` (`user_id`),
  CONSTRAINT `fk_ledger_user` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=22 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `balance_ledger`
--

LOCK TABLES `balance_ledger` WRITE;
/*!40000 ALTER TABLE `balance_ledger` DISABLE KEYS */;
INSERT INTO `balance_ledger` VALUES
(1,2,'deposit',1,0.001000000000,'credit','unlocked',0.001000000000,'2026-01-26 06:57:14'),
(2,2,'deposit',2,0.001653922900,'credit','unlocked',0.002653922900,'2026-01-26 06:57:14'),
(3,1,'deposit',3,0.001000000000,'credit','unlocked',0.001000000000,'2026-01-26 07:17:05'),
(4,2,'withdrawal',1,0.000822400000,'debit','unlocked',0.001831522900,'2026-02-13 10:51:31'),
(5,2,'withdrawal',1,0.000822400000,'credit','unlocked',0.002653922900,'2026-02-14 06:43:36'),
(6,2,'escrow_lock',1,0.001200000000,'debit','locked',0.001453922900,'2026-02-22 09:55:11'),
(7,2,'escrow_release',1,0.001200000000,'debit','unlocked',0.000253922900,'2026-02-22 09:56:33'),
(8,3,'escrow_release',1,0.001200000000,'credit','unlocked',0.001200000000,'2026-02-22 09:56:33'),
(9,3,'fee',1,0.000012000000,'debit','unlocked',0.001188000000,'2026-02-22 09:56:33'),
(10,1,'fee',1,0.000012000000,'credit','unlocked',0.001012000000,'2026-02-22 09:56:33'),
(11,3,'escrow_lock',2,0.000500000000,'debit','locked',0.000688000000,'2026-02-22 10:22:19'),
(12,3,'escrow_release',2,0.000500000000,'debit','unlocked',0.000188000000,'2026-02-22 10:32:25'),
(13,4,'escrow_release',2,0.000500000000,'credit','unlocked',0.000500000000,'2026-02-22 10:32:25'),
(14,4,'fee',2,0.000005000000,'debit','unlocked',0.000495000000,'2026-02-22 10:32:25'),
(15,1,'fee',2,0.000005000000,'credit','unlocked',0.001017000000,'2026-02-22 10:32:25'),
(16,3,'escrow_lock',3,0.000500000000,'debit','locked',-0.000312000000,'2026-02-23 09:46:44'),
(17,3,'escrow_release',3,0.000500000000,'credit','unlocked',0.000188000000,'2026-02-23 09:47:23'),
(18,3,'escrow_lock',4,0.000500000000,'debit','locked',-0.000312000000,'2026-02-23 10:00:13'),
(19,3,'escrow_release',4,0.000500000000,'credit','unlocked',0.000188000000,'2026-02-23 10:00:24'),
(20,1,'deposit',4,0.001275662900,'credit','unlocked',0.002292662900,'2026-02-23 14:37:41'),
(21,4,'withdrawal',2,0.000422800000,'debit','unlocked',0.000072200000,'2026-02-23 15:22:08');
/*!40000 ALTER TABLE `balance_ledger` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `deposits`
--

DROP TABLE IF EXISTS `deposits`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `deposits` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `user_id` int(11) NOT NULL,
  `subaddress_id` int(11) DEFAULT NULL,
  `txid` varchar(100) NOT NULL,
  `amount` decimal(20,12) NOT NULL,
  `confirmations` int(11) NOT NULL DEFAULT 0,
  `credited` tinyint(1) NOT NULL DEFAULT 0,
  `height` int(11) DEFAULT NULL,
  `unlock_height` int(11) DEFAULT NULL,
  `blocks_left` int(11) NOT NULL DEFAULT 0,
  `status` enum('pending','locked','confirmed') NOT NULL DEFAULT 'pending',
  `created_at` timestamp NULL DEFAULT current_timestamp(),
  `seen_at` timestamp NULL DEFAULT current_timestamp(),
  PRIMARY KEY (`id`),
  UNIQUE KEY `txid` (`txid`),
  KEY `user_id` (`user_id`),
  KEY `fk_deposits_subaddress` (`subaddress_id`),
  CONSTRAINT `deposits_ibfk_1` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`) ON DELETE CASCADE,
  CONSTRAINT `fk_deposits_subaddress` FOREIGN KEY (`subaddress_id`) REFERENCES `subaddresses` (`id`) ON DELETE SET NULL
) ENGINE=InnoDB AUTO_INCREMENT=5 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `deposits`
--

LOCK TABLES `deposits` WRITE;
/*!40000 ALTER TABLE `deposits` DISABLE KEYS */;
INSERT INTO `deposits` VALUES
(1,2,2,'e7973df817a3f9a0f97ed4ea9d95b8551c869d6fbb9295c237df8a8198c6635d',0.001000000000,368,1,3595746,NULL,0,'confirmed','2026-01-26 06:57:14','2026-01-26 06:57:14'),
(2,2,2,'04185002ea27720ae5c1a3bc7fcd8ceb074d58f8b3df58d9b2705f65327819f2',0.001653922900,678,1,3595436,NULL,0,'confirmed','2026-01-26 06:57:14','2026-01-26 06:57:14'),
(3,1,3,'70554949b06cc50e192be4bfee85e77ffc291990d86bd97f35a9c1b762e08cc0',0.001000000000,10,1,3596118,NULL,0,'confirmed','2026-01-26 07:07:25','2026-01-26 07:07:25'),
(4,1,3,'57662d1b3c51a77025de09f71455f9f024795255ae49aaa8b65a54430f72e249',0.001275662900,10,1,3616397,NULL,0,'confirmed','2026-02-23 14:24:01','2026-02-23 14:24:01');
/*!40000 ALTER TABLE `deposits` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `listings`
--

DROP TABLE IF EXISTS `listings`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `listings` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `user_id` int(11) NOT NULL,
  `type` enum('buy','sell') NOT NULL,
  `crypto_pay` enum('btc','eth','ltc','bch','xrp','xlm','link','dot','yfi','sol','usdt') NOT NULL,
  `margin_percent` decimal(6,3) NOT NULL COMMENT 'Positive = over market, Negative = under market',
  `min_xmr` decimal(20,12) NOT NULL,
  `max_xmr` decimal(20,12) NOT NULL,
  `payment_time_limit` int(11) NOT NULL COMMENT 'Minutes before trade expires',
  `terms` text DEFAULT NULL,
  `payin_address` varchar(255) DEFAULT NULL COMMENT 'Destination address where counterparty sends crypto',
  `payin_network` varchar(32) DEFAULT NULL COMMENT 'Optional network identifier e.g. ERC20/TRC20',
  `payin_tag_memo` varchar(128) DEFAULT NULL COMMENT 'Optional destination tag/memo',
  `status` enum('active','paused','closed') DEFAULT 'active',
  `created_at` timestamp NULL DEFAULT current_timestamp(),
  PRIMARY KEY (`id`),
  KEY `idx_user` (`user_id`),
  KEY `idx_type` (`type`),
  KEY `idx_status` (`status`),
  CONSTRAINT `fk_listing_user` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=12 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `listings`
--

LOCK TABLES `listings` WRITE;
/*!40000 ALTER TABLE `listings` DISABLE KEYS */;
INSERT INTO `listings` VALUES
(3,2,'buy','xlm',1.000,1.000000000000,10.000000000000,10,'ltcdf56tffttyuhbhrdse5578ikmfdsee45f6un8n8bfe35uj',NULL,NULL,NULL,'active','2026-01-28 07:59:17'),
(4,1,'buy','btc',0.300,8.000000000000,25.000000000000,10,'btcvfdtyhjikiokny67h78ihy55fgy7u88ij',NULL,NULL,NULL,'active','2026-01-28 15:57:54'),
(6,2,'sell','dot',1.000,0.001000000000,0.002000000000,10,'linkdhshdjcjdiaiajnxjoekjdjcndjnd','0xSellerReceiveLinkAddressSample',NULL,NULL,'active','2026-01-30 05:50:27'),
(10,2,'buy','sol',1.000,1.000000000000,8.000000000000,30,'i pay quickly',NULL,NULL,NULL,'active','2026-02-22 06:40:52'),
(11,3,'sell','btc',1.000,0.000500000000,0.001188000000,30,'i release as soon as payment hits one confirmation','bcndjs7w8widj2idj9xijjeow99q9ksnnxjos99w919oxkmd','btc',NULL,'active','2026-02-22 09:59:29');
/*!40000 ALTER TABLE `listings` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `message_threads`
--

DROP TABLE IF EXISTS `message_threads`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `message_threads` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `user_a_id` int(11) NOT NULL,
  `user_b_id` int(11) NOT NULL,
  `trade_id` int(11) DEFAULT NULL,
  `last_message_id` int(11) DEFAULT NULL,
  `created_at` datetime NOT NULL DEFAULT current_timestamp(),
  `updated_at` datetime NOT NULL DEFAULT current_timestamp() ON UPDATE current_timestamp(),
  PRIMARY KEY (`id`),
  UNIQUE KEY `idx_thread_users_trade` (`user_a_id`,`user_b_id`,`trade_id`),
  KEY `fk_thread_user_b` (`user_b_id`),
  CONSTRAINT `fk_thread_user_a` FOREIGN KEY (`user_a_id`) REFERENCES `users` (`id`) ON DELETE CASCADE,
  CONSTRAINT `fk_thread_user_b` FOREIGN KEY (`user_b_id`) REFERENCES `users` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=4 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `message_threads`
--

LOCK TABLES `message_threads` WRITE;
/*!40000 ALTER TABLE `message_threads` DISABLE KEYS */;
INSERT INTO `message_threads` VALUES
(1,1,2,NULL,16,'2026-02-22 05:40:27','2026-02-23 12:04:49'),
(2,3,4,2,13,'2026-02-22 10:24:10','2026-02-22 10:42:16'),
(3,2,7,NULL,19,'2026-02-24 09:24:53','2026-02-24 09:36:17');
/*!40000 ALTER TABLE `message_threads` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `message_unlock_attempts`
--

DROP TABLE IF EXISTS `message_unlock_attempts`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `message_unlock_attempts` (
  `user_id` int(11) NOT NULL,
  `failed_count` int(11) NOT NULL DEFAULT 0,
  `locked_until` datetime DEFAULT NULL,
  `updated_at` datetime NOT NULL DEFAULT current_timestamp() ON UPDATE current_timestamp(),
  PRIMARY KEY (`user_id`),
  CONSTRAINT `fk_attempt_user` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `message_unlock_attempts`
--

LOCK TABLES `message_unlock_attempts` WRITE;
/*!40000 ALTER TABLE `message_unlock_attempts` DISABLE KEYS */;
INSERT INTO `message_unlock_attempts` VALUES
(1,0,NULL,'2026-02-23 14:37:07'),
(2,0,NULL,'2026-02-24 09:35:48'),
(3,0,NULL,'2026-02-22 10:28:07'),
(7,0,NULL,'2026-02-24 11:03:37');
/*!40000 ALTER TABLE `message_unlock_attempts` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `message_unlock_sessions`
--

DROP TABLE IF EXISTS `message_unlock_sessions`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `message_unlock_sessions` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `user_id` int(11) NOT NULL,
  `token_hash` char(64) NOT NULL,
  `recovery_hash_snapshot` varchar(255) NOT NULL,
  `expires_at` datetime NOT NULL,
  `created_at` datetime NOT NULL DEFAULT current_timestamp(),
  `revoked_at` datetime DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `idx_unlock_token` (`user_id`,`token_hash`),
  CONSTRAINT `fk_unlock_user` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=16 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `message_unlock_sessions`
--

LOCK TABLES `message_unlock_sessions` WRITE;
/*!40000 ALTER TABLE `message_unlock_sessions` DISABLE KEYS */;
INSERT INTO `message_unlock_sessions` VALUES
(1,1,'c743c549130532883adb65d5aa663fa21b75aa9586cb9cd7591074ba7e2f59e4','$2y$10$XJn4X.kOtF.LMXHQFUHiZ.whCcV4koxp8nL0Q0ycKnhvs2JDi45E6','2026-02-22 10:06:59','2026-02-22 09:36:59','2026-02-23 05:40:04'),
(2,2,'2196127c82a8abec27dac09141ee5e550db115cbecef954cf945b78a6b673800','$2y$10$weODrz407gLJyBBw3udIkePLDDAgjNASLJQVjavWtZNCdQuVdTWIK','2026-02-22 10:12:24','2026-02-22 09:42:24','2026-02-22 10:30:55'),
(3,4,'bb5f05815d16057b731a4fbdfb408f53c3a8c7a1b4845cd7c68bb5d1d057ee9b','$2y$10$iMQ5gvo7qh7dPBEwAum0Pu9jUmotkGEIOOZVOzKxTQJ4aP91llAt2','2026-02-22 10:55:07','2026-02-22 10:25:07','2026-02-23 20:24:00'),
(4,3,'599be840a1052071e367f134c4198c63c67b8dbac205bbbad5feb05a1011e88a','$2y$10$3m.uv03GdWDhvhoF0..Ry.9P9ZakhHgyvDasVr0YN5svbcG1jNyn6','2026-02-22 10:58:07','2026-02-22 10:28:07',NULL),
(5,2,'f75d2e0a52f8710915ddb9189032cb02b66c48f2ac75a94a8791dbb8557d13b3','$2y$10$weODrz407gLJyBBw3udIkePLDDAgjNASLJQVjavWtZNCdQuVdTWIK','2026-02-22 13:08:14','2026-02-22 12:38:14','2026-02-23 04:18:03'),
(6,2,'bc5858638fe21bf2d51f59b54d6fef79e7c173ee6707db5ae796d73d04a24a6f','$2y$10$weODrz407gLJyBBw3udIkePLDDAgjNASLJQVjavWtZNCdQuVdTWIK','2026-02-23 04:48:03','2026-02-23 04:18:03','2026-02-23 05:54:58'),
(7,1,'5b759c6270aa892b0f8c1620d2f3c19e0741e5a4da537ddca461db638581578a','$2y$10$XJn4X.kOtF.LMXHQFUHiZ.whCcV4koxp8nL0Q0ycKnhvs2JDi45E6','2026-02-23 06:10:04','2026-02-23 05:40:04','2026-02-23 14:37:07'),
(8,2,'5f7d9abcbaaa3f045b5dd9400feb3b86eb08eea29de8d3abbb43f10d750a92a6','$2y$10$weODrz407gLJyBBw3udIkePLDDAgjNASLJQVjavWtZNCdQuVdTWIK','2026-02-23 06:25:29','2026-02-23 05:55:29','2026-02-23 12:04:26'),
(9,2,'618a752a83df1930e3e92e0d7c01e9b1919cb8dc3d1a3b722e2dd7980bc08e4c','$2y$10$weODrz407gLJyBBw3udIkePLDDAgjNASLJQVjavWtZNCdQuVdTWIK','2026-02-23 12:34:26','2026-02-23 12:04:26','2026-02-23 12:04:42'),
(10,2,'1486e47228cd6c9496f45c2ff408742baa68c79756ea472db682f263550cee00','$2y$10$weODrz407gLJyBBw3udIkePLDDAgjNASLJQVjavWtZNCdQuVdTWIK','2026-02-23 12:34:59','2026-02-23 12:04:59','2026-02-24 08:54:33'),
(11,1,'a0db32c0ff873ffa9283303eb79fe90d493a80412828ea3a6218ab573756ff28','$2y$10$XJn4X.kOtF.LMXHQFUHiZ.whCcV4koxp8nL0Q0ycKnhvs2JDi45E6','2026-02-23 15:07:07','2026-02-23 14:37:07','2026-02-23 14:37:16'),
(12,2,'a17257dbe805bda19c9a26ffb52a78878ecbd250dc4ce087d4c59de30af0c56c','$2y$10$weODrz407gLJyBBw3udIkePLDDAgjNASLJQVjavWtZNCdQuVdTWIK','2026-02-24 09:24:33','2026-02-24 08:54:33','2026-02-24 09:35:48'),
(13,7,'e329db2bdfc22b5573b48b940ded425dd53d887c42a00699c3aafbab76fd1cc3','$2y$10$rzz2oamntbgUFy7HUs6pzuzYCHpUe6VhTG8/PlwZYOHlXGnehICNK','2026-02-24 09:55:18','2026-02-24 09:25:18','2026-02-24 11:03:37'),
(14,2,'6a5f0d41bf59af8c6ad76af71799419579cad9a8fb980443d29c3627c0922279','$2y$10$weODrz407gLJyBBw3udIkePLDDAgjNASLJQVjavWtZNCdQuVdTWIK','2026-02-24 10:05:48','2026-02-24 09:35:48',NULL),
(15,7,'52fb610aab275eb6c2a2b20ad1ed3104c9ba9a8e446e4374ced10d0ac8517e59','$2y$10$rzz2oamntbgUFy7HUs6pzuzYCHpUe6VhTG8/PlwZYOHlXGnehICNK','2026-02-24 11:33:37','2026-02-24 11:03:37',NULL);
/*!40000 ALTER TABLE `message_unlock_sessions` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `messages`
--

DROP TABLE IF EXISTS `messages`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `messages` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `thread_id` int(11) NOT NULL,
  `sender_id` int(11) NOT NULL,
  `recipient_id` int(11) NOT NULL,
  `ciphertext` mediumtext NOT NULL,
  `created_at` datetime NOT NULL DEFAULT current_timestamp(),
  PRIMARY KEY (`id`),
  KEY `idx_thread` (`thread_id`),
  KEY `fk_msg_sender` (`sender_id`),
  KEY `fk_msg_recipient` (`recipient_id`),
  CONSTRAINT `fk_msg_recipient` FOREIGN KEY (`recipient_id`) REFERENCES `users` (`id`) ON DELETE CASCADE,
  CONSTRAINT `fk_msg_sender` FOREIGN KEY (`sender_id`) REFERENCES `users` (`id`) ON DELETE CASCADE,
  CONSTRAINT `fk_msg_thread` FOREIGN KEY (`thread_id`) REFERENCES `message_threads` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=20 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `messages`
--

LOCK TABLES `messages` WRITE;
/*!40000 ALTER TABLE `messages` DISABLE KEYS */;
INSERT INTO `messages` VALUES
(1,1,1,2,'-----BEGIN PGP MESSAGE-----\n\nhF4D8o/2bl9T7dUSAQdA7jc5TepgDZrbRPGONaMokfr17bqxw1OuNX9zg30zW0gw\nSE8cuSXxnC+Ai2KbB9M9fYPOdQO8NUYTodyiXQP3fzOiROL6XmLTB5nEkgwjNNMK\nhF4Do0hHuU6CToYSAQdAM5m34J0mUqRwYmvcH7ElezIZdIs8IJtd+5cSz+UzEBUw\nE8djoYfGXKabPYISrBHGaGNeiCFpsw4xiVEtQ9EACeE2gUKwL55hiIq7sbxdOSQX\n1EoBCQIQwA6+Scgrzvc/6jQqhHccxhyOg+eF/9rH4lTauTEYPaSGGoJv45vIjjG1\nPrfXzbtldNlcIxy04F3/2q0CR/QQs4rI2j/D+A==\n=qiH1\n-----END PGP MESSAGE-----\n','2026-02-22 09:37:11'),
(2,1,2,1,'-----BEGIN PGP MESSAGE-----\n\nhF4Do0hHuU6CToYSAQdABNfeBEmjA7FSj79zR0og8vWwjhm5J+XqlRLB9jUrUmkw\neyixdQA/4paXBlAMcdbuWmxa3F8e+ra/LdmKe8ES8J+Wug4OKBJyEOQ13oZDUBXP\nhF4D8o/2bl9T7dUSAQdAx00KEDjRFBeJz8tgrRJbT78wMaogPBn6WMi8P6jlLEcw\nAU49C8IGb+51D5wgXugGD8rrThIvqWqVOGojQxuQEdxqKjX5ouVmumJ/UlITTEY9\n1GQBCQIQdv2i2MJqGcplSFISXfXLzVb36FYgaJ+soOf5hCbNzoJlOqc0SZWzHEcO\nHUTNmebUUIyoq6DepcXzsjwBxwg8D+8kc64JvhjvmYEYSCzAR1tuT7roIEoGzcI7\nB4bjhkOm\n=fpJg\n-----END PGP MESSAGE-----\n','2026-02-22 09:43:00'),
(3,1,1,2,'-----BEGIN PGP MESSAGE-----\n\nhF4D8o/2bl9T7dUSAQdAieaEWeas7TCwzEdbwrNjrvKud2r2kSmpcdFKFuMvKkQw\nZBT1KOdCKcO0BDBVLAJeW1H2qPBJe/YcvOqJJwEMQ0BUTHHLCWze17iBpqDWw45r\nhF4Do0hHuU6CToYSAQdABlX21DnlqiCwj76PH7LhHHt/O/0PJZae1L7vqmhjAy0w\nb/ko6sW9vomLoaS0l6E+jvHf2xkzxnGLRwafoGrlLCDcb9ZemNBrBx6FZbjZI7ZB\n1FwBCQIQfLTperXnuUhkt1a8XRa1qpEwiYW8yn4byfaIseE/rwqwhe085zdtVpBX\nPCr6Qbtsl8Bzh0kYnut5Ai4xQMqM/AwRtC4fY9HP0meFGgbdXv2wsS9C2ehu3g==\n=Dfpp\n-----END PGP MESSAGE-----\n','2026-02-22 09:43:55'),
(4,1,2,1,'-----BEGIN PGP MESSAGE-----\n\nhF4Do0hHuU6CToYSAQdARSE4QWAgXqHid5j07CJc7Rbd01YzwWFeGl90s4owDgMw\nIi+nf8+8nk8zS5JUC/Hwjh4xA1lgZ7dV5uggEcgASZuloAqbpVmifonVJGvX94tA\nhF4D8o/2bl9T7dUSAQdA/wHSSFiidFmNAQW4Ky98a6dg6uMd2kEfygEXjcCFzG4w\ndlh7WZ+PULBccY1vIviTFIxkVBeVAq1JlzYnWksX9yP1nYDUnWi69gXAjtQutilC\n1E8BCQIQShHQScxhrYpRFpEHQ31uOpW+tr14InR4+n+mUxi8WZK2vP3rq/izajxf\nWJp3kTLAJ3HvJ0vXwarSwX8+EGwF1v1IpylbUXQpu+gr\n=Pqnd\n-----END PGP MESSAGE-----\n','2026-02-22 09:45:40'),
(5,1,1,2,'-----BEGIN PGP MESSAGE-----\n\nhF4D8o/2bl9T7dUSAQdAsTETIdXsDsSJhfycOkv4gqTbhUrEOmFuLe/mFybYYWAw\ns9Z1Q+g21WvbqJMxHVSPlT11PEt9Z4YQTx7db8R7F/C5VN+SwAdtL953FbJMdLNC\nhF4Do0hHuU6CToYSAQdAzOAceXa8o6t15TEwDUgOsJ8RtG2z5iUhpj2jSNfu6xAw\nqQ0lv43z7NYQmCrXm1RnBfknXIaVQ/k+ptxm+zh9qXioCzGByppBYlP8kanI+6qk\n1H0BCQIQWnC4zkzesJ4OSU4YuN5zQAZDey21ogXbBpa/Gv4G+sUyN7XQ9cMsKRS2\nJLrC8DBYmEq1Wm91fP6NgeNd/EFcoHCvqIYxwRqAk8auBWG7gf5WPAdG9wj0IYZX\nJhmVvtemD6tQmOHaepuAFXX49cPVSyEIQOWp+UkAww==\n=zBsD\n-----END PGP MESSAGE-----\n','2026-02-22 09:48:17'),
(6,1,2,1,'-----BEGIN PGP MESSAGE-----\n\nhF4Do0hHuU6CToYSAQdAKB1eHmkgA/gY2WUhRIfjmXHZTAVQrhyLGH+ikUXJnBkw\nExJfq5nNQG0Og96FTNvZtqKUeVnJl/QKkMMOxhvMGiHZ2d49C1ejKasVLdWKWTcF\nhF4D8o/2bl9T7dUSAQdArYWEqVkv3UBI+5U3rRxTV73ptY8Qr0Z4LAl484NGDx8w\nvWQQBEYPdAKew12uPxfdwFzIERx9gFD9nLmMJsetp7CUh2zRyq07OS3VZt2UPr5J\n1HUBCQIQrL0a37LmIUESi104FQRTqzR++T4Ii1RDHpDnVHrktUziqx8al5cnD1G6\nUoedwtmErs4VJom8frhKZRY+dC8F5Aamah7igs29xzHrooz0g64q+qXXKPWb8spo\nYRhl2wCdzrwjscrbnLGMpYpQ7UxHHuw=\n=TMqM\n-----END PGP MESSAGE-----\n','2026-02-22 09:49:50'),
(7,1,1,2,'-----BEGIN PGP MESSAGE-----\n\nhF4D8o/2bl9T7dUSAQdAQvd+LUBQf6riEttM+2KDqH/8xENLTmEpFgfMWJ0b5ygw\nWS77jfGrPaYF7XOy/cX91Imn7ijth6PsrMtE+dIp2DC6RZS+L8D0TatkPealfBEx\nhF4Do0hHuU6CToYSAQdA58MAKyb2ZVoKpmnI1uXr1QX2h8WdqSw9NXvLBmeZjX8w\nXzWcb4wvhR+nP9VquRszGjvYtJCocs3H9kd80H7j1uEoFKtNS+alTyLIH4FdSf0B\n1GsBCQIQ7gXCzqMCpBVaB4gKqC+66S8zHG1xogi+ducmMtLWq779HlVLogxVN0v6\n23q7anf3NtxEKrTknBnoCgryXJYrENC/JTRlF4UALTcMERmpBmhHNvUcuknkApeD\nATG5+ENotMymxQ6t6w==\n=ENlm\n-----END PGP MESSAGE-----\n','2026-02-22 09:52:28'),
(8,2,4,3,'-----BEGIN PGP MESSAGE-----\n\nhF4DEEWWTfKjH1wSAQdAcLR/xx3uCYBJBdHUqsl5O0N0QWyZUwIgUvjIxx63tC4w\nQmUKMUBQE+NNF4w9hYSX7ihngHn5l7BnkH0fGu/++8eH1bl+639Hs0N0J+tM0Pu6\nhF4D+LlrjI5fKuASAQdA8U9P5iztBnA3M6TtVbcoW6B7F8S4ltXa9EelAKtOh3ow\ndOtsQwtaAQhkC055zPiEGUx+/rGo5XJkaNk4fd2C+tUYt0nDI6SSDtj6yVpi41R5\nhF4Do0hHuU6CToYSAQdAJMV91WxwxQpG4DGpFHTuxw6u+iTzx6cGCiuyNKxIZmUw\nD1tRXLSPl77/xuGmJOvw4DDEnMbwQIg+LJNIqTigQGTNkVy4bSlmVJhOY9w4+BPY\n1EkBCQIQFWBh8aZPDOmEJx0nFAswONV1HbbEE17OyuLQahP5CeBpaHGu0jKFAMWY\n5QkGSiAYnry3JBwwXxF2rL+qU2tc8O4KpT+/\n=KkVI\n-----END PGP MESSAGE-----\n','2026-02-22 10:27:47'),
(9,2,3,4,'-----BEGIN PGP MESSAGE-----\n\nhF4D+LlrjI5fKuASAQdAN2r73axK2807zu3Q5BsokyKrp1ePH/HiM3IujK6oXBow\nO6UamX1GaH4DI+iWg+JbRyKMU8SNde5ZBjE5yBE0Mi1yo3D36wSFA3h0DtCrAIkd\nhF4DEEWWTfKjH1wSAQdAk9RtRONaF4KAyjkIn1nvhTA473eX+9FpIGoizv2KI1kw\nHDUkDFiMeb3Wxn/CodO2oVXERyw73qyFhBoPOpDjqtD+LBzs68v6VAAspcCb6WfC\nhF4Do0hHuU6CToYSAQdAQNZG0VUqfZpzDReKf80K3lyMiOdn5VOqt+T2S78r0kMw\n37jJnfDGyRQza0MHlzwtow8O8FNfYFkEBNzAEujwaVaHudSmoHYj9a7lAKKCRzeY\n1FoBCQIQaq8wX8zlDjyu2zqTD9Jmu5jUR0qift8/XOGRnI63PjoNPzqcJoV8psEq\n7ydaaea2bCxNyPD/iM2J7tWjAB5cMyXzKsp5oihYvBQqqumuKIxQpxvVDm0=\n=iX7k\n-----END PGP MESSAGE-----\n','2026-02-22 10:28:36'),
(10,2,4,3,'-----BEGIN PGP MESSAGE-----\n\nhF4DEEWWTfKjH1wSAQdAEj7+65o6khXL37+1lvSWc+BqFw8ryX7b5lomqd0N+1sw\n08EQYj4fzxWK7qT5u2cZF43xcU7o9xnr38ljZKCr03MoILPHfBWZEVo2XeMNt6mK\nhF4D+LlrjI5fKuASAQdAvs8/E6CfDMZXwG/EeRfbEUP+fSrKlcVRNNiwjpsxkU4w\nnmviMlBkaZqr/iorfnZmixsicV0onFttj9V3kmJmEVQ68OdlOJKskhYXRQPzv9c5\nhF4Do0hHuU6CToYSAQdAxR3BopUThpD83Isf1dlmX5Wsus14Ec+vqbOdOSDUeysw\nkCteBs9/i22HodUvFGbNf5HgErx2+pczVb0IKT4TVSkwCYWTjZLXK8Tv+SWM2cFu\n1EsBCQIQHPh2cjq/WH/yjaMg+uHj9j2o5dadZ7XZKryk1RS4y2LLMaNzgsCNhlLZ\nHDwwL8QWawzCRKzTKWoe4V/BdznNF+VVFaKUTgo=\n=nHRY\n-----END PGP MESSAGE-----\n','2026-02-22 10:28:49'),
(11,2,3,4,'-----BEGIN PGP MESSAGE-----\n\nhF4D+LlrjI5fKuASAQdABq0ljur63E1fKEN3k88sGsF+UuFqsNo/RAjN6XP0ZQUw\nsXlQc4qwRSI8VYXRdaPUszNCeUPUt281SQB6xdrq7tPXTjT4RLcG3wxfoqs8StM1\nhF4DEEWWTfKjH1wSAQdAertBMeI/vlXbkvX4OGZxs9giVE2Ye0LyTT71lChTSl0w\nbUJ0fFC7Al9VJaQhFHwCnzoUmQ01ZDLAPj5wJmkb0lWxEKQhOLR1Sm1SV4SaicLO\nhF4Do0hHuU6CToYSAQdA87ZVgM9DxVI4KN7dTfh1QLO0XOKRgUWH34ky9nR30Sww\n26l//NLo48BLWiUqj87Qk+RWXPlw2e4n8rI7rkS8IeP30U/rR8Yf1Ap/bY2YmV47\n1HUBCQIQJghah2fNjHRSSDr82v/bxWlJAv2qNB01Kih3M/Cmx3h14dN1i9yxMz/5\n4MLZsp70Aa9nSpLhHQr0MEb2tP/IUCUGV0cPbjQYNl1ox+HYxBOe+tBOfiWwR+N8\nHNadPvywIgz1uMhRSd2Wso4nVxQDGaw=\n=uqno\n-----END PGP MESSAGE-----\n','2026-02-22 10:29:11'),
(12,2,4,3,'-----BEGIN PGP MESSAGE-----\n\nhF4DEEWWTfKjH1wSAQdAXLhhztaXOkWEy8pcbXwqheo+Y6H/ogalCFwqcZoeZBEw\nhfSZ9lu6Ba/PIg9PML/fjx7Tan99obPGaAWjHHbDojBZXbHR2Oht3flSR+jK5iee\nhF4D+LlrjI5fKuASAQdAJOxBEENlepRT/R5fdfLMOl8J46olQs3qBYjXTHkFx3gw\nUTnHwBhFyGszI5YshosBs6VA6Ugw1arSL0pUvGlDz/eYXhLhWfdyHnsvwVqOOy+D\nhF4Do0hHuU6CToYSAQdA5Xqxv9HOXeUM71O0q+C83yZLWki8mTI6Ci9de43XjQ4w\nqDzv8PYow2aGKBTjQSK1eo5M4bTMARAd2WtlB+Ll13V0D7qUIBSMSImHH7MRxR4B\n1E0BCQIQi5rY8UxXYQD7F4shVxxmazDnRU32G8IPDftWAFGwWOjRjHPFpvhF5rW1\ng+suWKsdY2uNam2nZpQ3crMOtKaKyJeqywSNjzUwhA==\n=Uy69\n-----END PGP MESSAGE-----\n','2026-02-22 10:33:57'),
(13,2,4,3,'-----BEGIN PGP MESSAGE-----\n\nhF4DEEWWTfKjH1wSAQdABHeKurwTurJFCKcBaM9rVjYhZMlY+4l4XnnziWuvNysw\nTEh9ltMnalam1T9AvRbJ/kKQNSM8VdBzOsq9gW8akp/5P1b/T6Aauc3tdf5AjoUG\nhF4D+LlrjI5fKuASAQdA4o3bAp2cSNqic10iEzlBVTW/UiR4gyuKozT02dKrUm8w\nEG/GHMfvk3gNAt0TqwFtTsWh6e3uEGqLGyKo6R602+j8xxmmXoYZIGGYy11+VLcE\nhF4Do0hHuU6CToYSAQdAjXGozaHQEiMHLko7438M5fiyFq4aQVbDR0wqY5PPKl4w\n/ElNjGJnkJYEJTa6w5eO5HhY4rTRwmePjqfv14BwNkOxW4ff7oj3dGqCftiEyAaq\n1FwBCQIQ4G9etCV0OBBpUcXLy08SkuxOqk0QsYnv6a+GOIV7TXmoBKctFWTwIipy\nxsVAu8uFbFJgcj33ogl+NPo+g50ZiSvwYIHlcyjuEdyZIHKtYdn+tIej0GbcJA==\n=l7y3\n-----END PGP MESSAGE-----\n','2026-02-22 10:42:16'),
(14,1,1,2,'-----BEGIN PGP MESSAGE-----\n\nhF4D8o/2bl9T7dUSAQdAmpx9mgsETz7w7APzZ9ipFSvIZjk5Q0HSjEevLsKbPCow\nZP5dz/p8Zk4brO82uO0xKr4udlCHpzXGOgMR9bI2PaWr5Lg4Hc1+kZIdCqO3VCtv\nhF4Do0hHuU6CToYSAQdAS4oPRa8YL6qD1Bf4AFRtKs63cdGt+HOJclxauGwcB28w\neQBdcvmJZD/ohy4fioSC8YONymOhTqy/d/YuWsoZfkgqv4tEMgHXBklL/yTxPe1/\n1FcBCQIQmmilb4YNcMQ3cn92lVGMq/IpObzt5VEeaj/X/3MOrVmCSjpo9oUqTnNw\n9gBrPhxvXukMvuW3YEHExdZV2gUpbQXGkGmmcQYFaMt0ZSwttHcfWPs=\n=ozyw\n-----END PGP MESSAGE-----\n','2026-02-23 05:54:19'),
(15,1,2,1,'-----BEGIN PGP MESSAGE-----\n\nhF4Do0hHuU6CToYSAQdAI2hmwQRYT4FplcBK36KzDMB0pOPzsb8r0MEnuDnEHQMw\nBYEIIvfhH/B9H05qcbBAqMNDKiwwdcwH+bDuuHr84Rcd+WZNxa2qkJhsy2UK0s4G\nhF4D8o/2bl9T7dUSAQdAZxXvgMmob/MiIzKnOkfOwNhWhU1R7Xi7CpGdYCD2iVsw\nYlQB1e/Y1dqBQ30+ogHNOwdO0MQ49cTBPDyob4Z5Gaml6LHvf7QvS/KySWFvu47F\n1EkBCQIQ+k40C1usqCKGpg++j7EuUI8+i3IH7oyYZpop9I7VynE3ByNz7KXpAl7W\no2emyn/SRcC2TAGRLQTz/JqMl8710iRP3X14\n=JMuo\n-----END PGP MESSAGE-----\n','2026-02-23 05:55:54'),
(16,1,2,1,'-----BEGIN PGP MESSAGE-----\n\nhF4Do0hHuU6CToYSAQdAN2fXGQJD7FDBK4WeIlIb1KjYb01RlNnTF1U3orYXngEw\nKc46otJM/+gIGmuslOmvhyAJ1KbD3mvxM1b/9kT+7oq57d1hrAOdza2F0T5VwzWA\nhF4D8o/2bl9T7dUSAQdAZFQ5sh15/skEJSMTSkMglcucABYwtx43cTQsiwizzz8w\nT2A5S7CIg7WMJ5fWEV3BqRhPkmFHhFyVhTLVnLAAQejPO2DGfW/2dYGH7guNN7sv\n1EkBCQIQNdQcXrPA59nMCnsMOaUMvOs/CqD1eutoOmWF0KfS0uDAOP5fmbsbSy8l\nH+ZtDc4NKxJwsp048EqSTVXod+YXHuJoNM9A\n=MOYr\n-----END PGP MESSAGE-----\n','2026-02-23 12:04:49'),
(17,3,7,2,'-----BEGIN PGP MESSAGE-----\n\nhF4DAcocLPLgESYSAQdAYRNgAeoK0oXdOCKJoOy3ZJh9YAeTUvoK/LLS0ZHQHBgw\naJL9+Syv5XPGPVs+UpLyXAL42DuEn9XIxpekfdfUXxc3cY+EFEXLNfjFAs7jHWyK\nhF4Do0hHuU6CToYSAQdAtTxV4iDD4JxXwdbq/ix6Wi3kTbwK7iwiURrEM+1r6wAw\nDH64AybIi3X/GHCs1ErSAv8O4qw2ihZSsaoqo+7+54OIJiXU6TbdbjYcxngQhcQT\n1GwBCQIQBYBHjBnmqe8M17GG20/8EydDe6RFbAl4AX0o9A/v9WCv2PTfRWsqsT5b\nreo67drvrXbk4J4eepR6nRO0G+RUq/nowpW+PkyUAuRwlLyPLAVadeeAXDeoqsuX\np5qh4xTPhGPSKVyf5DU=\n=PdKD\n-----END PGP MESSAGE-----\n','2026-02-24 09:25:14'),
(18,3,2,7,'-----BEGIN PGP MESSAGE-----\n\nhF4Do0hHuU6CToYSAQdAcWhuBMRw2iAO4uLDdGYmPLIlpwuIVGpGYG+CFlkXmyMw\nOcCFNVohFTjtzkxpdxo6TX1f+gclUeG6KbnXQCkX19S+Q6vUCVAhC2zZGY3rjuXB\nhF4DAcocLPLgESYSAQdA0yLPuZ1xq/MLdSe4K+ZcODM5Bvn0r663OMyeiCFCN1ww\nTR/Of8O40Z/4ea5aoghhPsEK8AT03jA6ZSiJtvAyHYs6Gq3jDCrdYAtE5SXQQimM\n1GABCQIQeQxEMF8TQrzkMBw3JkAbnnxY5/UxaAJQcMTmOwl1va+Y4eglJtgomxzn\n8ulsPoFYMhidO7ZyVCyw+6xlrHYbHakWxjmA7MglOBEPv3sMi3U8opWIrYssH5tT\nvbU=\n=TnC5\n-----END PGP MESSAGE-----\n','2026-02-24 09:36:05'),
(19,3,2,7,'-----BEGIN PGP MESSAGE-----\n\nhF4Do0hHuU6CToYSAQdAgtL5xmQkcYWsOoSYPE3dXX3s9EVp5pQisY1YeGEQWAAw\n+kcuNaZjQqXG7ZybYUB8KSkU1nppaRnl+fgBTBIVlsJ2MOOUmFiMMSuYSTycGupZ\nhF4DAcocLPLgESYSAQdAytaoa59eMrhhu3Mx3411hcV8rdkkK1x+CGFWE4NonhAw\nJasgYWG57ibjZm86ZDJB2AjTCNRM+WfXNREsUZ97dRoT0L8ybCpKwHTd6p2wLLLc\n1GYBCQIQztlaSo277yOq7ANNjfUsPCN9quIcx5n9vyoaquZLS7WM7HwRKKj08bik\nCzUozmuOeYccSTa7sdXnFnAuqwwsphS2wFbwbzddvT6PW576tZc38irXOkUFfbQP\nRPHgLH3iAIU=\n=YXOB\n-----END PGP MESSAGE-----\n','2026-02-24 09:36:17');
/*!40000 ALTER TABLE `messages` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `notifications`
--

DROP TABLE IF EXISTS `notifications`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `notifications` (
  `id` bigint(20) unsigned NOT NULL AUTO_INCREMENT,
  `user_id` int(11) NOT NULL,
  `type` varchar(64) NOT NULL,
  `title` varchar(160) NOT NULL,
  `body` text NOT NULL,
  `entity_type` varchar(32) DEFAULT NULL,
  `entity_id` bigint(20) DEFAULT NULL,
  `data_json` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL CHECK (json_valid(`data_json`)),
  `is_read` tinyint(1) NOT NULL DEFAULT 0,
  `read_at` datetime DEFAULT NULL,
  `dedupe_key` varchar(128) DEFAULT NULL,
  `created_at` datetime NOT NULL DEFAULT current_timestamp(),
  `updated_at` datetime NOT NULL DEFAULT current_timestamp() ON UPDATE current_timestamp(),
  PRIMARY KEY (`id`),
  UNIQUE KEY `uniq_notifications_dedupe` (`dedupe_key`),
  KEY `idx_notifications_user_created` (`user_id`,`created_at`),
  KEY `idx_notifications_user_read` (`user_id`,`is_read`),
  CONSTRAINT `fk_notifications_user` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=40 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `notifications`
--

LOCK TABLES `notifications` WRITE;
/*!40000 ALTER TABLE `notifications` DISABLE KEYS */;
INSERT INTO `notifications` VALUES
(1,2,'withdrawal_pending','Withdrawal request created','Your withdrawal request has been queued for broadcast.','withdrawal',1,NULL,1,'2026-02-13 12:12:38',NULL,'2026-02-13 10:51:31','2026-02-13 12:12:38'),
(2,2,'withdrawal_failed','Withdrawal failed','Withdrawal could not be broadcast. Reserved balance has been restored.','withdrawal',1,NULL,1,'2026-02-14 06:44:32',NULL,'2026-02-14 06:43:36','2026-02-14 06:44:32'),
(8,2,'message_new','New secure message','You have a new secure message from Habibi.','message_thread',1,NULL,1,'2026-02-22 10:46:06',NULL,'2026-02-22 09:37:11','2026-02-22 10:46:06'),
(9,1,'message_new','New secure message','You have a new secure message from anonwan.','message_thread',1,NULL,1,'2026-02-23 05:41:02',NULL,'2026-02-22 09:43:00','2026-02-23 05:41:02'),
(10,2,'message_new','New secure message','You have a new secure message from Habibi.','message_thread',1,NULL,1,'2026-02-22 10:46:06',NULL,'2026-02-22 09:43:55','2026-02-22 10:46:06'),
(11,1,'message_new','New secure message','You have a new secure message from anonwan.','message_thread',1,NULL,1,'2026-02-23 05:40:50',NULL,'2026-02-22 09:45:40','2026-02-23 05:40:50'),
(12,2,'message_new','New secure message','You have a new secure message from Habibi.','message_thread',1,NULL,1,'2026-02-22 10:46:06',NULL,'2026-02-22 09:48:17','2026-02-22 10:46:06'),
(13,1,'message_new','New secure message','You have a new secure message from anonwan.','message_thread',1,NULL,1,'2026-02-23 05:38:44',NULL,'2026-02-22 09:49:50','2026-02-23 05:38:44'),
(14,2,'message_new','New secure message','You have a new secure message from Habibi.','message_thread',1,NULL,1,'2026-02-22 10:46:06',NULL,'2026-02-22 09:52:28','2026-02-22 10:46:06'),
(15,2,'trade_paid','Trade marked as paid','Trade #1 was marked paid by buyer. Seller can now release escrow.','trade',1,NULL,1,'2026-02-22 10:46:06',NULL,'2026-02-22 09:56:18','2026-02-22 10:46:06'),
(16,3,'trade_released','Escrow released','Trade #1 escrow was released by seller. Please submit your review.','trade',1,NULL,1,'2026-02-22 10:39:14',NULL,'2026-02-22 09:56:33','2026-02-22 10:39:14'),
(17,3,'trade_paid','Trade marked as paid','Trade #2 was marked paid by buyer. Seller can now release escrow.','trade',2,NULL,1,'2026-02-22 10:39:14',NULL,'2026-02-22 10:23:20','2026-02-22 10:39:14'),
(18,4,'trade_disputed','Trade dispute opened','Trade #2 has been disputed and is awaiting moderator review.','trade',2,NULL,1,'2026-02-22 10:34:40',NULL,'2026-02-22 10:23:49','2026-02-22 10:34:40'),
(19,2,'trade_dispute_queue','New dispute requires review','Trade #2 was disputed. Open dispute queue to review.','trade',2,NULL,1,'2026-02-23 13:55:37',NULL,'2026-02-22 10:23:49','2026-02-23 13:55:37'),
(20,1,'trade_dispute_queue','New dispute requires review','Trade #2 was disputed. Open dispute queue to review.','trade',2,NULL,1,'2026-02-23 05:41:17',NULL,'2026-02-22 10:23:49','2026-02-23 05:41:17'),
(21,3,'message_new','New secure message','You have a new secure message from Danie.','message_thread',2,NULL,1,'2026-02-22 10:39:14',NULL,'2026-02-22 10:27:47','2026-02-22 10:39:14'),
(22,4,'message_new','New secure message','You have a new secure message from sawiti.','message_thread',2,NULL,1,'2026-02-22 10:34:40',NULL,'2026-02-22 10:28:36','2026-02-22 10:34:40'),
(23,3,'message_new','New secure message','You have a new secure message from Danie.','message_thread',2,NULL,1,'2026-02-22 10:39:14',NULL,'2026-02-22 10:28:49','2026-02-22 10:39:14'),
(24,4,'message_new','New secure message','You have a new secure message from sawiti.','message_thread',2,NULL,1,'2026-02-22 10:34:40',NULL,'2026-02-22 10:29:11','2026-02-22 10:34:40'),
(25,4,'trade_dispute_resolved','Dispute resolved','Trade #2 dispute was resolved in favor of buyer.','trade',2,NULL,1,'2026-02-22 10:34:40',NULL,'2026-02-22 10:32:25','2026-02-22 10:34:40'),
(26,3,'trade_dispute_resolved','Dispute resolved','Trade #2 dispute was resolved in favor of buyer.','trade',2,NULL,1,'2026-02-22 10:39:14',NULL,'2026-02-22 10:32:25','2026-02-22 10:39:14'),
(27,3,'message_new','New secure message','You have a new secure message from Danie.','message_thread',2,NULL,1,'2026-02-22 10:39:14',NULL,'2026-02-22 10:33:57','2026-02-22 10:39:14'),
(28,3,'message_new','New secure message','You have a new secure message from Danie.','message_thread',2,NULL,0,NULL,NULL,'2026-02-22 10:42:16','2026-02-22 10:42:16'),
(29,2,'message_new','New secure message','You have a new secure message from Habibi.','message_thread',1,NULL,1,'2026-02-23 05:54:58',NULL,'2026-02-23 05:54:19','2026-02-23 05:54:58'),
(30,1,'message_new','New secure message','You have a new secure message from anonwan.','message_thread',1,NULL,1,'2026-02-23 08:05:48',NULL,'2026-02-23 05:55:54','2026-02-23 08:05:48'),
(31,3,'trade_cancelled','Trade cancelled','Trade #3 was cancelled before payment confirmation.','trade',3,NULL,0,NULL,NULL,'2026-02-23 09:47:23','2026-02-23 09:47:23'),
(32,3,'trade_cancelled','Trade cancelled','Trade #4 was cancelled before payment confirmation.','trade',4,NULL,0,NULL,NULL,'2026-02-23 10:00:24','2026-02-23 10:00:24'),
(33,1,'message_new','New secure message','You have a new secure message from anonwan.','message_thread',1,NULL,1,'2026-02-23 14:29:55',NULL,'2026-02-23 12:04:49','2026-02-23 14:29:55'),
(34,4,'withdrawal_pending','Withdrawal request created','Your withdrawal request has been queued for broadcast.','withdrawal',2,NULL,1,'2026-02-23 18:15:34',NULL,'2026-02-23 15:22:08','2026-02-23 18:15:34'),
(35,4,'withdrawal_broadcasted','Withdrawal broadcasted','Your withdrawal was broadcast to the Monero network.','withdrawal',2,NULL,1,'2026-02-23 16:01:22',NULL,'2026-02-23 15:22:17','2026-02-23 16:01:22'),
(36,4,'withdrawal_confirmed','Withdrawal confirmed','Your withdrawal is confirmed on-chain.','withdrawal',2,NULL,1,'2026-02-23 15:31:08',NULL,'2026-02-23 15:23:27','2026-02-23 15:31:08'),
(37,2,'message_new','New secure message','You have a new secure message from alisto.','message_thread',3,NULL,1,'2026-02-24 09:55:06',NULL,'2026-02-24 09:25:14','2026-02-24 09:55:06'),
(38,7,'message_new','New secure message','You have a new secure message from anonwan.','message_thread',3,NULL,1,'2026-02-24 11:05:11',NULL,'2026-02-24 09:36:05','2026-02-24 11:05:11'),
(39,7,'message_new','New secure message','You have a new secure message from anonwan.','message_thread',3,NULL,1,'2026-02-24 11:05:06',NULL,'2026-02-24 09:36:17','2026-02-24 11:05:06');
/*!40000 ALTER TABLE `notifications` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `reviews`
--

DROP TABLE IF EXISTS `reviews`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `reviews` (
  `id` bigint(20) NOT NULL AUTO_INCREMENT,
  `trade_id` bigint(20) NOT NULL,
  `reviewer_id` int(11) NOT NULL,
  `reviewee_id` int(11) NOT NULL,
  `rating` tinyint(4) NOT NULL,
  `comment` text DEFAULT NULL,
  `created_at` timestamp NULL DEFAULT current_timestamp(),
  PRIMARY KEY (`id`),
  UNIQUE KEY `uniq_trade_reviewer` (`trade_id`,`reviewer_id`),
  KEY `idx_reviewee_created` (`reviewee_id`,`created_at`),
  KEY `fk_reviews_reviewer` (`reviewer_id`),
  CONSTRAINT `fk_reviews_reviewee` FOREIGN KEY (`reviewee_id`) REFERENCES `users` (`id`) ON DELETE CASCADE,
  CONSTRAINT `fk_reviews_reviewer` FOREIGN KEY (`reviewer_id`) REFERENCES `users` (`id`) ON DELETE CASCADE,
  CONSTRAINT `fk_reviews_trade` FOREIGN KEY (`trade_id`) REFERENCES `trades` (`id`) ON DELETE CASCADE,
  CONSTRAINT `chk_reviews_no_self` CHECK (`reviewer_id` <> `reviewee_id`),
  CONSTRAINT `chk_reviews_rating` CHECK (`rating` between 1 and 5)
) ENGINE=InnoDB AUTO_INCREMENT=5 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `reviews`
--

LOCK TABLES `reviews` WRITE;
/*!40000 ALTER TABLE `reviews` DISABLE KEYS */;
INSERT INTO `reviews` VALUES
(1,1,2,3,5,'fast','2026-02-22 09:56:59'),
(2,1,3,2,5,'nice','2026-02-22 09:57:11'),
(3,2,3,4,4,'okay','2026-02-22 10:33:10'),
(4,2,4,3,3,'paranoidfu','2026-02-22 10:36:09');
/*!40000 ALTER TABLE `reviews` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `sessions`
--

DROP TABLE IF EXISTS `sessions`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `sessions` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `user_id` int(11) NOT NULL,
  `session_token` char(64) NOT NULL,
  `expires_at` datetime NOT NULL,
  `created_at` timestamp NULL DEFAULT current_timestamp(),
  PRIMARY KEY (`id`),
  UNIQUE KEY `session_token` (`session_token`),
  KEY `user_id` (`user_id`),
  CONSTRAINT `sessions_ibfk_1` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `sessions`
--

LOCK TABLES `sessions` WRITE;
/*!40000 ALTER TABLE `sessions` DISABLE KEYS */;
/*!40000 ALTER TABLE `sessions` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `staff_role_events`
--

DROP TABLE IF EXISTS `staff_role_events`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `staff_role_events` (
  `id` bigint(20) unsigned NOT NULL AUTO_INCREMENT,
  `target_user_id` int(11) NOT NULL,
  `old_role` enum('admin','moderator','none') NOT NULL DEFAULT 'none',
  `new_role` enum('admin','moderator','none') NOT NULL,
  `changed_by_user_id` int(11) NOT NULL,
  `reason_text` text DEFAULT NULL,
  `created_at` datetime NOT NULL DEFAULT current_timestamp(),
  PRIMARY KEY (`id`),
  KEY `idx_staff_role_events_target_created` (`target_user_id`,`created_at`),
  KEY `idx_staff_role_events_actor_created` (`changed_by_user_id`,`created_at`),
  CONSTRAINT `fk_staff_role_events_actor` FOREIGN KEY (`changed_by_user_id`) REFERENCES `users` (`id`) ON DELETE CASCADE,
  CONSTRAINT `fk_staff_role_events_target` FOREIGN KEY (`target_user_id`) REFERENCES `users` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=3 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `staff_role_events`
--

LOCK TABLES `staff_role_events` WRITE;
/*!40000 ALTER TABLE `staff_role_events` DISABLE KEYS */;
INSERT INTO `staff_role_events` VALUES
(1,2,'none','moderator',1,'manual role update','2026-02-22 09:47:12'),
(2,3,'none','moderator',1,'manual role update','2026-02-24 11:16:15');
/*!40000 ALTER TABLE `staff_role_events` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `staff_roles`
--

DROP TABLE IF EXISTS `staff_roles`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `staff_roles` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `user_id` int(11) NOT NULL,
  `role` enum('admin','moderator') NOT NULL DEFAULT 'moderator',
  `created_at` datetime NOT NULL DEFAULT current_timestamp(),
  PRIMARY KEY (`id`),
  UNIQUE KEY `uniq_staff_user` (`user_id`),
  KEY `idx_staff_role` (`role`),
  CONSTRAINT `fk_staff_roles_user` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=740 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `staff_roles`
--

LOCK TABLES `staff_roles` WRITE;
/*!40000 ALTER TABLE `staff_roles` DISABLE KEYS */;
INSERT INTO `staff_roles` VALUES
(1,1,'admin','2026-01-17 13:12:20'),
(168,2,'moderator','2026-02-22 09:47:12'),
(712,3,'moderator','2026-02-24 11:16:15');
/*!40000 ALTER TABLE `staff_roles` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `subaddresses`
--

DROP TABLE IF EXISTS `subaddresses`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `subaddresses` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `user_id` int(11) NOT NULL,
  `address` varchar(120) NOT NULL,
  `index_no` int(11) NOT NULL,
  `created_at` timestamp NULL DEFAULT current_timestamp(),
  PRIMARY KEY (`id`),
  UNIQUE KEY `address` (`address`),
  KEY `user_id` (`user_id`),
  CONSTRAINT `subaddresses_ibfk_1` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=11 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `subaddresses`
--

LOCK TABLES `subaddresses` WRITE;
/*!40000 ALTER TABLE `subaddresses` DISABLE KEYS */;
INSERT INTO `subaddresses` VALUES
(1,2,'88Z6Xz3e11m2Borr98s55vCbReWgWGY2hAHaaKS76Qnuc9L3Cw15KLNE3eiHgxcYArLz6B2MSpqsSMx1MTEL8PmZKS4NZwJ',3,'2026-01-23 11:43:49'),
(2,2,'8A5ngL5UZ6weiERjkfCFUMWH5iPJcR8FuWWecwiGdMrmVzXMTooStocHwuu4JR3Xvp7EDZWg5UTvQYB9gTsuUV2gUzDejxw',4,'2026-01-25 08:21:49'),
(3,1,'8AwycLJkpim6v95Lpz2BTa11oSz2Nd98MJ1hevZBk68jda82Y6SjE6YedArUnuppVqRwNYkEwso5fj5sKU12ADRyGSkVZnh',5,'2026-01-26 06:59:31'),
(4,2,'86EzGrABuLZHXz4kE1Susz7GBhcPoHNfD5XTJHXsWxMQSMi4FccF2oodttXebjKoZ9iDsyFLcdTCTZtVBNDEX1xUGpVNeSE',6,'2026-01-26 18:45:21'),
(5,2,'882kwQPAa2Q3hzhHSHrYNgGX4FQeLBmP9bgerbub7x7xhas8X2wLoBSVHSYtuyj83gWu6ymETf4qQdb9k9CMGJCMFudTcqY',7,'2026-01-26 18:45:32'),
(6,3,'89eL4gfGpRF9gw9XG6R7oPNuC7KcPY5EAZ1fiRgmtQ4jG5KSMzhu8zeCZfbj7isgaMKdW7Q7kQh7rEHF4xPYzEpwHWTBMq1',8,'2026-01-27 04:09:52'),
(7,6,'84ZydfJdb3HNzfRgBE7wkza8rbBYtz7XPZNXgdHGHQf9G5QLae6VRTgVWmfUtpGvCC7m8dr3kVmxBKEh5BriHt9mVnJfJd7',9,'2026-01-31 08:08:51'),
(8,6,'8A7GkvyaCPDV5A9iQWMCgGEhLLZjwae1dZpioDXDPowM5kyuWxC2QQYMRN9WWk7JVkZG9QYkpnAFpXet33Zttwb7FU6E4wJ',10,'2026-01-31 08:08:55'),
(9,6,'84HpX3Q4zTsffGVZfq4eb7i7Q1gqx1KQ3fL9PwoyqYrqT18DqkwKbD1i6Y37rNSiwahLAKQR5xceJXQezUYpz7gh3jghxxz',11,'2026-01-31 08:08:58'),
(10,6,'84VNmK3QhBB6TJ57FvF5nTQkGJVJhtqm3Nzin7fSKa2ujju2JYbdkAjhZaxZ9ELtyqXwid1P7V4Z9BhG1wBRcRKQNAqsLPz',12,'2026-01-31 08:09:05');
/*!40000 ALTER TABLE `subaddresses` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `trade_dispute_escalations`
--

DROP TABLE IF EXISTS `trade_dispute_escalations`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `trade_dispute_escalations` (
  `id` bigint(20) unsigned NOT NULL AUTO_INCREMENT,
  `dispute_id` bigint(20) NOT NULL,
  `escalated_by_user_id` int(11) NOT NULL,
  `escalated_to_user_id` int(11) DEFAULT NULL,
  `reason_text` text DEFAULT NULL,
  `status` enum('open','acknowledged','closed') NOT NULL DEFAULT 'open',
  `created_at` datetime NOT NULL DEFAULT current_timestamp(),
  `closed_at` datetime DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `idx_trade_dispute_escalations_dispute_created` (`dispute_id`,`created_at`),
  KEY `idx_trade_dispute_escalations_status_created` (`status`,`created_at`),
  KEY `fk_trade_dispute_escalations_by` (`escalated_by_user_id`),
  KEY `fk_trade_dispute_escalations_to` (`escalated_to_user_id`),
  CONSTRAINT `fk_trade_dispute_escalations_by` FOREIGN KEY (`escalated_by_user_id`) REFERENCES `users` (`id`) ON DELETE CASCADE,
  CONSTRAINT `fk_trade_dispute_escalations_dispute` FOREIGN KEY (`dispute_id`) REFERENCES `trade_disputes` (`id`) ON DELETE CASCADE,
  CONSTRAINT `fk_trade_dispute_escalations_to` FOREIGN KEY (`escalated_to_user_id`) REFERENCES `users` (`id`) ON DELETE SET NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `trade_dispute_escalations`
--

LOCK TABLES `trade_dispute_escalations` WRITE;
/*!40000 ALTER TABLE `trade_dispute_escalations` DISABLE KEYS */;
/*!40000 ALTER TABLE `trade_dispute_escalations` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `trade_dispute_events`
--

DROP TABLE IF EXISTS `trade_dispute_events`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `trade_dispute_events` (
  `id` bigint(20) NOT NULL AUTO_INCREMENT,
  `dispute_id` bigint(20) NOT NULL,
  `actor_user_id` int(11) DEFAULT NULL,
  `event_type` varchar(40) NOT NULL,
  `note` text DEFAULT NULL,
  `created_at` datetime NOT NULL DEFAULT current_timestamp(),
  PRIMARY KEY (`id`),
  KEY `idx_dispute_events_dispute_created` (`dispute_id`,`created_at`),
  KEY `idx_dispute_events_actor` (`actor_user_id`),
  CONSTRAINT `fk_trade_dispute_events_actor` FOREIGN KEY (`actor_user_id`) REFERENCES `users` (`id`) ON DELETE SET NULL,
  CONSTRAINT `fk_trade_dispute_events_dispute` FOREIGN KEY (`dispute_id`) REFERENCES `trade_disputes` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=3 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `trade_dispute_events`
--

LOCK TABLES `trade_dispute_events` WRITE;
/*!40000 ALTER TABLE `trade_dispute_events` DISABLE KEYS */;
INSERT INTO `trade_dispute_events` VALUES
(1,1,3,'opened','alloo not seen it yet','2026-02-22 10:23:49'),
(2,1,2,'resolved','Dispute resolved in favor of buyer.','2026-02-22 10:32:25');
/*!40000 ALTER TABLE `trade_dispute_events` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `trade_disputes`
--

DROP TABLE IF EXISTS `trade_disputes`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `trade_disputes` (
  `id` bigint(20) NOT NULL AUTO_INCREMENT,
  `trade_id` bigint(20) NOT NULL,
  `opened_by_user_id` int(11) NOT NULL,
  `assigned_moderator_id` int(11) DEFAULT NULL,
  `status` enum('open','under_review','resolved_buyer','resolved_seller','closed') NOT NULL DEFAULT 'open',
  `reason_text` text DEFAULT NULL,
  `resolution_note` text DEFAULT NULL,
  `opened_at` datetime NOT NULL DEFAULT current_timestamp(),
  `resolved_at` datetime DEFAULT NULL,
  `updated_at` datetime NOT NULL DEFAULT current_timestamp() ON UPDATE current_timestamp(),
  PRIMARY KEY (`id`),
  UNIQUE KEY `uniq_trade_dispute` (`trade_id`),
  KEY `idx_dispute_status_opened` (`status`,`opened_at`),
  KEY `idx_dispute_opened_by` (`opened_by_user_id`),
  KEY `idx_dispute_moderator` (`assigned_moderator_id`),
  CONSTRAINT `fk_trade_disputes_moderator` FOREIGN KEY (`assigned_moderator_id`) REFERENCES `users` (`id`) ON DELETE SET NULL,
  CONSTRAINT `fk_trade_disputes_opened_by` FOREIGN KEY (`opened_by_user_id`) REFERENCES `users` (`id`) ON DELETE CASCADE,
  CONSTRAINT `fk_trade_disputes_trade` FOREIGN KEY (`trade_id`) REFERENCES `trades` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=2 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `trade_disputes`
--

LOCK TABLES `trade_disputes` WRITE;
/*!40000 ALTER TABLE `trade_disputes` DISABLE KEYS */;
INSERT INTO `trade_disputes` VALUES
(1,2,3,2,'resolved_buyer','alloo not seen it yet',NULL,'2026-02-22 10:23:49','2026-02-22 10:32:25','2026-02-22 10:32:25');
/*!40000 ALTER TABLE `trade_disputes` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `trade_payments`
--

DROP TABLE IF EXISTS `trade_payments`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `trade_payments` (
  `id` bigint(20) NOT NULL AUTO_INCREMENT,
  `trade_id` bigint(20) NOT NULL,
  `crypto` enum('btc','eth','ltc','bch','xrp','xlm','link','dot','yfi','sol','usdt') NOT NULL,
  `txid` varchar(255) NOT NULL,
  `amount` decimal(20,12) NOT NULL,
  `destination_address` varchar(255) DEFAULT NULL,
  `destination_network` varchar(32) DEFAULT NULL,
  `destination_tag_memo` varchar(128) DEFAULT NULL,
  `confirmations` int(11) DEFAULT 0,
  `created_at` timestamp NULL DEFAULT current_timestamp(),
  PRIMARY KEY (`id`),
  UNIQUE KEY `uniq_txid` (`txid`),
  KEY `fk_payment_trade` (`trade_id`),
  CONSTRAINT `fk_payment_trade` FOREIGN KEY (`trade_id`) REFERENCES `trades` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=3 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `trade_payments`
--

LOCK TABLES `trade_payments` WRITE;
/*!40000 ALTER TABLE `trade_payments` DISABLE KEYS */;
INSERT INTO `trade_payments` VALUES
(1,1,'dot','tx3fjdieuc883jd8vjeiw9wo929dijc7w92kdjnxmskqoq92kf',0.295654131957,'0xSellerReceiveLinkAddressSample',NULL,NULL,0,'2026-02-22 09:56:18'),
(2,2,'btc','txidd4yhfw3r8d848ynnv9834ufu9f84tuuoipeaj98gu738fhf39vve847rvr42hv97ef',0.000002398548,'bcndjs7w8widj2idj9xijjeow99q9ksnnxjos99w919oxkmd','btc',NULL,0,'2026-02-22 10:23:20');
/*!40000 ALTER TABLE `trade_payments` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `trades`
--

DROP TABLE IF EXISTS `trades`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `trades` (
  `id` bigint(20) NOT NULL AUTO_INCREMENT,
  `listing_id` int(11) NOT NULL,
  `buyer_id` int(11) NOT NULL,
  `seller_id` int(11) NOT NULL,
  `xmr_amount` decimal(20,12) NOT NULL,
  `crypto_pay` enum('btc','eth','ltc','bch','xrp','xlm','link','dot','yfi','sol','usdt') NOT NULL,
  `payin_address_snapshot` varchar(255) DEFAULT NULL COMMENT 'Snapshot of listing destination address at trade start',
  `payin_network_snapshot` varchar(32) DEFAULT NULL COMMENT 'Snapshot of listing destination network',
  `payin_tag_memo_snapshot` varchar(128) DEFAULT NULL COMMENT 'Snapshot of listing destination tag/memo',
  `market_price_snapshot` decimal(20,12) NOT NULL COMMENT 'Live market price at trade start',
  `margin_percent` decimal(6,3) NOT NULL,
  `final_price` decimal(20,12) NOT NULL COMMENT 'Market price after margin applied',
  `crypto_amount` decimal(20,12) NOT NULL COMMENT 'Amount buyer must pay',
  `fee_xmr` decimal(20,12) NOT NULL COMMENT '1% XMR fee paid by buyer',
  `status` enum('pending_payment','paid','released','cancelled','expired','disputed','dispute_resolved_buyer','dispute_resolved_seller') NOT NULL DEFAULT 'pending_payment',
  `expires_at` timestamp NOT NULL,
  `created_at` timestamp NULL DEFAULT current_timestamp(),
  `updated_at` timestamp NULL DEFAULT current_timestamp() ON UPDATE current_timestamp(),
  PRIMARY KEY (`id`),
  KEY `idx_listing` (`listing_id`),
  KEY `idx_buyer` (`buyer_id`),
  KEY `idx_seller` (`seller_id`),
  KEY `idx_status` (`status`),
  CONSTRAINT `fk_trade_buyer` FOREIGN KEY (`buyer_id`) REFERENCES `users` (`id`),
  CONSTRAINT `fk_trade_listing` FOREIGN KEY (`listing_id`) REFERENCES `listings` (`id`),
  CONSTRAINT `fk_trade_seller` FOREIGN KEY (`seller_id`) REFERENCES `users` (`id`)
) ENGINE=InnoDB AUTO_INCREMENT=5 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `trades`
--

LOCK TABLES `trades` WRITE;
/*!40000 ALTER TABLE `trades` DISABLE KEYS */;
INSERT INTO `trades` VALUES
(1,6,3,2,0.001200000000,'dot','0xSellerReceiveLinkAddressSample',NULL,NULL,243.939052770000,1.000,246.378443297700,0.295654131957,0.000012000000,'released','2026-02-22 10:05:11','2026-02-22 09:55:11','2026-02-22 09:56:33'),
(2,11,4,3,0.000500000000,'btc','bcndjs7w8widj2idj9xijjeow99q9ksnnxjos99w919oxkmd','btc',NULL,0.004749600000,1.000,0.004797096000,0.000002398548,0.000005000000,'dispute_resolved_buyer','2026-02-22 10:52:19','2026-02-22 10:22:19','2026-02-22 10:32:25'),
(3,11,2,3,0.000500000000,'btc','bcndjs7w8widj2idj9xijjeow99q9ksnnxjos99w919oxkmd','btc',NULL,0.004924660000,1.000,0.004973906600,0.000002486953,0.000005000000,'cancelled','2026-02-23 10:16:44','2026-02-23 09:46:44','2026-02-23 09:47:23'),
(4,11,2,3,0.000500000000,'btc','bcndjs7w8widj2idj9xijjeow99q9ksnnxjos99w919oxkmd','btc',NULL,0.004900120000,1.000,0.004949121200,0.000002474561,0.000005000000,'cancelled','2026-02-23 10:30:13','2026-02-23 10:00:13','2026-02-23 10:00:24');
/*!40000 ALTER TABLE `trades` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `user_flags`
--

DROP TABLE IF EXISTS `user_flags`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `user_flags` (
  `id` bigint(20) unsigned NOT NULL AUTO_INCREMENT,
  `user_id` int(11) NOT NULL,
  `flag_type` enum('scam_alert') NOT NULL DEFAULT 'scam_alert',
  `status` enum('active','cleared') NOT NULL DEFAULT 'active',
  `note` text DEFAULT NULL,
  `set_by_user_id` int(11) NOT NULL,
  `cleared_by_user_id` int(11) DEFAULT NULL,
  `set_at` datetime NOT NULL DEFAULT current_timestamp(),
  `cleared_at` datetime DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `idx_user_flags_user_status` (`user_id`,`status`),
  KEY `idx_user_flags_type_status` (`flag_type`,`status`),
  KEY `fk_user_flags_set_by` (`set_by_user_id`),
  KEY `fk_user_flags_cleared_by` (`cleared_by_user_id`),
  CONSTRAINT `fk_user_flags_cleared_by` FOREIGN KEY (`cleared_by_user_id`) REFERENCES `users` (`id`) ON DELETE SET NULL,
  CONSTRAINT `fk_user_flags_set_by` FOREIGN KEY (`set_by_user_id`) REFERENCES `users` (`id`) ON DELETE CASCADE,
  CONSTRAINT `fk_user_flags_user` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=2 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `user_flags`
--

LOCK TABLES `user_flags` WRITE;
/*!40000 ALTER TABLE `user_flags` DISABLE KEYS */;
INSERT INTO `user_flags` VALUES
(1,3,'scam_alert','cleared','admin review',1,1,'2026-02-22 12:40:58','2026-02-22 12:41:53');
/*!40000 ALTER TABLE `user_flags` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `user_restrictions`
--

DROP TABLE IF EXISTS `user_restrictions`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `user_restrictions` (
  `id` bigint(20) unsigned NOT NULL AUTO_INCREMENT,
  `user_id` int(11) NOT NULL,
  `restriction_type` enum('ban') NOT NULL DEFAULT 'ban',
  `status` enum('active','lifted','expired') NOT NULL DEFAULT 'active',
  `reason_text` text DEFAULT NULL,
  `imposed_by_user_id` int(11) NOT NULL,
  `lifted_by_user_id` int(11) DEFAULT NULL,
  `imposed_at` datetime NOT NULL DEFAULT current_timestamp(),
  `lifted_at` datetime DEFAULT NULL,
  `expires_at` datetime DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `idx_user_restrictions_user_status` (`user_id`,`status`),
  KEY `idx_user_restrictions_type_status` (`restriction_type`,`status`),
  KEY `fk_user_restrictions_imposed_by` (`imposed_by_user_id`),
  KEY `fk_user_restrictions_lifted_by` (`lifted_by_user_id`),
  CONSTRAINT `fk_user_restrictions_imposed_by` FOREIGN KEY (`imposed_by_user_id`) REFERENCES `users` (`id`) ON DELETE CASCADE,
  CONSTRAINT `fk_user_restrictions_lifted_by` FOREIGN KEY (`lifted_by_user_id`) REFERENCES `users` (`id`) ON DELETE SET NULL,
  CONSTRAINT `fk_user_restrictions_user` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `user_restrictions`
--

LOCK TABLES `user_restrictions` WRITE;
/*!40000 ALTER TABLE `user_restrictions` DISABLE KEYS */;
/*!40000 ALTER TABLE `user_restrictions` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `users`
--

DROP TABLE IF EXISTS `users`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `users` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `username` varchar(50) NOT NULL,
  `password_hash` varchar(255) NOT NULL,
  `pgp_public` text DEFAULT NULL,
  `recovery_code_hash` varchar(255) DEFAULT NULL,
  `created_at` timestamp NULL DEFAULT current_timestamp(),
  `backup_completed` tinyint(1) NOT NULL DEFAULT 0,
  PRIMARY KEY (`id`),
  UNIQUE KEY `username` (`username`)
) ENGINE=InnoDB AUTO_INCREMENT=8 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `users`
--

LOCK TABLES `users` WRITE;
/*!40000 ALTER TABLE `users` DISABLE KEYS */;
INSERT INTO `users` VALUES
(1,'Habibi','$argon2id$v=19$m=65536,t=4,p=1$MHQycFhOWmVCZkMwWnVCSQ$ruWWljCgHMvFBNNatLdOO/LkoWW43Q2k5BaooP57lfk','-----BEGIN PGP PUBLIC KEY BLOCK-----\n\nmDMEaZrN/xYJKwYBBAHaRw8BAQdAmndIh74oKLjz8IR0tkwI7ayxZ/aTSSaUgBUG\nYIaBFF+0H0hhYmliaSA8SGFiaWJpQHAycG1vbmVyby5sb2NhbD6IkwQTFgoAOxYh\nBBL1uGXo2rnrDBIAZTdyK+SyjWm2BQJpms3/AhsDBQsJCAcCAiICBhUKCQgLAgQW\nAgMBAh4HAheAAAoJEDdyK+SyjWm2gAAA+wTc3yukDZRirET7pj0Sq2V/0QQPMMBu\nz9VuEWLZWWBVAQCnbbqgUnlpwqsUvn8TaIcABwcqj8qs57guWvBJy2wLDbg4BGma\nzf8SCisGAQQBl1UBBQEBB0DwNIsjXVVLnlJyofVW4jJHbIEgvcGvLMoWqOgoHJZ9\nMQMBCAeIeAQYFgoAIBYhBBL1uGXo2rnrDBIAZTdyK+SyjWm2BQJpms3/AhsMAAoJ\nEDdyK+SyjWm2yu8A/ikKzXIGF6ein2F9XWf7HxeOCct5xFgMqPXKeYGhdK2ZAP4x\naKNu9bRb8aYKEt8D0ZuYxFai0ItTWindzpOoLbI8Dg==\n=02JR\n-----END PGP PUBLIC KEY BLOCK-----','$2y$10$XJn4X.kOtF.LMXHQFUHiZ.whCcV4koxp8nL0Q0ycKnhvs2JDi45E6','2026-01-17 13:12:20',1),
(2,'anonwan','$argon2id$v=19$m=65536,t=4,p=1$dmo1dDliNlpBWndjblFidg$HIXtQqIVb5m+hK+UJ82Jq8OBWwNAT70MUWOWlyCZHkA','-----BEGIN PGP PUBLIC KEY BLOCK-----\n\nmDMEaZrM5RYJKwYBBAHaRw8BAQdAtGrj885z/5L/1KKqfv0LeIrZMdqoxGtOQZld\nBZH1Wsu0IWFub253YW4gPGFub253YW5AcDJwbW9uZXJvLmxvY2FsPoiTBBMWCgA7\nFiEEG0cFikqV1zKZaeOfm3V24EBytfAFAmmazOUCGwMFCwkIBwICIgIGFQoJCAsC\nBBYCAwECHgcCF4AACgkQm3V24EBytfAbzQEAocXjsdSLjSxqUavqq4H6Q9baRD16\nLOKrsPvMSo3GbcUBAPiRYM7/xdAW2BU7MxHsx36hXF7k43ZR1ZjOxSuwNFoGuDgE\naZrM5RIKKwYBBAGXVQEFAQEHQMBUF4agoxvslJr8rrNmjdH6u8nCbFxzFNzkEuOF\n4H9AAwEIB4h4BBgWCgAgFiEEG0cFikqV1zKZaeOfm3V24EBytfAFAmmazOUCGwwA\nCgkQm3V24EBytfAaDQD+MNVb/q50m2wkqCt/qgfMfyTSkCSZwCqGiElEq6qEiRcA\n/AtUTvZWJF3EYLAEOTB6rqpVoGVm8WWtJiW5G3/JJzMA\n=NJXd\n-----END PGP PUBLIC KEY BLOCK-----','$2y$10$weODrz407gLJyBBw3udIkePLDDAgjNASLJQVjavWtZNCdQuVdTWIK','2026-01-23 10:25:04',1),
(3,'sawiti','$argon2id$v=19$m=65536,t=4,p=1$MHFURjBxQklPZ0cwek9iZA$1htnYi50g9B5SvjccxMl0GECfGF9VVRuJyjdJGEdHPI','-----BEGIN PGP PUBLIC KEY BLOCK-----\n\nmDMEaZrZ+xYJKwYBBAHaRw8BAQdADmS9L6/GeHBeoE8fnlnPdXKmJY05W11GGgwO\nOPn4tLW0H3Nhd2l0aSA8c2F3aXRpQHAycG1vbmVyby5sb2NhbD6IkwQTFgoAOxYh\nBGIy6OHfVoj4Vx9o4ejIfGqNPbdHBQJpmtn7AhsDBQsJCAcCAiICBhUKCQgLAgQW\nAgMBAh4HAheAAAoJEOjIfGqNPbdHb68A/R1eLVwHazRxU499ZMxXns9I3XM5AQkB\nTpJBDPLgzw2DAP4g1W54N5u/Ihva3ekg7Rt1L/YxkA93pLrAMLINosmYBbg4BGma\n2fsSCisGAQQBl1UBBQEBB0BwPd6TtbgQ5ryFcOagfBSUCqqoF2wJjM5Cqnbv6wAm\nLAMBCAeIeAQYFgoAIBYhBGIy6OHfVoj4Vx9o4ejIfGqNPbdHBQJpmtn7AhsMAAoJ\nEOjIfGqNPbdHyagA/0892tGPCgm6LJHowjLy5MA6jhw+0Xd+/g6vihBS1EEmAP4j\nL6Yj0oQvl8BrrVqYfjfCXKo0GWb++C25QtitRPLqCA==\n=l3Xk\n-----END PGP PUBLIC KEY BLOCK-----','$2y$10$3m.uv03GdWDhvhoF0..Ry.9P9ZakhHgyvDasVr0YN5svbcG1jNyn6','2026-01-24 21:51:47',1),
(4,'Danie','$argon2id$v=19$m=65536,t=4,p=1$TTZUMHhjTTU4Z0dESE1JRg$hczeQMCpVjjzdwPbC5z0/7pFb7mSKVNoHRlKk4r8FWQ',NULL,NULL,'2026-01-28 19:32:30',0),
(5,'homelander','$argon2id$v=19$m=65536,t=4,p=1$Z2hERDlERDFGUjEyTXRabA$mEdip3qjV/ZX5TSfRjdVEbVGq6igWfCI1a8pn/cPEAg','-----BEGIN PGP PUBLIC KEY BLOCK-----\n\nmDMEaXpthxYJKwYBBAHaRw8BAQdAab7jP0PEDGdU+Rsry9nU48fDcLOq8It7d7GP\noO4Yh6W0J2hvbWVsYW5kZXIgPGhvbWVsYW5kZXJAcDJwbW9uZXJvLmxvY2FsPoiT\nBBMWCgA7FiEEz/t3YWPKRWSfR3AX2JySHTqhIY0FAml6bYcCGwMFCwkIBwICIgIG\nFQoJCAsCBBYCAwECHgcCF4AACgkQ2JySHTqhIY0WrwEA+l0Puoz5oDB2+8F41NzR\nHXbuSxO4DqyBRHZdZugoLfgA/jIujwa2QouBMmNuQnGIWeTjtyuHxx5hKyZOMb/v\nXB8IuDgEaXpthxIKKwYBBAGXVQEFAQEHQMz6dEXMuFryM/7i38FEa+62QdgAIzSs\n65r7zLJUbegbAwEIB4h4BBgWCgAgFiEEz/t3YWPKRWSfR3AX2JySHTqhIY0FAml6\nbYcCGwwACgkQ2JySHTqhIY305gD+OItDi71Qgam+2SzrzJ34OHooVRtKY5cLcs8B\nVCu6eDgBAMYoIUqekcjyV4J+W5vObRW41PNozWWj3kJeHFcifKIP\n=mdwj\n-----END PGP PUBLIC KEY BLOCK-----','$2y$10$qLHOVzYhJeSnZRoH5SIeU.W6ZO5yku5SKsL2JEF1zYAkA6S/K3.nS','2026-01-28 20:10:34',1),
(6,'Champez','$argon2id$v=19$m=65536,t=4,p=1$TzVhOEZmekd0QmdqWnIydQ$09xOfW3v8rk/s6jCbHvXr5UKRh28jxC8UBfz4UaG32Y','-----BEGIN PGP PUBLIC KEY BLOCK-----\n\nmDMEaX24SRYJKwYBBAHaRw8BAQdADxiGWKGKiY+3EE4l8Wf2F8yjfShe9JZKRg0Y\ngBcH1qa0IUNoYW1wZXogPENoYW1wZXpAcDJwbW9uZXJvLmxvY2FsPoiTBBMWCgA7\nFiEEysRsk+cUnWClXFTIOTmW5nm9qRkFAml9uEkCGwMFCwkIBwICIgIGFQoJCAsC\nBBYCAwECHgcCF4AACgkQOTmW5nm9qRkQBgD+P/LpmCX6nWFXOFUJV+dyMUfkqXap\nXaWmuyCDRrqQNHwBAIh+pNz/cR4lQmqjzBmkkdzHVL3/6qlNexeOdw6QumQIuDgE\naX24SRIKKwYBBAGXVQEFAQEHQMLevBRApAFZVlTD6S77caVb7jzMbzTF+E9JuhFj\nEt5RAwEIB4h4BBgWCgAgFiEEysRsk+cUnWClXFTIOTmW5nm9qRkFAml9uEkCGwwA\nCgkQOTmW5nm9qRnWWQEAvhzJri74AiHoQ8yoWuXUsGbue2kX5vme9B1jBIbz6VoA\n/10SXOd/wk++J0hz3XDTX0GKTSjLpTc7ywqOuf+HKPAC\n=Jw8m\n-----END PGP PUBLIC KEY BLOCK-----','$2y$10$AVZHl5ddMb/j5JQhF7uuDuPxpK5Kj8nI4h3MitlZ//OapbQL131sO','2026-01-31 08:06:15',1),
(7,'alisto','$argon2id$v=19$m=65536,t=4,p=1$akMzUi9kWUJoV3BJQTNDNA$ORYVxlJ8sNgBb7lVA4K1p4Rp1Udi9R7ml7BODiRg4Vc','-----BEGIN PGP PUBLIC KEY BLOCK-----\n\nmDMEaZ1ngBYJKwYBBAHaRw8BAQdAYeiuW8e45JiHDS/jp+QaZ5CApB2LvswGVRtH\nl2+NES+0H2FsaXN0byA8YWxpc3RvQHAycG1vbmVyby5sb2NhbD6IkwQTFgoAOxYh\nBPKoZAx43MZD/rHz6SuqdftzKiSzBQJpnWeAAhsDBQsJCAcCAiICBhUKCQgLAgQW\nAgMBAh4HAheAAAoJECuqdftzKiSzYCoA/AkOUPKbAm4KL0o2gduKR0iyjHfvXJl5\ndZFC/VEiPi3mAPwKMOSPjoymmC5o434I7yZP0OhgsifnDuPGPx2Qza12CLg4BGmd\nZ4ASCisGAQQBl1UBBQEBB0AMtX1FX/Y9TbUDqnvqeiiefaMjCEztO/pt35xVdv/Z\nYwMBCAeIeAQYFgoAIBYhBPKoZAx43MZD/rHz6SuqdftzKiSzBQJpnWeAAhsMAAoJ\nECuqdftzKiSzwiwA+wZPsGR/fAPz3LIQE5gS4ht/r2ftqOwfGT5Orza4YZ8cAQCK\naJ07Dq/lEz/TWTvj1dxhqwgs1aFE/GhKvQWxva1gBw==\n=1fzp\n-----END PGP PUBLIC KEY BLOCK-----','$2y$10$rzz2oamntbgUFy7HUs6pzuzYCHpUe6VhTG8/PlwZYOHlXGnehICNK','2026-02-24 08:55:22',1);
/*!40000 ALTER TABLE `users` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `withdrawal_jobs`
--

DROP TABLE IF EXISTS `withdrawal_jobs`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `withdrawal_jobs` (
  `id` bigint(20) unsigned NOT NULL AUTO_INCREMENT,
  `withdrawal_id` int(11) NOT NULL,
  `status` enum('queued','processing','done','failed') NOT NULL DEFAULT 'queued',
  `attempts` int(11) NOT NULL DEFAULT 0,
  `last_error` varchar(255) DEFAULT NULL,
  `run_after` datetime NOT NULL DEFAULT current_timestamp(),
  `locked_at` datetime DEFAULT NULL,
  `created_at` datetime NOT NULL DEFAULT current_timestamp(),
  `updated_at` datetime NOT NULL DEFAULT current_timestamp() ON UPDATE current_timestamp(),
  PRIMARY KEY (`id`),
  UNIQUE KEY `uniq_withdrawal_job` (`withdrawal_id`),
  KEY `idx_jobs_status_run_after` (`status`,`run_after`),
  CONSTRAINT `fk_jobs_withdrawal` FOREIGN KEY (`withdrawal_id`) REFERENCES `withdrawals` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `withdrawal_jobs`
--

LOCK TABLES `withdrawal_jobs` WRITE;
/*!40000 ALTER TABLE `withdrawal_jobs` DISABLE KEYS */;
/*!40000 ALTER TABLE `withdrawal_jobs` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `withdrawal_policy`
--

DROP TABLE IF EXISTS `withdrawal_policy`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `withdrawal_policy` (
  `id` tinyint(3) unsigned NOT NULL,
  `max_per_tx` decimal(20,12) NOT NULL,
  `max_per_day` decimal(20,12) NOT NULL,
  `min_account_age_hours` int(11) NOT NULL DEFAULT 24,
  `password_change_cooldown_hours` int(11) NOT NULL DEFAULT 24,
  `updated_at` datetime NOT NULL DEFAULT current_timestamp() ON UPDATE current_timestamp(),
  PRIMARY KEY (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `withdrawal_policy`
--

LOCK TABLES `withdrawal_policy` WRITE;
/*!40000 ALTER TABLE `withdrawal_policy` DISABLE KEYS */;
INSERT INTO `withdrawal_policy` VALUES
(1,2.000000000000,10.000000000000,24,24,'2026-02-12 21:17:48');
/*!40000 ALTER TABLE `withdrawal_policy` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `withdrawals`
--

DROP TABLE IF EXISTS `withdrawals`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `withdrawals` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `user_id` int(11) NOT NULL,
  `address` varchar(120) NOT NULL,
  `amount` decimal(20,12) NOT NULL,
  `priority` enum('slow','medium','fast') NOT NULL DEFAULT 'medium',
  `estimated_fee` decimal(20,12) DEFAULT NULL,
  `actual_fee` decimal(20,12) DEFAULT NULL,
  `txid` varchar(100) DEFAULT NULL,
  `idempotency_key` varchar(64) DEFAULT NULL,
  `status` enum('pending','broadcasted','confirmed','failed') NOT NULL DEFAULT 'pending',
  `confirmations` int(11) NOT NULL DEFAULT 0,
  `failure_reason` varchar(255) DEFAULT NULL,
  `broadcasted_at` datetime DEFAULT NULL,
  `confirmed_at` datetime DEFAULT NULL,
  `failed_at` datetime DEFAULT NULL,
  `created_at` timestamp NULL DEFAULT current_timestamp(),
  `updated_at` datetime NOT NULL DEFAULT current_timestamp() ON UPDATE current_timestamp(),
  PRIMARY KEY (`id`),
  UNIQUE KEY `txid` (`txid`),
  UNIQUE KEY `uniq_withdrawals_idempotency` (`idempotency_key`),
  KEY `user_id` (`user_id`),
  CONSTRAINT `fk_withdrawals_user` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=3 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `withdrawals`
--

LOCK TABLES `withdrawals` WRITE;
/*!40000 ALTER TABLE `withdrawals` DISABLE KEYS */;
INSERT INTO `withdrawals` VALUES
(1,2,'84DoCKB8q5xRMsRqJ4B2eChTGaCFhpVnfA8ejGCHvoxWaUxRbcNYoy4cngAruTH1XJAGUFf8dLHLSLqbcFtKzNVB74szDNi',0.000700000000,'medium',NULL,NULL,NULL,NULL,'failed',0,NULL,NULL,NULL,NULL,'2026-02-13 10:51:31','2026-02-14 06:43:36'),
(2,4,'8Bsrn8CKvNpBYC5fLzm6TqZkLtfghD3KGCJx4D1M8ZWf92K8mH2b1Kd4zyt6SfMB4jEaZqDpncK2afMpamE9pTUS58dXKJD',0.000300000000,'medium',NULL,NULL,'18dee09eb7cef86095e8b3c9982e7afe5c87e4127f8ef6ff6744f1bb478d3551',NULL,'confirmed',0,NULL,NULL,NULL,NULL,'2026-02-23 15:22:08','2026-02-23 15:23:27');
/*!40000 ALTER TABLE `withdrawals` ENABLE KEYS */;
UNLOCK TABLES;
/*!40103 SET TIME_ZONE=@OLD_TIME_ZONE */;

/*!40101 SET SQL_MODE=@OLD_SQL_MODE */;
/*!40014 SET FOREIGN_KEY_CHECKS=@OLD_FOREIGN_KEY_CHECKS */;
/*!40014 SET UNIQUE_CHECKS=@OLD_UNIQUE_CHECKS */;
/*!40101 SET CHARACTER_SET_CLIENT=@OLD_CHARACTER_SET_CLIENT */;
/*!40101 SET CHARACTER_SET_RESULTS=@OLD_CHARACTER_SET_RESULTS */;
/*!40101 SET COLLATION_CONNECTION=@OLD_COLLATION_CONNECTION */;
/*!40111 SET SQL_NOTES=@OLD_SQL_NOTES */;

-- Dump completed on 2026-02-25  6:57:43
