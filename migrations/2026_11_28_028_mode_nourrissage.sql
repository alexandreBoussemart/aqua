-- Mode nourrissage : pompes de brassage coupées pendant N minutes (défaut 3, 0 = désactivé) à chaque repas.
ALTER TABLE `feeding_settings` ADD COLUMN IF NOT EXISTS `pause_minutes` TINYINT UNSIGNED NOT NULL DEFAULT 3;
ALTER TABLE `feeding_settings` ADD COLUMN IF NOT EXISTS `pause_until` DATETIME NULL;
ALTER TABLE `feeding_settings` ADD COLUMN IF NOT EXISTS `paused_relays` VARCHAR(255) NULL;
