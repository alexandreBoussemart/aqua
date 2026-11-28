-- Conseils de dosage Balling (page Pompes doseuses › Conseils) : volume d'eau du bac et concentration des solutions.
CREATE TABLE IF NOT EXISTS `dosing_balling` (
  `id` TINYINT UNSIGNED NOT NULL,
  `tank_liters` DECIMAL(6,1) NOT NULL DEFAULT 0,
  `ca_g_per_l` DECIMAL(5,1) NOT NULL DEFAULT 72.0,
  `kh_g_per_l` DECIMAL(5,1) NOT NULL DEFAULT 84.0,
  `updated_at` DATETIME NULL,
  PRIMARY KEY (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;
INSERT IGNORE INTO `dosing_balling` (`id`) VALUES (1);
