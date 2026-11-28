-- Nourrissage automatique : nourrisseur à moteur 12 V (relais 14, GPIO 12), créneaux heure / jours / portions.
INSERT INTO `core_config_status` (`name`, `value`, `label`, `groupe`, `description`)
SELECT 'nourrissage', 1, 'Nourrissage automatique', 1, 'Le nourrisseur distribue les portions programmées (page Nourrissage). Désactivé : aucun nourrissage automatique.'
WHERE NOT EXISTS (SELECT 1 FROM `core_config_status` WHERE `name` = 'nourrissage');
INSERT INTO `core_config_state` (`created_at`, `path`, `value`, `error`, `message`, `mail_send`, `exclude_check`, `label`)
SELECT now(), 'nourrissage', 'state_0', 0, 'Nourrissage - aucun repas distribué', 1, 0, 'Nourrissage'
WHERE NOT EXISTS (SELECT 1 FROM `core_config_state` WHERE `path` = 'nourrissage');
INSERT INTO `core_config_state` (`created_at`, `path`, `value`, `error`, `message`, `mail_send`, `exclude_check`, `label`)
SELECT now(), 'controle_nourrissage', 'state_1', 0, 'Cron controle controle_nourrissage - OK', 1, 0, 'Cron nourrissage'
WHERE NOT EXISTS (SELECT 1 FROM `core_config_state` WHERE `path` = 'controle_nourrissage');
INSERT INTO `last_activity` (`created_at`, `value`, `label`)
SELECT now(), 'controle_nourrissage', 'Nourrissage' WHERE NOT EXISTS (SELECT 1 FROM `last_activity` WHERE `value` = 'controle_nourrissage');
-- Réglages (une ligne) : durée d'une portion, jour dont les créneaux restants sont désactivés depuis l'accueil.
CREATE TABLE IF NOT EXISTS `feeding_settings` (
  `id` TINYINT UNSIGNED NOT NULL PRIMARY KEY,
  `portion_seconds` DECIMAL(5,1) NOT NULL DEFAULT 3.0,
  `skip_date` DATE NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
INSERT IGNORE INTO `feeding_settings` (`id`) VALUES (1);
CREATE TABLE IF NOT EXISTS `feeding_schedule` (
  `id` INT UNSIGNED NOT NULL AUTO_INCREMENT PRIMARY KEY,
  `time` CHAR(5) NOT NULL,
  `portions` TINYINT UNSIGNED NOT NULL DEFAULT 1,
  `days` VARCHAR(7) NOT NULL DEFAULT '1234567',
  `enabled` TINYINT(1) NOT NULL DEFAULT 1
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
CREATE TABLE IF NOT EXISTS `feeding_log` (
  `id` INT UNSIGNED NOT NULL AUTO_INCREMENT PRIMARY KEY,
  `schedule_id` INT UNSIGNED NULL,
  `created_at` DATETIME NOT NULL DEFAULT current_timestamp(),
  `kind` VARCHAR(16) NOT NULL,
  `portions` TINYINT UNSIGNED NOT NULL DEFAULT 0,
  `seconds` DECIMAL(5,1) NOT NULL DEFAULT 0,
  `ok` TINYINT(1) NOT NULL DEFAULT 1,
  `message` VARCHAR(255) NOT NULL DEFAULT '',
  KEY `day` (`created_at`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
