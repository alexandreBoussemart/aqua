-- Détecteur de fuite (contact sur GPIO 7) et 3 pompes doseuses (relais 11 à 13, circuit 12 V).
INSERT INTO `core_config_status` (`name`, `value`, `label`, `groupe`, `description`)
SELECT 'fuite', 1, 'Surveillance du détecteur de fuite', 1, 'Lecture du détecteur de fuite toutes les quelques secondes : alerte critique (mail, iPhone, LED d''urgence) dès qu''il détecte de l''eau.'
WHERE NOT EXISTS (SELECT 1 FROM `core_config_status` WHERE `name` = 'fuite');
INSERT INTO `core_config_status` (`name`, `value`, `label`, `groupe`, `description`)
SELECT 'dosage', 1, 'Dosage automatique', 1, 'Les pompes doseuses calibrées versent les quantités programmées (page Pompes doseuses). Désactivé : aucune dose automatique.'
WHERE NOT EXISTS (SELECT 1 FROM `core_config_status` WHERE `name` = 'dosage');
INSERT INTO `core_config_state` (`created_at`, `path`, `value`, `error`, `message`, `mail_send`, `exclude_check`, `label`)
SELECT now(), 'fuite', 'state_0', 0, 'Détecteur de fuite - en attente de lecture', 1, 0, 'Détecteur de fuite'
WHERE NOT EXISTS (SELECT 1 FROM `core_config_state` WHERE `path` = 'fuite');
INSERT INTO `core_config_state` (`created_at`, `path`, `value`, `error`, `message`, `mail_send`, `exclude_check`, `label`)
SELECT now(), 'dosage', 'state_0', 0, 'Pompes doseuses - aucune dose', 1, 0, 'Pompes doseuses'
WHERE NOT EXISTS (SELECT 1 FROM `core_config_state` WHERE `path` = 'dosage');
INSERT INTO `core_config_state` (`created_at`, `path`, `value`, `error`, `message`, `mail_send`, `exclude_check`, `label`)
SELECT now(), 'controle_fuite', 'state_1', 0, 'Cron controle controle_fuite - OK', 1, 0, 'Cron détecteur de fuite'
WHERE NOT EXISTS (SELECT 1 FROM `core_config_state` WHERE `path` = 'controle_fuite');
INSERT INTO `core_config_state` (`created_at`, `path`, `value`, `error`, `message`, `mail_send`, `exclude_check`, `label`)
SELECT now(), 'controle_dosage', 'state_1', 0, 'Cron controle controle_dosage - OK', 1, 0, 'Cron pompes doseuses'
WHERE NOT EXISTS (SELECT 1 FROM `core_config_state` WHERE `path` = 'controle_dosage');
INSERT INTO `last_activity` (`created_at`, `value`, `label`)
SELECT now(), 'controle_fuite', 'Détecteur de fuite' WHERE NOT EXISTS (SELECT 1 FROM `last_activity` WHERE `value` = 'controle_fuite');
INSERT INTO `last_activity` (`created_at`, `value`, `label`)
SELECT now(), 'controle_dosage', 'Pompes doseuses' WHERE NOT EXISTS (SELECT 1 FROM `last_activity` WHERE `value` = 'controle_dosage');
INSERT IGNORE INTO `core_config_sensor` (`name`) VALUES ('fuite');

-- Pompes doseuses : débit calibré (ml/s), plafond journalier, créneaux de dosage et historique.
CREATE TABLE IF NOT EXISTS `dosing_pump` (
  `id` TINYINT UNSIGNED NOT NULL PRIMARY KEY,
  `relay` VARCHAR(32) NOT NULL,
  `name` VARCHAR(64) NOT NULL,
  `enabled` TINYINT(1) NOT NULL DEFAULT 1,
  `flow_ml_s` DECIMAL(8,4) NULL,
  `calibrated_at` DATETIME NULL,
  `max_ml_day` DECIMAL(7,1) NOT NULL DEFAULT 50.0
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
INSERT IGNORE INTO `dosing_pump` (`id`, `relay`, `name`) VALUES (1, 'dose_1', 'Pompe doseuse 1'), (2, 'dose_2', 'Pompe doseuse 2'), (3, 'dose_3', 'Pompe doseuse 3');
CREATE TABLE IF NOT EXISTS `dosing_schedule` (
  `id` INT UNSIGNED NOT NULL AUTO_INCREMENT PRIMARY KEY,
  `pump_id` TINYINT UNSIGNED NOT NULL,
  `time` CHAR(5) NOT NULL,
  `ml` DECIMAL(6,1) NOT NULL,
  `days` VARCHAR(7) NOT NULL DEFAULT '1234567',
  `enabled` TINYINT(1) NOT NULL DEFAULT 1,
  KEY `pump` (`pump_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
CREATE TABLE IF NOT EXISTS `dosing_log` (
  `id` INT UNSIGNED NOT NULL AUTO_INCREMENT PRIMARY KEY,
  `pump_id` TINYINT UNSIGNED NOT NULL,
  `schedule_id` INT UNSIGNED NULL,
  `created_at` DATETIME NOT NULL DEFAULT current_timestamp(),
  `kind` VARCHAR(16) NOT NULL,
  `ml` DECIMAL(7,1) NOT NULL DEFAULT 0,
  `seconds` DECIMAL(7,1) NOT NULL DEFAULT 0,
  `ok` TINYINT(1) NOT NULL DEFAULT 1,
  `message` VARCHAR(255) NOT NULL DEFAULT '',
  KEY `day` (`pump_id`, `created_at`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
