-- MySQL dump 10.13  Distrib 8.0.38, for Win64 (x86_64)
--
-- Host: 127.0.0.1    Database: provident_fund
-- ------------------------------------------------------
-- Server version	8.0.39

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
-- Table structure for table `admin_activity`
--

DROP TABLE IF EXISTS `admin_activity`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `admin_activity` (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `description` varchar(255) NOT NULL,
  `timestamp` datetime(6) NOT NULL,
  `user_id` bigint NOT NULL,
  PRIMARY KEY (`id`),
  KEY `Admin_activity_user_id_6473c636_fk_Admin_user_id` (`user_id`),
  CONSTRAINT `Admin_activity_user_id_6473c636_fk_Admin_user_id` FOREIGN KEY (`user_id`) REFERENCES `admin_user` (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Table structure for table `admin_role`
--

DROP TABLE IF EXISTS `admin_role`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `admin_role` (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `name` varchar(50) NOT NULL,
  PRIMARY KEY (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Table structure for table `admin_role_permissions`
--

DROP TABLE IF EXISTS `admin_role_permissions`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `admin_role_permissions` (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `role_id` bigint NOT NULL,
  `permission_id` int NOT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `Admin_role_permissions_role_id_permission_id_05e287a7_uniq` (`role_id`,`permission_id`),
  KEY `Admin_role_permissio_permission_id_642ce22e_fk_auth_perm` (`permission_id`),
  CONSTRAINT `Admin_role_permissio_permission_id_642ce22e_fk_auth_perm` FOREIGN KEY (`permission_id`) REFERENCES `auth_permission` (`id`),
  CONSTRAINT `Admin_role_permissions_role_id_2de22887_fk_Admin_role_id` FOREIGN KEY (`role_id`) REFERENCES `admin_role` (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Table structure for table `admin_user`
--

DROP TABLE IF EXISTS `admin_user`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `admin_user` (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `password` varchar(128) NOT NULL,
  `last_login` datetime(6) DEFAULT NULL,
  `is_superuser` tinyint(1) NOT NULL,
  `username` varchar(150) NOT NULL,
  `first_name` varchar(150) NOT NULL,
  `last_name` varchar(150) NOT NULL,
  `email` varchar(254) NOT NULL,
  `is_staff` tinyint(1) NOT NULL,
  `is_active` tinyint(1) NOT NULL,
  `date_joined` datetime(6) NOT NULL,
  `inactive_status` tinyint(1) NOT NULL,
  `tenant_id` int DEFAULT NULL,
  `company_code` varchar(10) DEFAULT NULL,
  `staff_id` varchar(20) DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `username` (`username`),
  UNIQUE KEY `Admin_user_email_fd1f16ca_uniq` (`email`),
  KEY `Admin_user_tenant_id_1a6cddd8_fk_MultiScheme_tenant_id` (`tenant_id`),
  CONSTRAINT `Admin_user_tenant_id_1a6cddd8_fk_MultiScheme_tenant_id` FOREIGN KEY (`tenant_id`) REFERENCES `multischeme_tenant` (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Table structure for table `admin_user_groups`
--

DROP TABLE IF EXISTS `admin_user_groups`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `admin_user_groups` (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `user_id` bigint NOT NULL,
  `group_id` int NOT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `Admin_user_groups_user_id_group_id_173b8d96_uniq` (`user_id`,`group_id`),
  KEY `Admin_user_groups_group_id_545c3ace_fk_auth_group_id` (`group_id`),
  CONSTRAINT `Admin_user_groups_group_id_545c3ace_fk_auth_group_id` FOREIGN KEY (`group_id`) REFERENCES `auth_group` (`id`),
  CONSTRAINT `Admin_user_groups_user_id_bf4f913e_fk_Admin_user_id` FOREIGN KEY (`user_id`) REFERENCES `admin_user` (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Table structure for table `admin_user_user_permissions`
--

DROP TABLE IF EXISTS `admin_user_user_permissions`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `admin_user_user_permissions` (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `user_id` bigint NOT NULL,
  `permission_id` int NOT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `Admin_user_user_permissions_user_id_permission_id_1304cd32_uniq` (`user_id`,`permission_id`),
  KEY `Admin_user_user_perm_permission_id_d0815550_fk_auth_perm` (`permission_id`),
  CONSTRAINT `Admin_user_user_perm_permission_id_d0815550_fk_auth_perm` FOREIGN KEY (`permission_id`) REFERENCES `auth_permission` (`id`),
  CONSTRAINT `Admin_user_user_permissions_user_id_6a1e3799_fk_Admin_user_id` FOREIGN KEY (`user_id`) REFERENCES `admin_user` (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Table structure for table `approval_workflow_approvalinstance`
--

DROP TABLE IF EXISTS `approval_workflow_approvalinstance`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `approval_workflow_approvalinstance` (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `action_type` varchar(50) NOT NULL,
  `target_object_type` varchar(100) NOT NULL,
  `target_object_id` int unsigned NOT NULL,
  `status` varchar(50) NOT NULL,
  `created_at` datetime(6) NOT NULL,
  `updated_at` datetime(6) NOT NULL,
  `finalized_at` datetime(6) DEFAULT NULL,
  `tenant_id` int NOT NULL,
  `workflow_id` bigint NOT NULL,
  `current_step_id` bigint DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `approval_workflow_ap_tenant_id_09ad0df3_fk_MultiSche` (`tenant_id`),
  KEY `approval_workflow_ap_workflow_id_58c1abc0_fk_approval_` (`workflow_id`),
  KEY `approval_workflow_ap_current_step_id_7a19e21d_fk_approval_` (`current_step_id`),
  CONSTRAINT `approval_workflow_ap_current_step_id_7a19e21d_fk_approval_` FOREIGN KEY (`current_step_id`) REFERENCES `approval_workflow_workflowstep` (`id`),
  CONSTRAINT `approval_workflow_ap_tenant_id_09ad0df3_fk_MultiSche` FOREIGN KEY (`tenant_id`) REFERENCES `multischeme_tenant` (`id`),
  CONSTRAINT `approval_workflow_ap_workflow_id_58c1abc0_fk_approval_` FOREIGN KEY (`workflow_id`) REFERENCES `approval_workflow_approvalworkflow` (`id`),
  CONSTRAINT `approval_workflow_approvalinstance_chk_1` CHECK ((`target_object_id` >= 0))
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Table structure for table `approval_workflow_approvallog`
--

DROP TABLE IF EXISTS `approval_workflow_approvallog`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `approval_workflow_approvallog` (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `action` varchar(50) NOT NULL,
  `comment` longtext,
  `created_at` datetime(6) NOT NULL,
  `updated_at` datetime(6) NOT NULL,
  `instance_id` bigint NOT NULL,
  `user_id` bigint NOT NULL,
  `step_id` bigint NOT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `approval_workflow_approv_instance_id_step_id_user_275c76d7_uniq` (`instance_id`,`step_id`,`user_id`),
  KEY `approval_workflow_approvallog_user_id_8b2641a6_fk_Admin_user_id` (`user_id`),
  KEY `approval_workflow_ap_step_id_93872225_fk_approval_` (`step_id`),
  CONSTRAINT `approval_workflow_ap_instance_id_abcb9a06_fk_approval_` FOREIGN KEY (`instance_id`) REFERENCES `approval_workflow_approvalinstance` (`id`),
  CONSTRAINT `approval_workflow_ap_step_id_93872225_fk_approval_` FOREIGN KEY (`step_id`) REFERENCES `approval_workflow_workflowstep` (`id`),
  CONSTRAINT `approval_workflow_approvallog_user_id_8b2641a6_fk_Admin_user_id` FOREIGN KEY (`user_id`) REFERENCES `admin_user` (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Table structure for table `approval_workflow_approvalworkflow`
--

DROP TABLE IF EXISTS `approval_workflow_approvalworkflow`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `approval_workflow_approvalworkflow` (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `name` varchar(100) NOT NULL,
  `action_type` varchar(50) NOT NULL,
  `is_active` tinyint(1) NOT NULL,
  `created_date` datetime(6) NOT NULL,
  `updated_date` datetime(6) NOT NULL,
  `tenant_id` int NOT NULL,
  PRIMARY KEY (`id`),
  KEY `approval_workflow_ap_tenant_id_aec03045_fk_MultiSche` (`tenant_id`),
  CONSTRAINT `approval_workflow_ap_tenant_id_aec03045_fk_MultiSche` FOREIGN KEY (`tenant_id`) REFERENCES `multischeme_tenant` (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Table structure for table `approval_workflow_workflowstep`
--

DROP TABLE IF EXISTS `approval_workflow_workflowstep`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `approval_workflow_workflowstep` (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `order` int unsigned NOT NULL,
  `role` varchar(50) NOT NULL,
  `required_approvals` int unsigned NOT NULL,
  `is_optional` tinyint(1) NOT NULL,
  `workflow_id` bigint NOT NULL,
  PRIMARY KEY (`id`),
  KEY `approval_workflow_wo_workflow_id_23d4357f_fk_approval_` (`workflow_id`),
  CONSTRAINT `approval_workflow_wo_workflow_id_23d4357f_fk_approval_` FOREIGN KEY (`workflow_id`) REFERENCES `approval_workflow_approvalworkflow` (`id`),
  CONSTRAINT `approval_workflow_workflowstep_chk_1` CHECK ((`order` >= 0)),
  CONSTRAINT `approval_workflow_workflowstep_chk_2` CHECK ((`required_approvals` >= 0))
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Table structure for table `auth_group`
--

DROP TABLE IF EXISTS `auth_group`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `auth_group` (
  `id` int NOT NULL AUTO_INCREMENT,
  `name` varchar(150) NOT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `name` (`name`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Table structure for table `auth_group_permissions`
--

DROP TABLE IF EXISTS `auth_group_permissions`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `auth_group_permissions` (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `group_id` int NOT NULL,
  `permission_id` int NOT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `auth_group_permissions_group_id_permission_id_0cd325b0_uniq` (`group_id`,`permission_id`),
  KEY `auth_group_permissio_permission_id_84c5c92e_fk_auth_perm` (`permission_id`),
  CONSTRAINT `auth_group_permissio_permission_id_84c5c92e_fk_auth_perm` FOREIGN KEY (`permission_id`) REFERENCES `auth_permission` (`id`),
  CONSTRAINT `auth_group_permissions_group_id_b120cbf9_fk_auth_group_id` FOREIGN KEY (`group_id`) REFERENCES `auth_group` (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Table structure for table `auth_permission`
--

DROP TABLE IF EXISTS `auth_permission`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `auth_permission` (
  `id` int NOT NULL AUTO_INCREMENT,
  `name` varchar(255) NOT NULL,
  `content_type_id` int NOT NULL,
  `codename` varchar(100) NOT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `auth_permission_content_type_id_codename_01ab375a_uniq` (`content_type_id`,`codename`),
  CONSTRAINT `auth_permission_content_type_id_2f476e4b_fk_django_co` FOREIGN KEY (`content_type_id`) REFERENCES `django_content_type` (`id`)
) ENGINE=InnoDB AUTO_INCREMENT=233 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Table structure for table `chart_of_accounts_accountledgerentry`
--

DROP TABLE IF EXISTS `chart_of_accounts_accountledgerentry`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `chart_of_accounts_accountledgerentry` (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `date` datetime(6) NOT NULL,
  `description` longtext,
  `amount` decimal(15,2) NOT NULL,
  `transaction_type` varchar(6) NOT NULL,
  `balance` decimal(15,2) NOT NULL,
  `created_by_id` bigint DEFAULT NULL,
  `tenant_id` int NOT NULL,
  `account_id` bigint NOT NULL,
  PRIMARY KEY (`id`),
  KEY `Chart_of_Accounts_ac_created_by_id_7a4ddb86_fk_Admin_use` (`created_by_id`),
  KEY `Chart_of_Accounts_ac_tenant_id_eece530c_fk_MultiSche` (`tenant_id`),
  KEY `Chart_of_Accounts_ac_account_id_a58f2470_fk_Chart_of_` (`account_id`),
  CONSTRAINT `Chart_of_Accounts_ac_account_id_a58f2470_fk_Chart_of_` FOREIGN KEY (`account_id`) REFERENCES `chart_of_accounts_chartofaccounts` (`id`),
  CONSTRAINT `Chart_of_Accounts_ac_created_by_id_7a4ddb86_fk_Admin_use` FOREIGN KEY (`created_by_id`) REFERENCES `admin_user` (`id`),
  CONSTRAINT `Chart_of_Accounts_ac_tenant_id_eece530c_fk_MultiSche` FOREIGN KEY (`tenant_id`) REFERENCES `multischeme_tenant` (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Table structure for table `chart_of_accounts_accountmapping`
--

DROP TABLE IF EXISTS `chart_of_accounts_accountmapping`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `chart_of_accounts_accountmapping` (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `name` varchar(255) NOT NULL,
  `created_on` datetime(6) DEFAULT NULL,
  `updated_on` datetime(6) NOT NULL,
  `created_by_id` bigint DEFAULT NULL,
  `scheme_id` int DEFAULT NULL,
  `tenant_id` int DEFAULT NULL,
  `credit_acc_id` bigint NOT NULL,
  `debit_acc_id` bigint NOT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `unique_name_per_tenant` (`tenant_id`,`scheme_id`,`name`),
  KEY `Chart_of_Accounts_ac_created_by_id_effb2fdf_fk_Admin_use` (`created_by_id`),
  KEY `Chart_of_Accounts_ac_scheme_id_e9b7531a_fk_MultiSche` (`scheme_id`),
  KEY `Chart_of_Accounts_ac_credit_acc_id_88f8304a_fk_Chart_of_` (`credit_acc_id`),
  KEY `Chart_of_Accounts_ac_debit_acc_id_6a9493ca_fk_Chart_of_` (`debit_acc_id`),
  CONSTRAINT `Chart_of_Accounts_ac_created_by_id_effb2fdf_fk_Admin_use` FOREIGN KEY (`created_by_id`) REFERENCES `admin_user` (`id`),
  CONSTRAINT `Chart_of_Accounts_ac_credit_acc_id_88f8304a_fk_Chart_of_` FOREIGN KEY (`credit_acc_id`) REFERENCES `chart_of_accounts_chartofaccounts` (`id`),
  CONSTRAINT `Chart_of_Accounts_ac_debit_acc_id_6a9493ca_fk_Chart_of_` FOREIGN KEY (`debit_acc_id`) REFERENCES `chart_of_accounts_chartofaccounts` (`id`),
  CONSTRAINT `Chart_of_Accounts_ac_scheme_id_e9b7531a_fk_MultiSche` FOREIGN KEY (`scheme_id`) REFERENCES `multischeme_investmentscheme` (`id`),
  CONSTRAINT `Chart_of_Accounts_ac_tenant_id_321e05e9_fk_MultiSche` FOREIGN KEY (`tenant_id`) REFERENCES `multischeme_tenant` (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Table structure for table `chart_of_accounts_accountparameters`
--

DROP TABLE IF EXISTS `chart_of_accounts_accountparameters`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `chart_of_accounts_accountparameters` (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `account_code_length` varchar(30) NOT NULL,
  `tenant_id` int NOT NULL,
  PRIMARY KEY (`id`),
  KEY `Chart_of_Accounts_ac_tenant_id_3dc7d059_fk_MultiSche` (`tenant_id`),
  CONSTRAINT `Chart_of_Accounts_ac_tenant_id_3dc7d059_fk_MultiSche` FOREIGN KEY (`tenant_id`) REFERENCES `multischeme_tenant` (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Table structure for table `chart_of_accounts_bankaccount`
--

DROP TABLE IF EXISTS `chart_of_accounts_bankaccount`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `chart_of_accounts_bankaccount` (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `account_number` varchar(255) NOT NULL,
  `bank_name` varchar(255) NOT NULL,
  `account_holder_name` varchar(255) NOT NULL,
  `branch` varchar(255) NOT NULL,
  `account_type` varchar(255) NOT NULL,
  `bank_email` varchar(254) DEFAULT NULL,
  `currency` varchar(10) NOT NULL,
  `tenant_id` int NOT NULL,
  `parent_Account_id` bigint DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `Chart_of_Accounts_ba_tenant_id_5897b45f_fk_MultiSche` (`tenant_id`),
  KEY `Chart_of_Accounts_ba_parent_Account_id_842d01c3_fk_Chart_of_` (`parent_Account_id`),
  CONSTRAINT `Chart_of_Accounts_ba_parent_Account_id_842d01c3_fk_Chart_of_` FOREIGN KEY (`parent_Account_id`) REFERENCES `chart_of_accounts_chartofaccounts` (`id`),
  CONSTRAINT `Chart_of_Accounts_ba_tenant_id_5897b45f_fk_MultiSche` FOREIGN KEY (`tenant_id`) REFERENCES `multischeme_tenant` (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Table structure for table `chart_of_accounts_chartofaccounts`
--

DROP TABLE IF EXISTS `chart_of_accounts_chartofaccounts`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `chart_of_accounts_chartofaccounts` (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `name` varchar(255) NOT NULL,
  `description` longtext,
  `account_type` varchar(11) NOT NULL,
  `account_status` varchar(20) DEFAULT NULL,
  `account_code` varchar(20) NOT NULL,
  `current_balance` decimal(15,2) NOT NULL,
  `created_at` datetime(6) NOT NULL,
  `updated_at` datetime(6) NOT NULL,
  `created_by_id` bigint DEFAULT NULL,
  `parent_id` bigint DEFAULT NULL,
  `tenant_id` int DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `account_code` (`account_code`),
  KEY `Chart_of_Accounts_ch_created_by_id_e2633bc7_fk_Admin_use` (`created_by_id`),
  KEY `Chart_of_Accounts_ch_parent_id_f5748e85_fk_Chart_of_` (`parent_id`),
  KEY `Chart_of_Accounts_ch_tenant_id_678d3fbf_fk_MultiSche` (`tenant_id`),
  CONSTRAINT `Chart_of_Accounts_ch_created_by_id_e2633bc7_fk_Admin_use` FOREIGN KEY (`created_by_id`) REFERENCES `admin_user` (`id`),
  CONSTRAINT `Chart_of_Accounts_ch_parent_id_f5748e85_fk_Chart_of_` FOREIGN KEY (`parent_id`) REFERENCES `chart_of_accounts_chartofaccounts` (`id`),
  CONSTRAINT `Chart_of_Accounts_ch_tenant_id_678d3fbf_fk_MultiSche` FOREIGN KEY (`tenant_id`) REFERENCES `multischeme_tenant` (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Table structure for table `contributions_contribution`
--

DROP TABLE IF EXISTS `contributions_contribution`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `contributions_contribution` (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `month` varchar(20) NOT NULL,
  `year` varchar(4) NOT NULL,
  `employee_amount` decimal(15,2) NOT NULL,
  `employer_amount` decimal(15,2) NOT NULL,
  `retro_employee_amount` decimal(15,2) NOT NULL,
  `retro_employer_amount` decimal(15,2) NOT NULL,
  `contribution_date` date NOT NULL,
  `approved_contribution` tinyint(1) NOT NULL,
  `total_contribution` decimal(15,2) DEFAULT NULL,
  `investment_scheme_id` int DEFAULT NULL,
  `member_id` int NOT NULL,
  PRIMARY KEY (`id`),
  KEY `contributions_contri_investment_scheme_id_bc5761cb_fk_MultiSche` (`investment_scheme_id`),
  KEY `contributions_contri_member_id_87c35e81_fk_contribut` (`member_id`),
  CONSTRAINT `contributions_contri_investment_scheme_id_bc5761cb_fk_MultiSche` FOREIGN KEY (`investment_scheme_id`) REFERENCES `multischeme_investmentscheme` (`id`),
  CONSTRAINT `contributions_contri_member_id_87c35e81_fk_contribut` FOREIGN KEY (`member_id`) REFERENCES `contributions_staffapi` (`Id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Table structure for table `contributions_membership`
--

DROP TABLE IF EXISTS `contributions_membership`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `contributions_membership` (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `total_earnings` decimal(15,2) DEFAULT NULL,
  `estimated_profit` decimal(15,2) DEFAULT NULL,
  `enrolled_at` date NOT NULL,
  `scheme_id` int NOT NULL,
  `tenant_id` int NOT NULL,
  `staff_id` int NOT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `contributions_membership_staff_id_scheme_id_dd6850d1_uniq` (`staff_id`,`scheme_id`),
  KEY `contributions_member_scheme_id_bdc56254_fk_MultiSche` (`scheme_id`),
  KEY `contributions_member_tenant_id_1210f7ea_fk_MultiSche` (`tenant_id`),
  CONSTRAINT `contributions_member_scheme_id_bdc56254_fk_MultiSche` FOREIGN KEY (`scheme_id`) REFERENCES `multischeme_investmentscheme` (`id`),
  CONSTRAINT `contributions_member_staff_id_a2bdb6ef_fk_contribut` FOREIGN KEY (`staff_id`) REFERENCES `contributions_staffapi` (`Id`),
  CONSTRAINT `contributions_member_tenant_id_1210f7ea_fk_MultiSche` FOREIGN KEY (`tenant_id`) REFERENCES `multischeme_tenant` (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Table structure for table `contributions_staffapi`
--

DROP TABLE IF EXISTS `contributions_staffapi`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `contributions_staffapi` (
  `Id` int NOT NULL AUTO_INCREMENT,
  `first_name` varchar(255) DEFAULT NULL,
  `last_name` varchar(255) DEFAULT NULL,
  `staff_number` varchar(20) NOT NULL,
  `date_joined` date NOT NULL,
  `status` varchar(20) DEFAULT NULL,
  `fund_type` varchar(50) NOT NULL,
  `contributions` decimal(15,2) DEFAULT NULL,
  `exited_date` date DEFAULT NULL,
  `exited_flag` tinyint(1) NOT NULL,
  `estimated_profit` decimal(15,2) NOT NULL,
  `actual_amount` decimal(15,2) NOT NULL,
  `subscription_date` date DEFAULT NULL,
  `updated_date` datetime(6) NOT NULL,
  `last_withdrawal_date` datetime(6) DEFAULT NULL,
  `bank_name` varchar(255) DEFAULT NULL,
  `bank_branch` varchar(255) DEFAULT NULL,
  `bank_account_number` varchar(255) DEFAULT NULL,
  `tenant_id` int DEFAULT NULL,
  PRIMARY KEY (`Id`),
  UNIQUE KEY `staff_number` (`staff_number`),
  KEY `contributions_staffa_tenant_id_36f098b8_fk_MultiSche` (`tenant_id`),
  CONSTRAINT `contributions_staffa_tenant_id_36f098b8_fk_MultiSche` FOREIGN KEY (`tenant_id`) REFERENCES `multischeme_tenant` (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Table structure for table `contributions_staffapi_investment_scheme`
--

DROP TABLE IF EXISTS `contributions_staffapi_investment_scheme`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `contributions_staffapi_investment_scheme` (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `staffapi_id` int NOT NULL,
  `investmentscheme_id` int NOT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `contributions_staffapi_i_staffapi_id_investmentsc_672dc06a_uniq` (`staffapi_id`,`investmentscheme_id`),
  KEY `contributions_staffa_investmentscheme_id_547c1c56_fk_MultiSche` (`investmentscheme_id`),
  CONSTRAINT `contributions_staffa_investmentscheme_id_547c1c56_fk_MultiSche` FOREIGN KEY (`investmentscheme_id`) REFERENCES `multischeme_investmentscheme` (`id`),
  CONSTRAINT `contributions_staffa_staffapi_id_307afa99_fk_contribut` FOREIGN KEY (`staffapi_id`) REFERENCES `contributions_staffapi` (`Id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Table structure for table `django_admin_log`
--

DROP TABLE IF EXISTS `django_admin_log`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `django_admin_log` (
  `id` int NOT NULL AUTO_INCREMENT,
  `action_time` datetime(6) NOT NULL,
  `object_id` longtext,
  `object_repr` varchar(200) NOT NULL,
  `action_flag` smallint unsigned NOT NULL,
  `change_message` longtext NOT NULL,
  `content_type_id` int DEFAULT NULL,
  `user_id` bigint NOT NULL,
  PRIMARY KEY (`id`),
  KEY `django_admin_log_content_type_id_c4bce8eb_fk_django_co` (`content_type_id`),
  KEY `django_admin_log_user_id_c564eba6_fk_Admin_user_id` (`user_id`),
  CONSTRAINT `django_admin_log_content_type_id_c4bce8eb_fk_django_co` FOREIGN KEY (`content_type_id`) REFERENCES `django_content_type` (`id`),
  CONSTRAINT `django_admin_log_user_id_c564eba6_fk_Admin_user_id` FOREIGN KEY (`user_id`) REFERENCES `admin_user` (`id`),
  CONSTRAINT `django_admin_log_chk_1` CHECK ((`action_flag` >= 0))
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Table structure for table `django_celery_beat_clockedschedule`
--

DROP TABLE IF EXISTS `django_celery_beat_clockedschedule`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `django_celery_beat_clockedschedule` (
  `id` int NOT NULL AUTO_INCREMENT,
  `clocked_time` datetime(6) NOT NULL,
  PRIMARY KEY (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Table structure for table `django_celery_beat_crontabschedule`
--

DROP TABLE IF EXISTS `django_celery_beat_crontabschedule`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `django_celery_beat_crontabschedule` (
  `id` int NOT NULL AUTO_INCREMENT,
  `minute` varchar(240) NOT NULL,
  `hour` varchar(96) NOT NULL,
  `day_of_week` varchar(64) NOT NULL,
  `day_of_month` varchar(124) NOT NULL,
  `month_of_year` varchar(64) NOT NULL,
  `timezone` varchar(63) NOT NULL,
  PRIMARY KEY (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Table structure for table `django_celery_beat_intervalschedule`
--

DROP TABLE IF EXISTS `django_celery_beat_intervalschedule`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `django_celery_beat_intervalschedule` (
  `id` int NOT NULL AUTO_INCREMENT,
  `every` int NOT NULL,
  `period` varchar(24) NOT NULL,
  PRIMARY KEY (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Table structure for table `django_celery_beat_periodictask`
--

DROP TABLE IF EXISTS `django_celery_beat_periodictask`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `django_celery_beat_periodictask` (
  `id` int NOT NULL AUTO_INCREMENT,
  `name` varchar(200) NOT NULL,
  `task` varchar(200) NOT NULL,
  `args` longtext NOT NULL,
  `kwargs` longtext NOT NULL,
  `queue` varchar(200) DEFAULT NULL,
  `exchange` varchar(200) DEFAULT NULL,
  `routing_key` varchar(200) DEFAULT NULL,
  `expires` datetime(6) DEFAULT NULL,
  `enabled` tinyint(1) NOT NULL,
  `last_run_at` datetime(6) DEFAULT NULL,
  `total_run_count` int unsigned NOT NULL,
  `date_changed` datetime(6) NOT NULL,
  `description` longtext NOT NULL,
  `crontab_id` int DEFAULT NULL,
  `interval_id` int DEFAULT NULL,
  `solar_id` int DEFAULT NULL,
  `one_off` tinyint(1) NOT NULL,
  `start_time` datetime(6) DEFAULT NULL,
  `priority` int unsigned DEFAULT NULL,
  `headers` longtext NOT NULL DEFAULT (_utf8mb3'{}'),
  `clocked_id` int DEFAULT NULL,
  `expire_seconds` int unsigned DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `name` (`name`),
  KEY `django_celery_beat_p_crontab_id_d3cba168_fk_django_ce` (`crontab_id`),
  KEY `django_celery_beat_p_interval_id_a8ca27da_fk_django_ce` (`interval_id`),
  KEY `django_celery_beat_p_solar_id_a87ce72c_fk_django_ce` (`solar_id`),
  KEY `django_celery_beat_p_clocked_id_47a69f82_fk_django_ce` (`clocked_id`),
  CONSTRAINT `django_celery_beat_p_clocked_id_47a69f82_fk_django_ce` FOREIGN KEY (`clocked_id`) REFERENCES `django_celery_beat_clockedschedule` (`id`),
  CONSTRAINT `django_celery_beat_p_crontab_id_d3cba168_fk_django_ce` FOREIGN KEY (`crontab_id`) REFERENCES `django_celery_beat_crontabschedule` (`id`),
  CONSTRAINT `django_celery_beat_p_interval_id_a8ca27da_fk_django_ce` FOREIGN KEY (`interval_id`) REFERENCES `django_celery_beat_intervalschedule` (`id`),
  CONSTRAINT `django_celery_beat_p_solar_id_a87ce72c_fk_django_ce` FOREIGN KEY (`solar_id`) REFERENCES `django_celery_beat_solarschedule` (`id`),
  CONSTRAINT `django_celery_beat_periodictask_chk_1` CHECK ((`total_run_count` >= 0)),
  CONSTRAINT `django_celery_beat_periodictask_chk_2` CHECK ((`priority` >= 0)),
  CONSTRAINT `django_celery_beat_periodictask_chk_3` CHECK ((`expire_seconds` >= 0))
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Table structure for table `django_celery_beat_periodictasks`
--

DROP TABLE IF EXISTS `django_celery_beat_periodictasks`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `django_celery_beat_periodictasks` (
  `ident` smallint NOT NULL,
  `last_update` datetime(6) NOT NULL,
  PRIMARY KEY (`ident`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Table structure for table `django_celery_beat_solarschedule`
--

DROP TABLE IF EXISTS `django_celery_beat_solarschedule`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `django_celery_beat_solarschedule` (
  `id` int NOT NULL AUTO_INCREMENT,
  `event` varchar(24) NOT NULL,
  `latitude` decimal(9,6) NOT NULL,
  `longitude` decimal(9,6) NOT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `django_celery_beat_solar_event_latitude_longitude_ba64999a_uniq` (`event`,`latitude`,`longitude`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Table structure for table `django_celery_results_chordcounter`
--

DROP TABLE IF EXISTS `django_celery_results_chordcounter`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `django_celery_results_chordcounter` (
  `id` int NOT NULL AUTO_INCREMENT,
  `group_id` varchar(255) NOT NULL,
  `sub_tasks` longtext NOT NULL,
  `count` int unsigned NOT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `group_id` (`group_id`),
  CONSTRAINT `django_celery_results_chordcounter_chk_1` CHECK ((`count` >= 0))
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Table structure for table `django_celery_results_groupresult`
--

DROP TABLE IF EXISTS `django_celery_results_groupresult`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `django_celery_results_groupresult` (
  `id` int NOT NULL AUTO_INCREMENT,
  `group_id` varchar(255) NOT NULL,
  `date_created` datetime(6) NOT NULL,
  `date_done` datetime(6) NOT NULL,
  `content_type` varchar(128) NOT NULL,
  `content_encoding` varchar(64) NOT NULL,
  `result` longtext,
  PRIMARY KEY (`id`),
  UNIQUE KEY `group_id` (`group_id`),
  KEY `django_cele_date_cr_bd6c1d_idx` (`date_created`),
  KEY `django_cele_date_do_caae0e_idx` (`date_done`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Table structure for table `django_celery_results_taskresult`
--

DROP TABLE IF EXISTS `django_celery_results_taskresult`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `django_celery_results_taskresult` (
  `id` int NOT NULL AUTO_INCREMENT,
  `task_id` varchar(255) NOT NULL,
  `status` varchar(50) NOT NULL,
  `content_type` varchar(128) NOT NULL,
  `content_encoding` varchar(64) NOT NULL,
  `result` longtext,
  `date_done` datetime(6) NOT NULL,
  `traceback` longtext,
  `meta` longtext,
  `task_args` longtext,
  `task_kwargs` longtext,
  `task_name` varchar(255) DEFAULT NULL,
  `worker` varchar(100) DEFAULT NULL,
  `date_created` datetime(6) NOT NULL,
  `periodic_task_name` varchar(255) DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `task_id` (`task_id`),
  KEY `django_cele_task_na_08aec9_idx` (`task_name`),
  KEY `django_cele_status_9b6201_idx` (`status`),
  KEY `django_cele_worker_d54dd8_idx` (`worker`),
  KEY `django_cele_date_cr_f04a50_idx` (`date_created`),
  KEY `django_cele_date_do_f59aad_idx` (`date_done`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Table structure for table `django_content_type`
--

DROP TABLE IF EXISTS `django_content_type`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `django_content_type` (
  `id` int NOT NULL AUTO_INCREMENT,
  `app_label` varchar(100) NOT NULL,
  `model` varchar(100) NOT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `django_content_type_app_label_model_76bd3d3b_uniq` (`app_label`,`model`)
) ENGINE=InnoDB AUTO_INCREMENT=59 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Table structure for table `django_migrations`
--

DROP TABLE IF EXISTS `django_migrations`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `django_migrations` (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `app` varchar(255) NOT NULL,
  `name` varchar(255) NOT NULL,
  `applied` datetime(6) NOT NULL,
  PRIMARY KEY (`id`)
) ENGINE=InnoDB AUTO_INCREMENT=74 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Table structure for table `django_session`
--

DROP TABLE IF EXISTS `django_session`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `django_session` (
  `session_key` varchar(40) NOT NULL,
  `session_data` longtext NOT NULL,
  `expire_date` datetime(6) NOT NULL,
  PRIMARY KEY (`session_key`),
  KEY `django_session_expire_date_a5c62663` (`expire_date`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Table structure for table `fund_audittrail`
--

DROP TABLE IF EXISTS `fund_audittrail`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `fund_audittrail` (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `action` varchar(10) NOT NULL,
  `model_name` varchar(255) NOT NULL,
  `timestamp` datetime(6) NOT NULL,
  `object_id` varchar(255) NOT NULL,
  `changes` longtext NOT NULL,
  `name` varchar(255) NOT NULL,
  `user_id` bigint DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `Fund_audittrail_user_id_1cd65302_fk_Admin_user_id` (`user_id`),
  CONSTRAINT `Fund_audittrail_user_id_1cd65302_fk_Admin_user_id` FOREIGN KEY (`user_id`) REFERENCES `admin_user` (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Table structure for table `fund_bankinterest`
--

DROP TABLE IF EXISTS `fund_bankinterest`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `fund_bankinterest` (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `bank_name` varchar(20) NOT NULL,
  `branch` varchar(50) NOT NULL,
  `account_number` int unsigned NOT NULL,
  `from_date` date NOT NULL,
  `to_date` date NOT NULL,
  `amount` decimal(15,2) NOT NULL,
  `created_date` date NOT NULL,
  `remarks` varchar(50) NOT NULL,
  `_status` varchar(20) NOT NULL,
  `investment_scheme_id` int DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `Fund_bankinterest_investment_scheme_id_8197a829_fk_MultiSche` (`investment_scheme_id`),
  CONSTRAINT `Fund_bankinterest_investment_scheme_id_8197a829_fk_MultiSche` FOREIGN KEY (`investment_scheme_id`) REFERENCES `multischeme_investmentscheme` (`id`),
  CONSTRAINT `fund_bankinterest_chk_1` CHECK ((`account_number` >= 0))
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Table structure for table `fund_bankinterestrate`
--

DROP TABLE IF EXISTS `fund_bankinterestrate`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `fund_bankinterestrate` (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `bank_name` varchar(100) NOT NULL,
  `interest_rate` decimal(5,2) NOT NULL,
  `effective_date` date NOT NULL,
  PRIMARY KEY (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Table structure for table `fund_banksheet`
--

DROP TABLE IF EXISTS `fund_banksheet`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `fund_banksheet` (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `name` varchar(255) NOT NULL,
  `excel_file` varchar(100) DEFAULT NULL,
  `scheme_id` int DEFAULT NULL,
  `tenant_id` int NOT NULL,
  PRIMARY KEY (`id`),
  KEY `Fund_banksheet_scheme_id_97c0c4b1_fk_MultiSche` (`scheme_id`),
  KEY `Fund_banksheet_tenant_id_75d8791d_fk_MultiScheme_tenant_id` (`tenant_id`),
  CONSTRAINT `Fund_banksheet_scheme_id_97c0c4b1_fk_MultiSche` FOREIGN KEY (`scheme_id`) REFERENCES `multischeme_investmentscheme` (`id`),
  CONSTRAINT `Fund_banksheet_tenant_id_75d8791d_fk_MultiScheme_tenant_id` FOREIGN KEY (`tenant_id`) REFERENCES `multischeme_tenant` (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Table structure for table `fund_delayedinterest`
--

DROP TABLE IF EXISTS `fund_delayedinterest`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `fund_delayedinterest` (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `invoice_number` varchar(8) DEFAULT NULL,
  `principal` decimal(15,2) NOT NULL,
  `created_date` date NOT NULL,
  `remarks` varchar(50) NOT NULL,
  `status` varchar(20) NOT NULL,
  `rate_d_int` decimal(5,2) NOT NULL,
  `interest` decimal(15,2) NOT NULL,
  `period_of_interest_calculation` int unsigned NOT NULL,
  `approved` tinyint(1) NOT NULL,
  `date_paid` datetime(6) DEFAULT NULL,
  `approved_by_id` bigint DEFAULT NULL,
  `investment_scheme_id` int DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `invoice_number` (`invoice_number`),
  KEY `Fund_delayedinterest_approved_by_id_d84b3302_fk_Admin_user_id` (`approved_by_id`),
  KEY `Fund_delayedinterest_investment_scheme_id_994f85c7_fk_MultiSche` (`investment_scheme_id`),
  CONSTRAINT `Fund_delayedinterest_approved_by_id_d84b3302_fk_Admin_user_id` FOREIGN KEY (`approved_by_id`) REFERENCES `admin_user` (`id`),
  CONSTRAINT `Fund_delayedinterest_investment_scheme_id_994f85c7_fk_MultiSche` FOREIGN KEY (`investment_scheme_id`) REFERENCES `multischeme_investmentscheme` (`id`),
  CONSTRAINT `fund_delayedinterest_chk_1` CHECK ((`period_of_interest_calculation` >= 0))
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Table structure for table `fund_investmentdetail`
--

DROP TABLE IF EXISTS `fund_investmentdetail`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `fund_investmentdetail` (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `invoice_number` varchar(8) DEFAULT NULL,
  `investment_type` varchar(50) NOT NULL,
  `account_type` varchar(50) NOT NULL,
  `account_name` varchar(255) NOT NULL,
  `account_number` varchar(255) NOT NULL,
  `principal_amount` decimal(15,2) NOT NULL,
  `interest_percentage` decimal(5,2) NOT NULL,
  `interest_start_date` date NOT NULL,
  `interest_end_date` date NOT NULL,
  `created_date` date NOT NULL,
  `updated_date` datetime(6) NOT NULL,
  `roll_over` tinyint(1) NOT NULL,
  `rollover_count` int NOT NULL,
  `_remaining_days` int unsigned NOT NULL,
  `_status` varchar(20) NOT NULL,
  `approved` tinyint(1) NOT NULL,
  `approval_status` tinyint(1) NOT NULL,
  `closing_amount` decimal(15,2) NOT NULL,
  `termination_status` tinyint(1) NOT NULL,
  `interest_amount` decimal(15,2) NOT NULL,
  `years` decimal(4,2) NOT NULL,
  `compounding_frequency` int unsigned NOT NULL,
  `type_of_tbill` varchar(10) DEFAULT NULL,
  `investment_scheme_id` int DEFAULT NULL,
  `approved_by_id` bigint DEFAULT NULL,
  `approved_date` date DEFAULT NULL,
  `realized_by_id` bigint DEFAULT NULL,
  `realized_date` date DEFAULT NULL,
  `rejected` tinyint(1) NOT NULL,
  `rejected_by_id` bigint DEFAULT NULL,
  `rejected_date` date DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `invoice_number` (`invoice_number`),
  KEY `Fund_investmentdetai_investment_scheme_id_923d2168_fk_MultiSche` (`investment_scheme_id`),
  KEY `Fund_investmentdetail_approved_by_id_b5643440_fk_Admin_user_id` (`approved_by_id`),
  KEY `Fund_investmentdetail_realized_by_id_d62ab263_fk_Admin_user_id` (`realized_by_id`),
  KEY `Fund_investmentdetail_rejected_by_id_f2fbc1b1_fk_Admin_user_id` (`rejected_by_id`),
  CONSTRAINT `Fund_investmentdetai_investment_scheme_id_923d2168_fk_MultiSche` FOREIGN KEY (`investment_scheme_id`) REFERENCES `multischeme_investmentscheme` (`id`),
  CONSTRAINT `Fund_investmentdetail_approved_by_id_b5643440_fk_Admin_user_id` FOREIGN KEY (`approved_by_id`) REFERENCES `admin_user` (`id`),
  CONSTRAINT `Fund_investmentdetail_realized_by_id_d62ab263_fk_Admin_user_id` FOREIGN KEY (`realized_by_id`) REFERENCES `admin_user` (`id`),
  CONSTRAINT `Fund_investmentdetail_rejected_by_id_f2fbc1b1_fk_Admin_user_id` FOREIGN KEY (`rejected_by_id`) REFERENCES `admin_user` (`id`),
  CONSTRAINT `fund_investmentdetail_chk_1` CHECK ((`_remaining_days` >= 0)),
  CONSTRAINT `fund_investmentdetail_chk_2` CHECK ((`compounding_frequency` >= 0))
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Table structure for table `fund_paymentinvoice`
--

DROP TABLE IF EXISTS `fund_paymentinvoice`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `fund_paymentinvoice` (
  `invoice_number` varchar(255) NOT NULL,
  `amount` decimal(15,2) NOT NULL,
  `created_date` datetime(6) DEFAULT NULL,
  `approved` tinyint(1) NOT NULL,
  `paid` tinyint(1) NOT NULL,
  `date_paid` datetime(6) DEFAULT NULL,
  `withholding_tax` decimal(15,2) DEFAULT NULL,
  `debit_account_id` bigint DEFAULT NULL,
  `purchase_order_id` varchar(12) NOT NULL,
  `supplier_id` bigint NOT NULL,
  PRIMARY KEY (`invoice_number`),
  KEY `Fund_paymentinvoice_debit_account_id_39032140_fk_Chart_of_` (`debit_account_id`),
  KEY `Fund_paymentinvoice_purchase_order_id_6b8245e9_fk_Fund_purc` (`purchase_order_id`),
  KEY `Fund_paymentinvoice_supplier_id_f73d8591_fk_Fund_suppliers_id` (`supplier_id`),
  CONSTRAINT `Fund_paymentinvoice_debit_account_id_39032140_fk_Chart_of_` FOREIGN KEY (`debit_account_id`) REFERENCES `chart_of_accounts_chartofaccounts` (`id`),
  CONSTRAINT `Fund_paymentinvoice_purchase_order_id_6b8245e9_fk_Fund_purc` FOREIGN KEY (`purchase_order_id`) REFERENCES `fund_purchaseorder` (`id`),
  CONSTRAINT `Fund_paymentinvoice_supplier_id_f73d8591_fk_Fund_suppliers_id` FOREIGN KEY (`supplier_id`) REFERENCES `fund_suppliers` (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Table structure for table `fund_purchaseorder`
--

DROP TABLE IF EXISTS `fund_purchaseorder`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `fund_purchaseorder` (
  `id` varchar(12) NOT NULL,
  `date_created` datetime(6) NOT NULL,
  `received` tinyint(1) NOT NULL,
  `amount` decimal(15,2) DEFAULT NULL,
  `requisition_id` bigint NOT NULL,
  PRIMARY KEY (`id`),
  KEY `Fund_purchaseorder_requisition_id_b1bf4843_fk_Fund_requ` (`requisition_id`),
  CONSTRAINT `Fund_purchaseorder_requisition_id_b1bf4843_fk_Fund_requ` FOREIGN KEY (`requisition_id`) REFERENCES `fund_requisition` (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Table structure for table `fund_receiveditems`
--

DROP TABLE IF EXISTS `fund_receiveditems`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `fund_receiveditems` (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `total_number_of_items` bigint unsigned DEFAULT NULL,
  `number_of_items_received` bigint unsigned DEFAULT NULL,
  `number_of_items_remaining` bigint unsigned DEFAULT NULL,
  `total_purchase_order_amount` decimal(15,2) DEFAULT NULL,
  `balance` decimal(15,2) DEFAULT NULL,
  `amount_to_pay` decimal(15,2) DEFAULT NULL,
  `purchase_order_id` varchar(12) NOT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `purchase_order_id` (`purchase_order_id`),
  CONSTRAINT `Fund_receiveditems_purchase_order_id_78c23c72_fk_Fund_purc` FOREIGN KEY (`purchase_order_id`) REFERENCES `fund_purchaseorder` (`id`),
  CONSTRAINT `fund_receiveditems_chk_1` CHECK ((`total_number_of_items` >= 0)),
  CONSTRAINT `fund_receiveditems_chk_2` CHECK ((`number_of_items_received` >= 0)),
  CONSTRAINT `fund_receiveditems_chk_3` CHECK ((`number_of_items_remaining` >= 0))
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Table structure for table `fund_requisition`
--

DROP TABLE IF EXISTS `fund_requisition`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `fund_requisition` (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `description` longtext,
  `total_amount` decimal(15,2) NOT NULL,
  `date_created` datetime(6) NOT NULL,
  `approved` tinyint(1) NOT NULL,
  `tax_amount` decimal(15,2) DEFAULT NULL,
  `tenant_id` int NOT NULL,
  `supplier_id` bigint DEFAULT NULL,
  `approved_by_id` bigint DEFAULT NULL,
  `approved_date` date DEFAULT NULL,
  `ready_for_approval` tinyint(1) NOT NULL,
  `rejected` tinyint(1) NOT NULL,
  `rejected_by_id` bigint DEFAULT NULL,
  `rejected_date` date DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `Fund_requisition_supplier_id_0a81e6f6_fk_Fund_suppliers_id` (`supplier_id`),
  KEY `Fund_requisition_tenant_id_c08b56a0_fk_MultiScheme_tenant_id` (`tenant_id`),
  KEY `Fund_requisition_approved_by_id_61841dd5_fk_Admin_user_id` (`approved_by_id`),
  KEY `Fund_requisition_rejected_by_id_6b4bb961_fk_Admin_user_id` (`rejected_by_id`),
  CONSTRAINT `Fund_requisition_approved_by_id_61841dd5_fk_Admin_user_id` FOREIGN KEY (`approved_by_id`) REFERENCES `admin_user` (`id`),
  CONSTRAINT `Fund_requisition_rejected_by_id_6b4bb961_fk_Admin_user_id` FOREIGN KEY (`rejected_by_id`) REFERENCES `admin_user` (`id`),
  CONSTRAINT `Fund_requisition_supplier_id_0a81e6f6_fk_Fund_suppliers_id` FOREIGN KEY (`supplier_id`) REFERENCES `fund_suppliers` (`id`),
  CONSTRAINT `Fund_requisition_tenant_id_c08b56a0_fk_MultiScheme_tenant_id` FOREIGN KEY (`tenant_id`) REFERENCES `multischeme_tenant` (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Table structure for table `fund_requisitionitem`
--

DROP TABLE IF EXISTS `fund_requisitionitem`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `fund_requisitionitem` (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `item_name` varchar(255) NOT NULL,
  `quantity` int DEFAULT NULL,
  `amount` decimal(15,2) NOT NULL,
  `total_cost` decimal(15,2) DEFAULT NULL,
  `date_added` datetime(6) DEFAULT NULL,
  `requisition_id` bigint NOT NULL,
  PRIMARY KEY (`id`),
  KEY `Fund_requisitionitem_requisition_id_60a4ac26_fk_Fund_requ` (`requisition_id`),
  CONSTRAINT `Fund_requisitionitem_requisition_id_60a4ac26_fk_Fund_requ` FOREIGN KEY (`requisition_id`) REFERENCES `fund_requisition` (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Table structure for table `fund_scheduledpaymentdates`
--

DROP TABLE IF EXISTS `fund_scheduledpaymentdates`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `fund_scheduledpaymentdates` (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `day` int unsigned NOT NULL,
  `month` varchar(10) NOT NULL,
  `payout_percentage` decimal(5,2) NOT NULL,
  `approved` tinyint(1) NOT NULL,
  `bank_id` bigint DEFAULT NULL,
  `scheme_id` int NOT NULL,
  `tenant_id` int NOT NULL,
  `active_status` tinyint(1) NOT NULL,
  `last_approved_by_id` bigint DEFAULT NULL,
  `last_approved_date` date DEFAULT NULL,
  `last_pause_date` date DEFAULT NULL,
  `last_paused_by_id` bigint DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `Fund_scheduledpaymen_bank_id_a13fdf35_fk_Chart_of_` (`bank_id`),
  KEY `Fund_scheduledpaymen_scheme_id_35e84177_fk_MultiSche` (`scheme_id`),
  KEY `Fund_scheduledpaymen_tenant_id_0467c424_fk_MultiSche` (`tenant_id`),
  KEY `Fund_scheduledpaymen_last_approved_by_id_ef7c6e5c_fk_Admin_use` (`last_approved_by_id`),
  KEY `Fund_scheduledpaymen_last_paused_by_id_7b66c347_fk_Admin_use` (`last_paused_by_id`),
  CONSTRAINT `Fund_scheduledpaymen_bank_id_a13fdf35_fk_Chart_of_` FOREIGN KEY (`bank_id`) REFERENCES `chart_of_accounts_bankaccount` (`id`),
  CONSTRAINT `Fund_scheduledpaymen_last_approved_by_id_ef7c6e5c_fk_Admin_use` FOREIGN KEY (`last_approved_by_id`) REFERENCES `admin_user` (`id`),
  CONSTRAINT `Fund_scheduledpaymen_last_paused_by_id_7b66c347_fk_Admin_use` FOREIGN KEY (`last_paused_by_id`) REFERENCES `admin_user` (`id`),
  CONSTRAINT `Fund_scheduledpaymen_scheme_id_35e84177_fk_MultiSche` FOREIGN KEY (`scheme_id`) REFERENCES `multischeme_investmentscheme` (`id`),
  CONSTRAINT `Fund_scheduledpaymen_tenant_id_0467c424_fk_MultiSche` FOREIGN KEY (`tenant_id`) REFERENCES `multischeme_tenant` (`id`),
  CONSTRAINT `fund_scheduledpaymentdates_chk_1` CHECK ((`day` >= 0))
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Table structure for table `fund_suppliers`
--

DROP TABLE IF EXISTS `fund_suppliers`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `fund_suppliers` (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `name` varchar(255) NOT NULL,
  `bank` varchar(255) DEFAULT NULL,
  `account_number` varchar(20) DEFAULT NULL,
  `email` varchar(254) DEFAULT NULL,
  `phone` varchar(12) DEFAULT NULL,
  `address` varchar(255) NOT NULL,
  `branch` varchar(255) DEFAULT NULL,
  `date_added` datetime(6) DEFAULT NULL,
  `tenant_id` int NOT NULL,
  PRIMARY KEY (`id`),
  KEY `Fund_suppliers_tenant_id_46689df0_fk_MultiScheme_tenant_id` (`tenant_id`),
  CONSTRAINT `Fund_suppliers_tenant_id_46689df0_fk_MultiScheme_tenant_id` FOREIGN KEY (`tenant_id`) REFERENCES `multischeme_tenant` (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Table structure for table `loan_loanaccountmapping`
--

DROP TABLE IF EXISTS `loan_loanaccountmapping`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `loan_loanaccountmapping` (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `name` varchar(100) NOT NULL,
  `created_on` datetime(6) DEFAULT NULL,
  `updated_on` datetime(6) NOT NULL,
  `created_by_id` bigint DEFAULT NULL,
  `credit_acc_id` bigint NOT NULL,
  `debit_acc_id` bigint NOT NULL,
  `tenant_id` int NOT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `unique_mapping_per_tenant` (`tenant_id`,`name`),
  KEY `Loan_loanaccountmapping_created_by_id_64f40fe5_fk_Admin_user_id` (`created_by_id`),
  KEY `Loan_loanaccountmapp_credit_acc_id_bc22af80_fk_Chart_of_` (`credit_acc_id`),
  KEY `Loan_loanaccountmapp_debit_acc_id_461c47b0_fk_Chart_of_` (`debit_acc_id`),
  CONSTRAINT `Loan_loanaccountmapp_credit_acc_id_bc22af80_fk_Chart_of_` FOREIGN KEY (`credit_acc_id`) REFERENCES `chart_of_accounts_chartofaccounts` (`id`),
  CONSTRAINT `Loan_loanaccountmapp_debit_acc_id_461c47b0_fk_Chart_of_` FOREIGN KEY (`debit_acc_id`) REFERENCES `chart_of_accounts_chartofaccounts` (`id`),
  CONSTRAINT `Loan_loanaccountmapp_tenant_id_5d86fa3e_fk_MultiSche` FOREIGN KEY (`tenant_id`) REFERENCES `multischeme_tenant` (`id`),
  CONSTRAINT `Loan_loanaccountmapping_created_by_id_64f40fe5_fk_Admin_user_id` FOREIGN KEY (`created_by_id`) REFERENCES `admin_user` (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Table structure for table `loan_loanamortizationschedule`
--

DROP TABLE IF EXISTS `loan_loanamortizationschedule`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `loan_loanamortizationschedule` (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `installment_number` int unsigned NOT NULL,
  `installment_date` date NOT NULL,
  `principal_component` decimal(12,2) NOT NULL,
  `interest_component` decimal(12,2) NOT NULL,
  `total_installment_amount` decimal(12,2) NOT NULL,
  `remaining_balance` decimal(12,2) NOT NULL,
  `is_paid` tinyint(1) NOT NULL,
  `payment_status` varchar(10) NOT NULL,
  `created_at` date NOT NULL,
  `tenant_id` int NOT NULL,
  `user_id` bigint NOT NULL,
  `loan_id` bigint NOT NULL,
  PRIMARY KEY (`id`),
  KEY `Loan_loanamortizatio_tenant_id_da4f2ea9_fk_MultiSche` (`tenant_id`),
  KEY `Loan_loanamortizatio_user_id_4d7a4ba0_fk_Member_me` (`user_id`),
  KEY `Loan_loanamortizatio_loan_id_0ebd70c2_fk_Loan_loan` (`loan_id`),
  CONSTRAINT `Loan_loanamortizatio_loan_id_0ebd70c2_fk_Loan_loan` FOREIGN KEY (`loan_id`) REFERENCES `loan_loanapplication` (`id`),
  CONSTRAINT `Loan_loanamortizatio_tenant_id_da4f2ea9_fk_MultiSche` FOREIGN KEY (`tenant_id`) REFERENCES `multischeme_tenant` (`id`),
  CONSTRAINT `Loan_loanamortizatio_user_id_4d7a4ba0_fk_Member_me` FOREIGN KEY (`user_id`) REFERENCES `member_member` (`id`),
  CONSTRAINT `loan_loanamortizationschedule_chk_1` CHECK ((`installment_number` >= 0))
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Table structure for table `loan_loanapplication`
--

DROP TABLE IF EXISTS `loan_loanapplication`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `loan_loanapplication` (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `amount_requested` decimal(12,2) NOT NULL,
  `interest_amount` decimal(12,2) NOT NULL,
  `purpose` longtext NOT NULL,
  `status` varchar(10) NOT NULL,
  `is_loan_fully_paid` tinyint(1) NOT NULL,
  `application_date` datetime(6) NOT NULL,
  `approved` tinyint(1) NOT NULL,
  `approval_date` datetime(6) DEFAULT NULL,
  `disbursed` tinyint(1) NOT NULL,
  `disbursement_date` date DEFAULT NULL,
  `rejected` tinyint(1) NOT NULL,
  `rejected_date` date DEFAULT NULL,
  `repayment_due_date` date DEFAULT NULL,
  `interest_rate` decimal(5,2) DEFAULT NULL,
  `tenure_months` int unsigned NOT NULL,
  `monthly_installments` decimal(12,2) DEFAULT NULL,
  `total_amount_paid` decimal(12,2) DEFAULT NULL,
  `note` longtext,
  `approved_by_id` bigint DEFAULT NULL,
  `rejected_by_id` bigint DEFAULT NULL,
  `tenant_id` int NOT NULL,
  `user_id` bigint NOT NULL,
  `loan_type_id` bigint DEFAULT NULL,
  `accrued_interest_to_date` decimal(12,2) NOT NULL,
  `disbursed_by_id` bigint DEFAULT NULL,
  `last_interest_accrual_date` date DEFAULT NULL,
  `remaining_principal` decimal(12,2) DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `Loan_loanapplication_loan_type_id_72b4fa0e_fk_Loan_loantype_id` (`loan_type_id`),
  KEY `Loan_loanapplication_approved_by_id_d80f771d_fk_Admin_user_id` (`approved_by_id`),
  KEY `Loan_loanapplication_rejected_by_id_54ff0de3_fk_Admin_user_id` (`rejected_by_id`),
  KEY `Loan_loanapplication_tenant_id_e91defbb_fk_MultiScheme_tenant_id` (`tenant_id`),
  KEY `Loan_loanapplication_user_id_d0ac6cf2_fk_Member_member_id` (`user_id`),
  KEY `Loan_loanapplication_disbursed_by_id_457065a5_fk_Admin_user_id` (`disbursed_by_id`),
  CONSTRAINT `Loan_loanapplication_approved_by_id_d80f771d_fk_Admin_user_id` FOREIGN KEY (`approved_by_id`) REFERENCES `admin_user` (`id`),
  CONSTRAINT `Loan_loanapplication_disbursed_by_id_457065a5_fk_Admin_user_id` FOREIGN KEY (`disbursed_by_id`) REFERENCES `admin_user` (`id`),
  CONSTRAINT `Loan_loanapplication_loan_type_id_72b4fa0e_fk_Loan_loantype_id` FOREIGN KEY (`loan_type_id`) REFERENCES `loan_loantype` (`id`),
  CONSTRAINT `Loan_loanapplication_rejected_by_id_54ff0de3_fk_Admin_user_id` FOREIGN KEY (`rejected_by_id`) REFERENCES `admin_user` (`id`),
  CONSTRAINT `Loan_loanapplication_tenant_id_e91defbb_fk_MultiScheme_tenant_id` FOREIGN KEY (`tenant_id`) REFERENCES `multischeme_tenant` (`id`),
  CONSTRAINT `Loan_loanapplication_user_id_d0ac6cf2_fk_Member_member_id` FOREIGN KEY (`user_id`) REFERENCES `member_member` (`id`),
  CONSTRAINT `loan_loanapplication_chk_1` CHECK ((`tenure_months` >= 0))
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Table structure for table `loan_loanrepayment`
--

DROP TABLE IF EXISTS `loan_loanrepayment`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `loan_loanrepayment` (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `date_paid` date NOT NULL,
  `principal_paid` decimal(12,2) NOT NULL,
  `interest_paid` decimal(12,2) NOT NULL,
  `is_full_payment` tinyint(1) NOT NULL,
  `payment_period` date DEFAULT NULL,
  `payment_type` varchar(20) NOT NULL,
  `created_at` datetime(6) NOT NULL,
  `loan_id` bigint NOT NULL,
  `tenant_id` int NOT NULL,
  `user_id` bigint DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `Loan_loanrepayment_loan_id_41f89a65_fk_Loan_loanapplication_id` (`loan_id`),
  KEY `Loan_loanrepayment_tenant_id_412f66e0_fk_MultiScheme_tenant_id` (`tenant_id`),
  KEY `Loan_loanrepayment_user_id_5b3a4e42_fk_Admin_user_id` (`user_id`),
  CONSTRAINT `Loan_loanrepayment_loan_id_41f89a65_fk_Loan_loanapplication_id` FOREIGN KEY (`loan_id`) REFERENCES `loan_loanapplication` (`id`),
  CONSTRAINT `Loan_loanrepayment_tenant_id_412f66e0_fk_MultiScheme_tenant_id` FOREIGN KEY (`tenant_id`) REFERENCES `multischeme_tenant` (`id`),
  CONSTRAINT `Loan_loanrepayment_user_id_5b3a4e42_fk_Admin_user_id` FOREIGN KEY (`user_id`) REFERENCES `admin_user` (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Table structure for table `loan_loantopup`
--

DROP TABLE IF EXISTS `loan_loantopup`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `loan_loantopup` (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `topup_amount` decimal(12,2) NOT NULL,
  `disbursed_amount` decimal(12,2) NOT NULL,
  `new_tenure_months` int unsigned NOT NULL,
  `requested_at` datetime(6) NOT NULL,
  `disbursed` tinyint(1) NOT NULL,
  `approved` tinyint(1) NOT NULL,
  `rejected` tinyint(1) NOT NULL,
  `approved_at` datetime(6) DEFAULT NULL,
  `status` varchar(10) NOT NULL,
  `note` longtext,
  `approved_by_id` bigint DEFAULT NULL,
  `loan_id` bigint NOT NULL,
  `tenant_id` int NOT NULL,
  `user_id` bigint NOT NULL,
  `disbursed_at` datetime(6) DEFAULT NULL,
  `disbursed_by_id` bigint DEFAULT NULL,
  `rejected_at` datetime(6) DEFAULT NULL,
  `rejected_by_id` bigint DEFAULT NULL,
  `topup_purpose` longtext,
  `topup_reason` longtext,
  PRIMARY KEY (`id`),
  KEY `Loan_loantopup_approved_by_id_bc4535b8_fk_Admin_user_id` (`approved_by_id`),
  KEY `Loan_loantopup_loan_id_9a6ab011_fk_Loan_loanapplication_id` (`loan_id`),
  KEY `Loan_loantopup_tenant_id_fd752eb6_fk_MultiScheme_tenant_id` (`tenant_id`),
  KEY `Loan_loantopup_user_id_7a55341a_fk_Member_member_id` (`user_id`),
  KEY `Loan_loantopup_disbursed_by_id_5ba99a61_fk_Admin_user_id` (`disbursed_by_id`),
  KEY `Loan_loantopup_rejected_by_id_f0d540be_fk_Admin_user_id` (`rejected_by_id`),
  CONSTRAINT `Loan_loantopup_approved_by_id_bc4535b8_fk_Admin_user_id` FOREIGN KEY (`approved_by_id`) REFERENCES `admin_user` (`id`),
  CONSTRAINT `Loan_loantopup_disbursed_by_id_5ba99a61_fk_Admin_user_id` FOREIGN KEY (`disbursed_by_id`) REFERENCES `admin_user` (`id`),
  CONSTRAINT `Loan_loantopup_loan_id_9a6ab011_fk_Loan_loanapplication_id` FOREIGN KEY (`loan_id`) REFERENCES `loan_loanapplication` (`id`),
  CONSTRAINT `Loan_loantopup_rejected_by_id_f0d540be_fk_Admin_user_id` FOREIGN KEY (`rejected_by_id`) REFERENCES `admin_user` (`id`),
  CONSTRAINT `Loan_loantopup_tenant_id_fd752eb6_fk_MultiScheme_tenant_id` FOREIGN KEY (`tenant_id`) REFERENCES `multischeme_tenant` (`id`),
  CONSTRAINT `Loan_loantopup_user_id_7a55341a_fk_Member_member_id` FOREIGN KEY (`user_id`) REFERENCES `member_member` (`id`),
  CONSTRAINT `loan_loantopup_chk_1` CHECK ((`new_tenure_months` >= 0))
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Table structure for table `loan_loantype`
--

DROP TABLE IF EXISTS `loan_loantype`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `loan_loantype` (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `name` varchar(50) NOT NULL,
  `description` longtext NOT NULL,
  `minimum_year` int unsigned NOT NULL,
  `minimum_contribution_amount` decimal(12,2) NOT NULL,
  `requires_membership` tinyint(1) NOT NULL,
  `min_amount` decimal(12,2) NOT NULL,
  `max_amount` decimal(12,2) NOT NULL,
  `loan_interest_rate` decimal(5,2) NOT NULL,
  `interest_calculation_type` varchar(8) NOT NULL,
  `loan_fee_percentage` decimal(5,2) NOT NULL,
  `late_payment_penalty` decimal(5,2) NOT NULL,
  `created_at` datetime(6) NOT NULL,
  `tenant_id` int NOT NULL,
  PRIMARY KEY (`id`),
  KEY `Loan_loantype_tenant_id_2676734f_fk_MultiScheme_tenant_id` (`tenant_id`),
  CONSTRAINT `Loan_loantype_tenant_id_2676734f_fk_MultiScheme_tenant_id` FOREIGN KEY (`tenant_id`) REFERENCES `multischeme_tenant` (`id`),
  CONSTRAINT `loan_loantype_chk_1` CHECK ((`minimum_year` >= 0))
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Table structure for table `member_exitapproval`
--

DROP TABLE IF EXISTS `member_exitapproval`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `member_exitapproval` (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `reason` varchar(500) NOT NULL,
  `application_date` datetime(6) NOT NULL,
  `approval_date` datetime(6) DEFAULT NULL,
  `approved` tinyint(1) NOT NULL,
  `scheme_id` int NOT NULL,
  `staff_id` int NOT NULL,
  `tenant_id` int NOT NULL,
  `member_id` bigint NOT NULL,
  PRIMARY KEY (`id`),
  KEY `Member_exitapproval_scheme_id_4c53f9c8_fk_MultiSche` (`scheme_id`),
  KEY `Member_exitapproval_staff_id_5428a04f_fk_contribut` (`staff_id`),
  KEY `Member_exitapproval_tenant_id_d633c010_fk_MultiScheme_tenant_id` (`tenant_id`),
  KEY `Member_exitapproval_member_id_0b10cf8c_fk_Member_member_id` (`member_id`),
  CONSTRAINT `Member_exitapproval_member_id_0b10cf8c_fk_Member_member_id` FOREIGN KEY (`member_id`) REFERENCES `member_member` (`id`),
  CONSTRAINT `Member_exitapproval_scheme_id_4c53f9c8_fk_MultiSche` FOREIGN KEY (`scheme_id`) REFERENCES `multischeme_investmentscheme` (`id`),
  CONSTRAINT `Member_exitapproval_staff_id_5428a04f_fk_contribut` FOREIGN KEY (`staff_id`) REFERENCES `contributions_staffapi` (`Id`),
  CONSTRAINT `Member_exitapproval_tenant_id_d633c010_fk_MultiScheme_tenant_id` FOREIGN KEY (`tenant_id`) REFERENCES `multischeme_tenant` (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Table structure for table `member_member`
--

DROP TABLE IF EXISTS `member_member`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `member_member` (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `staff_id` int unsigned DEFAULT NULL,
  `tel_number` varchar(10) NOT NULL,
  `address` varchar(50) DEFAULT NULL,
  `date_of_birth` date DEFAULT NULL,
  `nationality` varchar(50) DEFAULT NULL,
  `marital_status` varchar(50) DEFAULT NULL,
  `gender` varchar(10) NOT NULL,
  `employment_date` date DEFAULT NULL,
  `department` varchar(200) DEFAULT NULL,
  `job_title` varchar(200) DEFAULT NULL,
  `registration_date` datetime(6) DEFAULT NULL,
  `scheme_approval` tinyint(1) NOT NULL,
  `image` varchar(100) DEFAULT NULL,
  `investment_scheme_id` int DEFAULT NULL,
  `tenant_id` int DEFAULT NULL,
  `user_id` bigint NOT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `user_id` (`user_id`),
  UNIQUE KEY `staff_id` (`staff_id`),
  KEY `Member_member_investment_scheme_id_08d1934e_fk_MultiSche` (`investment_scheme_id`),
  KEY `Member_member_tenant_id_8f51ed5f_fk_MultiScheme_tenant_id` (`tenant_id`),
  CONSTRAINT `Member_member_investment_scheme_id_08d1934e_fk_MultiSche` FOREIGN KEY (`investment_scheme_id`) REFERENCES `multischeme_investmentscheme` (`id`),
  CONSTRAINT `Member_member_tenant_id_8f51ed5f_fk_MultiScheme_tenant_id` FOREIGN KEY (`tenant_id`) REFERENCES `multischeme_tenant` (`id`),
  CONSTRAINT `Member_member_user_id_e7b383f1_fk_Admin_user_id` FOREIGN KEY (`user_id`) REFERENCES `admin_user` (`id`),
  CONSTRAINT `member_member_chk_1` CHECK ((`staff_id` >= 0))
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Table structure for table `member_schemeapproval`
--

DROP TABLE IF EXISTS `member_schemeapproval`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `member_schemeapproval` (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `approval_date` datetime(6) DEFAULT NULL,
  `application_date` datetime(6) DEFAULT NULL,
  `approved_by_hr` tinyint(1) NOT NULL,
  `document` varchar(100) DEFAULT NULL,
  `member_id` bigint NOT NULL,
  `scheme_id` int NOT NULL,
  `staff_id` int NOT NULL,
  `tenant_id` int NOT NULL,
  PRIMARY KEY (`id`),
  KEY `Member_schemeapproval_member_id_91c918f3_fk_Member_member_id` (`member_id`),
  KEY `Member_schemeapprova_scheme_id_427b71cd_fk_MultiSche` (`scheme_id`),
  KEY `Member_schemeapprova_staff_id_7e24d9c8_fk_contribut` (`staff_id`),
  KEY `Member_schemeapprova_tenant_id_72628a45_fk_MultiSche` (`tenant_id`),
  CONSTRAINT `Member_schemeapprova_scheme_id_427b71cd_fk_MultiSche` FOREIGN KEY (`scheme_id`) REFERENCES `multischeme_investmentscheme` (`id`),
  CONSTRAINT `Member_schemeapprova_staff_id_7e24d9c8_fk_contribut` FOREIGN KEY (`staff_id`) REFERENCES `contributions_staffapi` (`Id`),
  CONSTRAINT `Member_schemeapprova_tenant_id_72628a45_fk_MultiSche` FOREIGN KEY (`tenant_id`) REFERENCES `multischeme_tenant` (`id`),
  CONSTRAINT `Member_schemeapproval_member_id_91c918f3_fk_Member_member_id` FOREIGN KEY (`member_id`) REFERENCES `member_member` (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Table structure for table `member_withdrawalbatch`
--

DROP TABLE IF EXISTS `member_withdrawalbatch`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `member_withdrawalbatch` (
  `id` varchar(12) NOT NULL,
  `mode_of_payment` varchar(255) DEFAULT NULL,
  `date_created` datetime(6) NOT NULL,
  `last_updated` datetime(6) NOT NULL,
  `first_approval` tinyint(1) NOT NULL,
  `second_approval` tinyint(1) NOT NULL,
  `third_approval` tinyint(1) NOT NULL,
  `fourth_approval` tinyint(1) NOT NULL,
  `bank_file` varchar(100) DEFAULT NULL,
  `bank_id` bigint DEFAULT NULL,
  `scheme_id` int NOT NULL,
  `tenant_id` int NOT NULL,
  PRIMARY KEY (`id`),
  KEY `Member_withdrawalbat_bank_id_fd37170f_fk_Chart_of_` (`bank_id`),
  KEY `Member_withdrawalbat_scheme_id_027df22c_fk_MultiSche` (`scheme_id`),
  KEY `Member_withdrawalbat_tenant_id_f9f8b7c7_fk_MultiSche` (`tenant_id`),
  CONSTRAINT `Member_withdrawalbat_bank_id_fd37170f_fk_Chart_of_` FOREIGN KEY (`bank_id`) REFERENCES `chart_of_accounts_bankaccount` (`id`),
  CONSTRAINT `Member_withdrawalbat_scheme_id_027df22c_fk_MultiSche` FOREIGN KEY (`scheme_id`) REFERENCES `multischeme_investmentscheme` (`id`),
  CONSTRAINT `Member_withdrawalbat_tenant_id_f9f8b7c7_fk_MultiSche` FOREIGN KEY (`tenant_id`) REFERENCES `multischeme_tenant` (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Table structure for table `multischeme_investmentscheme`
--

DROP TABLE IF EXISTS `multischeme_investmentscheme`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `multischeme_investmentscheme` (
  `id` int NOT NULL AUTO_INCREMENT,
  `code` varchar(15) NOT NULL,
  `name` varchar(50) DEFAULT NULL,
  `delayed_int` varchar(3) DEFAULT NULL,
  `bank_int` varchar(3) DEFAULT NULL,
  `distribution_percentage` decimal(5,2) DEFAULT NULL,
  `eligibility_criteria_months` int DEFAULT NULL,
  `description` longtext,
  `created_date` datetime(6) NOT NULL,
  `updated_date` datetime(6) NOT NULL,
  `administrative_costs_percentage` decimal(5,2) DEFAULT NULL,
  `approved` tinyint(1) NOT NULL,
  `tenant_id` int NOT NULL,
  `approved_by_id` bigint DEFAULT NULL,
  `approved_date` date DEFAULT NULL,
  `rejected` tinyint(1) NOT NULL,
  `rejected_by_id` bigint DEFAULT NULL,
  `rejected_date` date DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `MultiScheme_investme_approved_by_id_a49f6d72_fk_Admin_use` (`approved_by_id`),
  KEY `MultiScheme_investme_rejected_by_id_382ce950_fk_Admin_use` (`rejected_by_id`),
  KEY `MultiScheme_investme_tenant_id_9e56d92b_fk_MultiSche` (`tenant_id`),
  CONSTRAINT `MultiScheme_investme_approved_by_id_a49f6d72_fk_Admin_use` FOREIGN KEY (`approved_by_id`) REFERENCES `admin_user` (`id`),
  CONSTRAINT `MultiScheme_investme_rejected_by_id_382ce950_fk_Admin_use` FOREIGN KEY (`rejected_by_id`) REFERENCES `admin_user` (`id`),
  CONSTRAINT `MultiScheme_investme_tenant_id_9e56d92b_fk_MultiSche` FOREIGN KEY (`tenant_id`) REFERENCES `multischeme_tenant` (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Table structure for table `multischeme_schemesettings`
--

DROP TABLE IF EXISTS `multischeme_schemesettings`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `multischeme_schemesettings` (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `contribution_day` smallint unsigned DEFAULT NULL,
  `grace_period_contribution` smallint unsigned DEFAULT NULL,
  `delayed_interest_rate` decimal(5,2) DEFAULT NULL,
  `period_of_delayed_calculation` int unsigned DEFAULT NULL,
  `investment_scheme_id` int NOT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `investment_scheme_id` (`investment_scheme_id`),
  CONSTRAINT `MultiScheme_schemese_investment_scheme_id_c75ac2d4_fk_MultiSche` FOREIGN KEY (`investment_scheme_id`) REFERENCES `multischeme_investmentscheme` (`id`),
  CONSTRAINT `multischeme_schemesettings_chk_1` CHECK ((`contribution_day` >= 0)),
  CONSTRAINT `multischeme_schemesettings_chk_2` CHECK ((`grace_period_contribution` >= 0)),
  CONSTRAINT `multischeme_schemesettings_chk_3` CHECK ((`period_of_delayed_calculation` >= 0))
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Table structure for table `multischeme_tenant`
--

DROP TABLE IF EXISTS `multischeme_tenant`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `multischeme_tenant` (
  `id` int NOT NULL AUTO_INCREMENT,
  `name` varchar(50) DEFAULT NULL,
  `api_endpoint_member` varchar(200) DEFAULT NULL,
  `api_endpoint_contribution` varchar(200) DEFAULT NULL,
  `tel_number` varchar(15) DEFAULT NULL,
  `email` varchar(254) DEFAULT NULL,
  `address` varchar(100) DEFAULT NULL,
  `created_date` datetime(6) NOT NULL,
  `updated_date` datetime(6) NOT NULL,
  `company_code` varchar(10) NOT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `company_code` (`company_code`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Table structure for table `multischeme_tenanteventnotification`
--

DROP TABLE IF EXISTS `multischeme_tenanteventnotification`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `multischeme_tenanteventnotification` (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `event` varchar(255) NOT NULL,
  `date_assigned` datetime(6) DEFAULT NULL,
  `staff_id` bigint DEFAULT NULL,
  `tenant_id` int NOT NULL,
  PRIMARY KEY (`id`),
  KEY `MultiScheme_tenantev_staff_id_b1e0e3d1_fk_Admin_use` (`staff_id`),
  KEY `MultiScheme_tenantev_tenant_id_b789c750_fk_MultiSche` (`tenant_id`),
  CONSTRAINT `MultiScheme_tenantev_staff_id_b1e0e3d1_fk_Admin_use` FOREIGN KEY (`staff_id`) REFERENCES `admin_user` (`id`),
  CONSTRAINT `MultiScheme_tenantev_tenant_id_b789c750_fk_MultiSche` FOREIGN KEY (`tenant_id`) REFERENCES `multischeme_tenant` (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Table structure for table `payments_transaction`
--

DROP TABLE IF EXISTS `payments_transaction`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `payments_transaction` (
  `id` varchar(12) NOT NULL,
  `transaction_date` datetime(6) DEFAULT NULL,
  `transaction_type` varchar(20) NOT NULL,
  `payment_method` varchar(20) NOT NULL,
  `amount` decimal(15,2) NOT NULL,
  `reference` longtext,
  `status` varchar(20) NOT NULL,
  `scheme_id` int NOT NULL,
  `staff_id` int DEFAULT NULL,
  `tenant_id` int DEFAULT NULL,
  `withdrawal_request_id` varchar(12) DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `Payments_transaction_scheme_id_1523430d_fk_MultiSche` (`scheme_id`),
  KEY `Payments_transaction_staff_id_e4448e92_fk_contribut` (`staff_id`),
  KEY `Payments_transaction_tenant_id_e48f738c_fk_MultiScheme_tenant_id` (`tenant_id`),
  KEY `Payments_transaction_withdrawal_request_i_00c55ff1_fk_Payments_` (`withdrawal_request_id`),
  KEY `Payments_transaction_status_63e28794` (`status`),
  KEY `Payments_tr_transac_7988fd_idx` (`transaction_date`),
  KEY `Payments_tr_status_3f22f8_idx` (`status`),
  CONSTRAINT `Payments_transaction_scheme_id_1523430d_fk_MultiSche` FOREIGN KEY (`scheme_id`) REFERENCES `multischeme_investmentscheme` (`id`),
  CONSTRAINT `Payments_transaction_staff_id_e4448e92_fk_contribut` FOREIGN KEY (`staff_id`) REFERENCES `contributions_staffapi` (`Id`),
  CONSTRAINT `Payments_transaction_tenant_id_e48f738c_fk_MultiScheme_tenant_id` FOREIGN KEY (`tenant_id`) REFERENCES `multischeme_tenant` (`id`),
  CONSTRAINT `Payments_transaction_withdrawal_request_i_00c55ff1_fk_Payments_` FOREIGN KEY (`withdrawal_request_id`) REFERENCES `payments_withdrawalrequest` (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Table structure for table `payments_withdrawalrequest`
--

DROP TABLE IF EXISTS `payments_withdrawalrequest`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `payments_withdrawalrequest` (
  `id` varchar(12) NOT NULL,
  `amount` decimal(8,2) NOT NULL,
  `first_approval` tinyint(1) NOT NULL,
  `second_approval` tinyint(1) NOT NULL,
  `third_approval` tinyint(1) NOT NULL,
  `fourth_approval` tinyint(1) NOT NULL,
  `request_date` datetime(6) DEFAULT NULL,
  `approval_date` datetime(6) DEFAULT NULL,
  `parent_batch_id` varchar(12) DEFAULT NULL,
  `scheme_id` int DEFAULT NULL,
  `staff_id` int NOT NULL,
  `tenant_id` int NOT NULL,
  PRIMARY KEY (`id`),
  KEY `Payments_withdrawalr_parent_batch_id_2e804505_fk_Member_wi` (`parent_batch_id`),
  KEY `Payments_withdrawalr_scheme_id_7f3cd780_fk_MultiSche` (`scheme_id`),
  KEY `Payments_withdrawalr_staff_id_60b17a30_fk_contribut` (`staff_id`),
  KEY `Payments_wi_request_e81d0d_idx` (`request_date`),
  KEY `Payments_wi_first_a_ccf680_idx` (`first_approval`,`second_approval`,`third_approval`,`fourth_approval`),
  KEY `Payments_wi_tenant__3edf30_idx` (`tenant_id`,`staff_id`),
  CONSTRAINT `Payments_withdrawalr_parent_batch_id_2e804505_fk_Member_wi` FOREIGN KEY (`parent_batch_id`) REFERENCES `member_withdrawalbatch` (`id`),
  CONSTRAINT `Payments_withdrawalr_scheme_id_7f3cd780_fk_MultiSche` FOREIGN KEY (`scheme_id`) REFERENCES `multischeme_investmentscheme` (`id`),
  CONSTRAINT `Payments_withdrawalr_staff_id_60b17a30_fk_contribut` FOREIGN KEY (`staff_id`) REFERENCES `contributions_staffapi` (`Id`),
  CONSTRAINT `Payments_withdrawalr_tenant_id_ca3cfd6b_fk_MultiSche` FOREIGN KEY (`tenant_id`) REFERENCES `multischeme_tenant` (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
/*!40103 SET TIME_ZONE=@OLD_TIME_ZONE */;

/*!40101 SET SQL_MODE=@OLD_SQL_MODE */;
/*!40014 SET FOREIGN_KEY_CHECKS=@OLD_FOREIGN_KEY_CHECKS */;
/*!40014 SET UNIQUE_CHECKS=@OLD_UNIQUE_CHECKS */;
/*!40101 SET CHARACTER_SET_CLIENT=@OLD_CHARACTER_SET_CLIENT */;
/*!40101 SET CHARACTER_SET_RESULTS=@OLD_CHARACTER_SET_RESULTS */;
/*!40101 SET COLLATION_CONNECTION=@OLD_COLLATION_CONNECTION */;
/*!40111 SET SQL_NOTES=@OLD_SQL_NOTES */;

-- Dump completed on 2025-08-19 10:44:25
