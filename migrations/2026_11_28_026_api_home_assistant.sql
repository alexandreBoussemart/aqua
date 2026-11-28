-- Accès en lecture seule à l'état de l'aquarium pour Home Assistant (jeton secret, une ligne).
CREATE TABLE IF NOT EXISTS `core_config_api` (
  `id` TINYINT UNSIGNED NOT NULL PRIMARY KEY,
  `token` VARCHAR(64) NULL,
  `created_at` DATETIME NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
INSERT IGNORE INTO `core_config_api` (`id`) VALUES (1);
