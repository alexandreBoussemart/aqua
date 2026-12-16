-- Pont MQTT vers Home Assistant (découverte automatique, commandes vocales Google) : une ligne, id = 1.
CREATE TABLE IF NOT EXISTS `core_config_mqtt` (
  `id` TINYINT UNSIGNED NOT NULL PRIMARY KEY,
  `enabled` TINYINT(1) NOT NULL DEFAULT 0,
  `host` VARCHAR(255) NOT NULL DEFAULT '',
  `port` INT NOT NULL DEFAULT 1883,
  `username` VARCHAR(255) NOT NULL DEFAULT '',
  `password` VARCHAR(255) NOT NULL DEFAULT '',
  `feed_portions` TINYINT UNSIGNED NOT NULL DEFAULT 1,
  `feed_portions_coraux` TINYINT UNSIGNED NOT NULL DEFAULT 1,
  `updated_at` DATETIME NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
INSERT IGNORE INTO `core_config_mqtt` (`id`) VALUES (1);
