-- Nourrisseur des coraux (relais 15, GPIO 14, connecteur ex-sondes pH / ORP / salinité) : 2e nourrisseur, mêmes tables.
-- feeder : 1 = poissons (nourrisseur d'origine), 2 = coraux ; durée d'une portion propre à chaque nourrisseur.
ALTER TABLE `feeding_settings` ADD COLUMN IF NOT EXISTS `portion_seconds_coraux` DECIMAL(5,1) NOT NULL DEFAULT 1.0 AFTER `portion_seconds`;
ALTER TABLE `feeding_schedule` ADD COLUMN IF NOT EXISTS `feeder` TINYINT UNSIGNED NOT NULL DEFAULT 1 AFTER `id`;
ALTER TABLE `feeding_log` ADD COLUMN IF NOT EXISTS `feeder` TINYINT UNSIGNED NOT NULL DEFAULT 1 AFTER `schedule_id`;
-- Coraux nourris le lundi et le jeudi à 19 h 30 (ancien rappel « Nourriture coraux », donné à la main), 1 portion.
INSERT INTO `feeding_schedule` (`feeder`, `time`, `portions`, `days`, `enabled`)
SELECT 2, '19:30', 1, '14', 1 WHERE NOT EXISTS (SELECT 1 FROM `feeding_schedule` WHERE `feeder` = 2);
UPDATE `core_config_status` SET `label` = 'Nourrissage automatique', `description` = 'Les deux nourrisseurs (poissons et coraux) distribuent les portions programmées (page Nourrissage). Désactivé : aucun nourrissage automatique.' WHERE `name` = 'nourrissage';
