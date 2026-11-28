-- Notifications iPhone : heures calmes (par défaut 22:00 → 08:00), seules les alertes critiques sonnent, les autres arrivent sans son.
ALTER TABLE `core_config_push` ADD COLUMN `quiet_enabled` TINYINT(1) NOT NULL DEFAULT 1 AFTER `min_level`;
ALTER TABLE `core_config_push` ADD COLUMN `quiet_start` CHAR(5) NOT NULL DEFAULT '22:00' AFTER `quiet_enabled`;
ALTER TABLE `core_config_push` ADD COLUMN `quiet_end` CHAR(5) NOT NULL DEFAULT '08:00' AFTER `quiet_start`;
