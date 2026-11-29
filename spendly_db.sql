-- phpMyAdmin SQL Dump
-- version 5.2.0
-- https://www.phpmyadmin.net/
--
-- Host: localhost:3306
-- Generation Time: Nov 29, 2026 at 12:56 PM
-- Server version: 8.0.30
-- PHP Version: 8.1.10

SET SQL_MODE = "NO_AUTO_VALUE_ON_ZERO";
START TRANSACTION;
SET time_zone = "+00:00";


/*!40101 SET @OLD_CHARACTER_SET_CLIENT=@@CHARACTER_SET_CLIENT */;
/*!40101 SET @OLD_CHARACTER_SET_RESULTS=@@CHARACTER_SET_RESULTS */;
/*!40101 SET @OLD_COLLATION_CONNECTION=@@COLLATION_CONNECTION */;
/*!40101 SET NAMES utf8mb4 */;

--
-- Database: `spendly_db`
--

-- --------------------------------------------------------

--
-- Table structure for table `app_settings`
--

CREATE TABLE `app_settings` (
  `id` tinyint UNSIGNED NOT NULL DEFAULT '1',
  `user_name` varchar(100) COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'Pengguna',
  `currency_code` char(3) COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'IDR',
  `currency_symbol` varchar(10) COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'Rp',
  `allocation_mode` enum('percentage','nominal') COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'percentage',
  `emergency_target` bigint UNSIGNED NOT NULL DEFAULT '0',
  `is_dark_mode` tinyint(1) NOT NULL DEFAULT '0',
  `onboarding_completed` tinyint(1) NOT NULL DEFAULT '0',
  `updated_at` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
) ;

--
-- Dumping data for table `app_settings`
--

INSERT INTO `app_settings` (`id`, `user_name`, `currency_code`, `currency_symbol`, `allocation_mode`, `emergency_target`, `is_dark_mode`, `onboarding_completed`, `updated_at`) VALUES
(1, 'nana', 'IDR', 'Rp', 'percentage', 10000000, 0, 1, '2026-11-29 19:06:16');

-- --------------------------------------------------------

--
-- Table structure for table `budgets`
--

CREATE TABLE `budgets` (
  `id` int UNSIGNED NOT NULL,
  `category_id` int UNSIGNED NOT NULL,
  `limit_amount` bigint UNSIGNED NOT NULL,
  `month` tinyint UNSIGNED NOT NULL,
  `year` smallint UNSIGNED NOT NULL,
  `created_at` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `updated_at` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
) ;

--
-- Dumping data for table `budgets`
--

INSERT INTO `budgets` (`id`, `category_id`, `limit_amount`, `month`, `year`, `created_at`, `updated_at`) VALUES
(1, 2, 10000, 11, 2026, '2026-11-29 15:52:34', '2026-11-29 19:42:23'),
(4, 4, 50000, 11, 2026, '2026-11-29 19:04:14', '2026-11-29 19:04:14');

-- --------------------------------------------------------

--
-- Table structure for table `categories`
--

