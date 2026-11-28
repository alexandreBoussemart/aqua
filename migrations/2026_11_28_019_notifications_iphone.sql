-- Notifications iPhone via ntfy (en plus des mails) et niveau de criticité de chaque source d'alerte.
CREATE TABLE IF NOT EXISTS `core_config_push` (
  `id` TINYINT UNSIGNED NOT NULL PRIMARY KEY,
  `enabled` TINYINT(1) NOT NULL DEFAULT 0,
  `server` VARCHAR(255) NOT NULL DEFAULT 'https://ntfy.sh',
  `topic` VARCHAR(64) NOT NULL DEFAULT '',
  `token` VARCHAR(255) NOT NULL DEFAULT '',
  `min_level` VARCHAR(16) NOT NULL DEFAULT 'importante',
  `updated_at` DATETIME NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
INSERT IGNORE INTO `core_config_push` (`id`) VALUES (1);
-- Criticité réglée par source (sinon valeur par défaut de App\Domain\AlertLevels::SOURCES).
CREATE TABLE IF NOT EXISTS `core_config_alert_level` (
  `source` VARCHAR(64) NOT NULL PRIMARY KEY,
  `level` VARCHAR(16) NOT NULL,
  `updated_at` DATETIME NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
