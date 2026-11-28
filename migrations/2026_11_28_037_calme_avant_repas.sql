-- Mode nourrissage : brassage coupé calm_seconds secondes avant de distribuer (l'eau se calme), 15 s par défaut, 0 = aucun délai.
ALTER TABLE `feeding_settings` ADD COLUMN `calm_seconds` TINYINT UNSIGNED NOT NULL DEFAULT 15 AFTER `pause_minutes`;
