-- Capteur de niveau de la cuve d'eau osmosée (GPIO 14) : interrupteur de surveillance, état, contrôle du cron.
INSERT INTO `core_config_status` (`name`, `value`, `label`, `groupe`, `description`)
SELECT 'cuve_osmose', 1, 'Surveillance de la cuve d''eau osmosée', 1, 'Surveillance du niveau de la cuve d''eau osmosée (réserve de l''osmolateur) : alerte par mail et tâche dans la To Do list quand le niveau est bas.'
WHERE NOT EXISTS (SELECT 1 FROM `core_config_status` WHERE `name` = 'cuve_osmose');
INSERT INTO `core_config_state` (`created_at`, `path`, `value`, `error`, `message`, `mail_send`, `exclude_check`, `label`)
SELECT now(), 'cuve_osmose', 'state_0', 0, 'Cuve eau osmosée - en attente de lecture', 1, 0, 'Cuve eau osmosée'
WHERE NOT EXISTS (SELECT 1 FROM `core_config_state` WHERE `path` = 'cuve_osmose');
INSERT INTO `core_config_state` (`created_at`, `path`, `value`, `error`, `message`, `mail_send`, `exclude_check`, `label`)
SELECT now(), 'controle_cuve_osmose', 'state_1', 0, 'Cron controle controle_cuve_osmose - OK', 1, 0, 'Cron cuve osmosée'
WHERE NOT EXISTS (SELECT 1 FROM `core_config_state` WHERE `path` = 'controle_cuve_osmose');
INSERT INTO `last_activity` (`created_at`, `value`, `label`)
SELECT now(), 'controle_cuve_osmose', 'Cuve osmosée'
WHERE NOT EXISTS (SELECT 1 FROM `last_activity` WHERE `value` = 'controle_cuve_osmose');

-- Sens des capteurs de niveau (page Capteurs) : inverted = 1 si le contact signale l'inverse du sens par défaut.
CREATE TABLE IF NOT EXISTS `core_config_sensor` (
  `name` VARCHAR(64) NOT NULL PRIMARY KEY,
  `inverted` TINYINT(1) NOT NULL DEFAULT 0,
  `updated_at` DATETIME NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
INSERT IGNORE INTO `core_config_sensor` (`name`) VALUES ('osmolateur_niveau_ok'), ('osmolateur_trop_haut'), ('cuve_osmose'), ('ecumeur_godet'), ('bailling_1'), ('bailling_2'), ('bailling_3');
