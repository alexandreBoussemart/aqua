-- Trop-plein du refuge : flotteur anti-débordement sur GPIO 0 (broche 27, masse broche 25), coupe la pompe du refuge (prise n° 4).
INSERT INTO `core_config_status` (`name`, `value`, `label`, `groupe`, `description`)
SELECT 'refuge_trop_plein', 1, 'Surveillance du trop-plein du refuge', 1, 'Lecture du flotteur anti-débordement du refuge toutes les 5 s : s''il se déclenche, la pompe du refuge (prise n° 4) est coupée et une alerte critique part (mail, iPhone). Elle n''est pas rallumée automatiquement : vérifier l''écoulement puis la rallumer depuis sa prise.'
WHERE NOT EXISTS (SELECT 1 FROM `core_config_status` WHERE `name` = 'refuge_trop_plein');
INSERT INTO `core_config_state` (`created_at`, `path`, `value`, `error`, `message`, `mail_send`, `exclude_check`, `label`)
SELECT now(), 'refuge_trop_plein', 'state_0', 0, 'Trop-plein du refuge - en attente de lecture', 1, 0, 'Trop-plein du refuge'
WHERE NOT EXISTS (SELECT 1 FROM `core_config_state` WHERE `path` = 'refuge_trop_plein');
INSERT INTO `core_config_state` (`created_at`, `path`, `value`, `error`, `message`, `mail_send`, `exclude_check`, `label`)
SELECT now(), 'controle_refuge_trop_plein', 'state_1', 0, 'Cron controle controle_refuge_trop_plein - OK', 1, 0, 'Cron trop-plein du refuge'
WHERE NOT EXISTS (SELECT 1 FROM `core_config_state` WHERE `path` = 'controle_refuge_trop_plein');
INSERT INTO `last_activity` (`created_at`, `value`, `label`)
SELECT now(), 'controle_refuge_trop_plein', 'Trop-plein du refuge' WHERE NOT EXISTS (SELECT 1 FROM `last_activity` WHERE `value` = 'controle_refuge_trop_plein');
INSERT IGNORE INTO `core_config_sensor` (`name`) VALUES ('refuge_trop_plein');
