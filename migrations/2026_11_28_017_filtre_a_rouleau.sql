-- Filtre à rouleau : capteur de niveau (GPIO 5) et moteur 12 V (relais 11, GPIO 19) ; le papier avance quand le niveau monte.
INSERT INTO `core_config_status` (`name`, `value`, `label`, `groupe`, `description`)
SELECT 'filtre_rouleau', 1, 'Avance automatique du papier', 1, 'Quand le niveau d''eau du filtre à rouleau monte (papier encrassé), le moteur fait avancer le papier pendant la durée réglée. Après 3 avances sans que le niveau redescende : erreur (rouleau vide ou bloqué), alerte mail et plus d''avance jusqu''au retour du niveau normal.'
WHERE NOT EXISTS (SELECT 1 FROM `core_config_status` WHERE `name` = 'filtre_rouleau');
INSERT INTO `core_config_value` (`name`, `value`, `type`, `groupe`, `label`, `show_time_left`, `description`)
SELECT 'temps_moteur_filtre_rouleau', '5', 'numeric', 6, 'Durée d''avance du papier (secondes)', 0, 'Durée pendant laquelle le moteur du filtre à rouleau tourne à chaque avance du papier. Entre 1 et 60 secondes.'
WHERE NOT EXISTS (SELECT 1 FROM `core_config_value` WHERE `name` = 'temps_moteur_filtre_rouleau');
INSERT INTO `core_config_state` (`created_at`, `path`, `value`, `error`, `message`, `mail_send`, `exclude_check`, `label`)
SELECT now(), 'filtre_rouleau', 'state_0', 0, 'Filtre à rouleau - en attente de lecture', 1, 0, 'Filtre à rouleau'
WHERE NOT EXISTS (SELECT 1 FROM `core_config_state` WHERE `path` = 'filtre_rouleau');
INSERT INTO `core_config_state` (`created_at`, `path`, `value`, `error`, `message`, `mail_send`, `exclude_check`, `label`)
SELECT now(), 'controle_filtre_rouleau', 'state_1', 0, 'Cron controle controle_filtre_rouleau - OK', 1, 0, 'Cron filtre à rouleau'
WHERE NOT EXISTS (SELECT 1 FROM `core_config_state` WHERE `path` = 'controle_filtre_rouleau');
INSERT INTO `last_activity` (`created_at`, `value`, `label`)
SELECT now(), 'controle_filtre_rouleau', 'Filtre à rouleau'
WHERE NOT EXISTS (SELECT 1 FROM `last_activity` WHERE `value` = 'controle_filtre_rouleau');
INSERT IGNORE INTO `core_config_sensor` (`name`) VALUES ('filtre_rouleau');