CREATE TABLE `categories` (
  `id` int UNSIGNED NOT NULL,
  `name` varchar(100) COLLATE utf8mb4_unicode_ci NOT NULL,
  `type` enum('income','expense') COLLATE utf8mb4_unicode_ci NOT NULL,
  `icon_name` varchar(50) COLLATE utf8mb4_unicode_ci NOT NULL,
  `color_hex` char(7) COLLATE utf8mb4_unicode_ci NOT NULL,
  `is_default` tinyint(1) NOT NULL DEFAULT '0',
  `created_at` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Dumping data for table `categories`
--

INSERT INTO `categories` (`id`, `name`, `type`, `icon_name`, `color_hex`, `is_default`, `created_at`) VALUES
(2, 'jajan', 'expense', 'utensils', '#5B8DEF', 0, '2026-11-29 15:52:11'),
(4, 'kuota', 'expense', 'wifi', '#F4B860', 0, '2026-11-29 18:56:50'),
(5, 'bensin', 'expense', 'car', '#E57373', 0, '2026-11-29 18:57:17'),
(6, 'uang jajan', 'income', 'wallet', '#65C9A5', 0, '2026-11-29 18:57:44'),
(7, 'gajian nieh', 'income', 'wallet', '#65C9A5', 0, '2026-11-29 19:48:23');

-- --------------------------------------------------------

--
-- Table structure for table `emergency_fund_logs`
--

CREATE TABLE `emergency_fund_logs` (
  `id` bigint UNSIGNED NOT NULL,
  `type` enum('deposit','withdraw') COLLATE utf8mb4_unicode_ci NOT NULL,
  `amount` bigint UNSIGNED NOT NULL,
  `reason` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  `created_at` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP
) ;

--
-- Dumping data for table `emergency_fund_logs`
--

INSERT INTO `emergency_fund_logs` (`id`, `type`, `amount`, `reason`, `created_at`) VALUES
(1, 'deposit', 20000, 'laper', '2026-11-29 19:25:52');

-- --------------------------------------------------------

--
-- Table structure for table `pockets`
--

CREATE TABLE `pockets` (
  `id` int UNSIGNED NOT NULL,
  `code` varchar(50) COLLATE utf8mb4_unicode_ci NOT NULL,
  `name` varchar(100) COLLATE utf8mb4_unicode_ci NOT NULL,
  `description` varchar(255) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `balance` bigint NOT NULL DEFAULT '0',
  `allocation_percent` decimal(5,2) NOT NULL DEFAULT '0.00',
  `allocation_nominal` bigint UNSIGNED NOT NULL DEFAULT '0',
  `color_hex` char(7) COLLATE utf8mb4_unicode_ci NOT NULL,
  `icon_name` varchar(50) COLLATE utf8mb4_unicode_ci NOT NULL,
  `created_at` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `updated_at` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
) ;

--
-- Dumping data for table `pockets`
--

INSERT INTO `pockets` (`id`, `code`, `name`, `description`, `balance`, `allocation_percent`, `allocation_nominal`, `color_hex`, `icon_name`, `created_at`, `updated_at`) VALUES
(1, 'kebutuhan', 'Kebutuhan', '', 5000000, '50.00', 0, '#5B8DEF', 'wallet', '2026-11-29 15:53:53', '2026-11-29 19:48:50'),
(2, 'keinginan', 'Keinginan', '', 2580000, '25.00', 0, '#F4B860', 'coffee', '2026-11-29 15:54:01', '2026-11-29 19:48:50'),
(3, 'tabungan', 'Tabungan', '', 2600000, '25.00', 0, '#65C9A5', 'piggy_bank', '2026-11-29 18:58:35', '2026-11-29 19:48:50'),
(4, 'darurat', 'Dana Darurat', 'Simpanan khusus kondisi mendesak', 20000, '0.00', 0, '#243B53', 'shield', '2026-11-29 19:25:29', '2026-11-29 19:25:52');

-- --------------------------------------------------------

--
-- Table structure for table `pocket_mutations`
--

CREATE TABLE `pocket_mutations` (
  `id` bigint UNSIGNED NOT NULL,
  `pocket_id` int UNSIGNED NOT NULL,
  `transaction_id` bigint UNSIGNED DEFAULT NULL,
  `mutation_type` enum('inflow','outflow','transfer_in','transfer_out') COLLATE utf8mb4_unicode_ci NOT NULL,
  `amount` bigint UNSIGNED NOT NULL,
  `description` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  `created_at` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP
) ;

--
-- Dumping data for table `pocket_mutations`
--

INSERT INTO `pocket_mutations` (`id`, `pocket_id`, `transaction_id`, `mutation_type`, `amount`, `description`, `created_at`) VALUES
(1, 2, NULL, 'inflow', 100000, 'Penambahan saldo kantong', '2026-11-29 15:54:42'),
(2, 2, 1, 'outflow', 20000, 'dimsum', '2026-11-29 19:23:48'),
(3, 3, 2, 'inflow', 100000, 'dikasih nenek', '2026-11-29 19:25:12'),
(4, 1, 3, 'inflow', 5000000, 'Alokasi • gajian', '2026-11-29 19:48:50'),
(5, 2, 3, 'inflow', 2500000, 'Alokasi • gajian', '2026-11-29 19:48:50'),
(6, 3, 3, 'inflow', 2500000, 'Alokasi • gajian', '2026-11-29 19:48:50');

-- --------------------------------------------------------

--
-- Table structure for table `savings_goals`
--

CREATE TABLE `savings_goals` (
  `id` int UNSIGNED NOT NULL,
  `title` varchar(150) COLLATE utf8mb4_unicode_ci NOT NULL,
  `target_amount` bigint UNSIGNED NOT NULL,
  `collected_amount` bigint UNSIGNED NOT NULL DEFAULT '0',
  `target_date` date NOT NULL,
  `icon_name` varchar(50) COLLATE utf8mb4_unicode_ci NOT NULL,
  `color_hex` char(7) COLLATE utf8mb4_unicode_ci NOT NULL,
  `status` enum('active','completed') COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'active',
  `created_at` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `updated_at` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
) ;

--
-- Dumping data for table `savings_goals`
--

INSERT INTO `savings_goals` (`id`, `title`, `target_amount`, `collected_amount`, `target_date`, `icon_name`, `color_hex`, `status`, `created_at`, `updated_at`) VALUES
(1, 'beli dimsum', 20000, 0, '2026-11-29', 'piggy_bank', '#5B8DEF', 'active', '2026-11-29 19:07:01', '2026-11-29 19:07:01');

-- --------------------------------------------------------

--
-- Table structure for table `savings_logs`
--

CREATE TABLE `savings_logs` (
  `id` bigint UNSIGNED NOT NULL,
  `goal_id` int UNSIGNED NOT NULL,
  `type` enum('deposit','withdraw') COLLATE utf8mb4_unicode_ci NOT NULL,
  `amount` bigint UNSIGNED NOT NULL,
  `note` varchar(255) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `created_at` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP
) ;

-- --------------------------------------------------------

--
-- Table structure for table `transactions`
--

CREATE TABLE `transactions` (
  `id` bigint UNSIGNED NOT NULL,
  `title` varchar(150) COLLATE utf8mb4_unicode_ci NOT NULL,
  `amount` bigint UNSIGNED NOT NULL,
  `type` enum('income','expense') COLLATE utf8mb4_unicode_ci NOT NULL,
  `category_id` int UNSIGNED NOT NULL,
  `pocket_id` int UNSIGNED DEFAULT NULL,
  `transaction_date` date NOT NULL,
  `note` text COLLATE utf8mb4_unicode_ci,
  `is_auto_allocated` tinyint(1) NOT NULL DEFAULT '0',
  `created_at` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `updated_at` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
) ;

--
-- Dumping data for table `transactions`
--

INSERT INTO `transactions` (`id`, `title`, `amount`, `type`, `category_id`, `pocket_id`, `transaction_date`, `note`, `is_auto_allocated`, `created_at`, `updated_at`) VALUES
(1, 'dimsum', 20000, 'expense', 2, 2, '2026-11-29', '', 0, '2026-11-29 19:23:48', '2026-11-29 19:23:48'),
(2, 'dikasih nenek', 100000, 'income', 6, 3, '2026-11-29', '', 0, '2026-11-29 19:25:12', '2026-11-29 19:25:12'),
(3, 'gajian', 10000000, 'income', 7, NULL, '2026-11-29', 'awet awet ya', 1, '2026-11-29 19:48:50', '2026-11-29 19:48:50');

-- --------------------------------------------------------

--
-- Stand-in structure for view `v_budget_monitoring`
-- (See below for the actual view)
--
CREATE TABLE `v_budget_monitoring` (
`budget_id` int unsigned
,`year` smallint unsigned
,`month` tinyint unsigned
,`category_id` int unsigned
,`category_name` varchar(100)
,`icon_name` varchar(50)
,`color_hex` char(7)
,`limit_amount` bigint unsigned
,`spent_amount` decimal(42,0)
,`remaining_amount` bigint
,`usage_percent` decimal(47,1)
,`status_level` varchar(7)
);

-- --------------------------------------------------------

--
-- Stand-in structure for view `v_category_expense_report`
-- (See below for the actual view)
--
CREATE TABLE `v_category_expense_report` (
`period_ym` varchar(7)
,`category_id` int unsigned
,`category_name` varchar(100)
,`color_hex` char(7)
,`total_expense` decimal(42,0)
,`share_percent` decimal(47,1)
);

-- --------------------------------------------------------

--
-- Stand-in structure for view `v_dashboard_summary`
-- (See below for the actual view)
--
CREATE TABLE `v_dashboard_summary` (
`total_saldo_aktif` decimal(41,0)
,`saldo_tabungan` bigint
,`saldo_dana_darurat` bigint
,`target_dana_darurat` decimal(20,0)
);

-- --------------------------------------------------------

--
-- Structure for view `v_budget_monitoring`
--
DROP TABLE IF EXISTS `v_budget_monitoring`;

CREATE ALGORITHM=UNDEFINED DEFINER=`root`@`localhost` SQL SECURITY DEFINER VIEW `v_budget_monitoring`  AS SELECT `b`.`id` AS `budget_id`, `b`.`year` AS `year`, `b`.`month` AS `month`, `c`.`id` AS `category_id`, `c`.`name` AS `category_name`, `c`.`icon_name` AS `icon_name`, `c`.`color_hex` AS `color_hex`, `b`.`limit_amount` AS `limit_amount`, coalesce(sum(`t`.`amount`),0) AS `spent_amount`, (cast(`b`.`limit_amount` as signed) - cast(coalesce(sum(`t`.`amount`),0) as signed)) AS `remaining_amount`, round(((coalesce(sum(`t`.`amount`),0) / `b`.`limit_amount`) * 100),1) AS `usage_percent`, (convert((case when (coalesce(sum(`t`.`amount`),0) > `b`.`limit_amount`) then 'danger' when ((coalesce(sum(`t`.`amount`),0) / `b`.`limit_amount`) >= 0.85) then 'warning' else 'safe' end) using utf8mb4) collate utf8mb4_unicode_ci) AS `status_level` FROM ((`budgets` `b` join `categories` `c` on((`c`.`id` = `b`.`category_id`))) left join `transactions` `t` on(((`t`.`category_id` = `b`.`category_id`) and (`t`.`type` = 'expense') and (month(`t`.`transaction_date`) = `b`.`month`) and (year(`t`.`transaction_date`) = `b`.`year`)))) GROUP BY `b`.`id`, `b`.`year`, `b`.`month`, `c`.`id`, `c`.`name`, `c`.`icon_name`, `c`.`color_hex`, `b`.`limit_amount``limit_amount`  ;

-- --------------------------------------------------------

--
-- Structure for view `v_category_expense_report`
--
DROP TABLE IF EXISTS `v_category_expense_report`;

CREATE ALGORITHM=UNDEFINED DEFINER=`root`@`localhost` SQL SECURITY DEFINER VIEW `v_category_expense_report`  AS SELECT `x`.`period_ym` AS `period_ym`, `c`.`id` AS `category_id`, `c`.`name` AS `category_name`, `c`.`color_hex` AS `color_hex`, `x`.`total_expense` AS `total_expense`, round(((`x`.`total_expense` / `m`.`month_total`) * 100),1) AS `share_percent` FROM (((select date_format(`transactions`.`transaction_date`,'%Y-%m') AS `period_ym`,`transactions`.`category_id` AS `category_id`,sum(`transactions`.`amount`) AS `total_expense` from `transactions` where (`transactions`.`type` = 'expense') group by `period_ym`,`transactions`.`category_id`) `x` join (select date_format(`transactions`.`transaction_date`,'%Y-%m') AS `period_ym`,sum(`transactions`.`amount`) AS `month_total` from `transactions` where (`transactions`.`type` = 'expense') group by `period_ym`) `m` on((`m`.`period_ym` = `x`.`period_ym`))) join `categories` `c` on((`c`.`id` = `x`.`category_id`)))  ;

-- --------------------------------------------------------

--
-- Structure for view `v_dashboard_summary`
--
DROP TABLE IF EXISTS `v_dashboard_summary`;

CREATE ALGORITHM=UNDEFINED DEFINER=`root`@`localhost` SQL SECURITY DEFINER VIEW `v_dashboard_summary`  AS SELECT coalesce((select sum(`pockets`.`balance`) from `pockets`),0) AS `total_saldo_aktif`, coalesce((select `pockets`.`balance` from `pockets` where (`pockets`.`code` = 'tabungan') limit 1),0) AS `saldo_tabungan`, coalesce((select `pockets`.`balance` from `pockets` where (`pockets`.`code` = 'darurat') limit 1),0) AS `saldo_dana_darurat`, coalesce((select `app_settings`.`emergency_target` from `app_settings` where (`app_settings`.`id` = 1)),0) AS `target_dana_darurat``target_dana_darurat`  ;

--
-- Indexes for dumped tables
--

--
-- Indexes for table `app_settings`
--
ALTER TABLE `app_settings`
  ADD PRIMARY KEY (`id`);

--
-- Indexes for table `budgets`
--
ALTER TABLE `budgets`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `uq_budget_category_period` (`category_id`,`month`,`year`),
  ADD KEY `idx_budgets_period` (`year`,`month`);

--
-- Indexes for table `categories`
--
ALTER TABLE `categories`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `uq_category_name_type` (`name`,`type`),
  ADD KEY `idx_categories_type` (`type`);

--
-- Indexes for table `emergency_fund_logs`
--
ALTER TABLE `emergency_fund_logs`
  ADD PRIMARY KEY (`id`),
  ADD KEY `idx_emergency_type` (`type`);

--
-- Indexes for table `pockets`
--
ALTER TABLE `pockets`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `uq_pockets_code` (`code`);

--
-- Indexes for table `pocket_mutations`
--
ALTER TABLE `pocket_mutations`
  ADD PRIMARY KEY (`id`),
  ADD KEY `idx_pocket_mutations_pocket` (`pocket_id`),
  ADD KEY `idx_pocket_mutations_tx` (`transaction_id`);

--
-- Indexes for table `savings_goals`
--
ALTER TABLE `savings_goals`
  ADD PRIMARY KEY (`id`),
  ADD KEY `idx_savings_status` (`status`);

--
-- Indexes for table `savings_logs`
--
ALTER TABLE `savings_logs`
  ADD PRIMARY KEY (`id`),
  ADD KEY `idx_savings_logs_goal` (`goal_id`);

--
-- Indexes for table `transactions`
--
ALTER TABLE `transactions`
  ADD PRIMARY KEY (`id`),
  ADD KEY `idx_transactions_date` (`transaction_date`),
  ADD KEY `idx_transactions_type` (`type`),
  ADD KEY `idx_transactions_category` (`category_id`),
  ADD KEY `idx_transactions_pocket` (`pocket_id`);

--
-- AUTO_INCREMENT for dumped tables
--

--
-- AUTO_INCREMENT for table `budgets`
--
ALTER TABLE `budgets`
  MODIFY `id` int UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT for table `categories`
--
ALTER TABLE `categories`
  MODIFY `id` int UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=8;

--
-- AUTO_INCREMENT for table `emergency_fund_logs`
--
ALTER TABLE `emergency_fund_logs`
  MODIFY `id` bigint UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT for table `pockets`
--
ALTER TABLE `pockets`
  MODIFY `id` int UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT for table `pocket_mutations`
--
ALTER TABLE `pocket_mutations`
  MODIFY `id` bigint UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT for table `savings_goals`
--
ALTER TABLE `savings_goals`
  MODIFY `id` int UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT for table `savings_logs`
--
ALTER TABLE `savings_logs`
  MODIFY `id` bigint UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT for table `transactions`
--
ALTER TABLE `transactions`
  MODIFY `id` bigint UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- Constraints for dumped tables
--

--
-- Constraints for table `budgets`
--
ALTER TABLE `budgets`
  ADD CONSTRAINT `fk_budgets_category` FOREIGN KEY (`category_id`) REFERENCES `categories` (`id`) ON DELETE CASCADE ON UPDATE CASCADE;

--
-- Constraints for table `pocket_mutations`
--
ALTER TABLE `pocket_mutations`
  ADD CONSTRAINT `fk_mutations_pocket` FOREIGN KEY (`pocket_id`) REFERENCES `pockets` (`id`) ON DELETE CASCADE ON UPDATE CASCADE,
  ADD CONSTRAINT `fk_mutations_transaction` FOREIGN KEY (`transaction_id`) REFERENCES `transactions` (`id`) ON DELETE CASCADE ON UPDATE CASCADE;

--
-- Constraints for table `savings_logs`
--
ALTER TABLE `savings_logs`
  ADD CONSTRAINT `fk_savings_logs_goal` FOREIGN KEY (`goal_id`) REFERENCES `savings_goals` (`id`) ON DELETE CASCADE ON UPDATE CASCADE;

--
-- Constraints for table `transactions`
--
ALTER TABLE `transactions`
  ADD CONSTRAINT `fk_transactions_category` FOREIGN KEY (`category_id`) REFERENCES `categories` (`id`) ON DELETE RESTRICT ON UPDATE CASCADE,
  ADD CONSTRAINT `fk_transactions_pocket` FOREIGN KEY (`pocket_id`) REFERENCES `pockets` (`id`) ON DELETE SET NULL ON UPDATE CASCADE;
COMMIT;

/*!40101 SET CHARACTER_SET_CLIENT=@OLD_CHARACTER_SET_CLIENT */;
/*!40101 SET CHARACTER_SET_RESULTS=@OLD_CHARACTER_SET_RESULTS */;
/*!40101 SET COLLATION_CONNECTION=@OLD_COLLATION_CONNECTION */;
