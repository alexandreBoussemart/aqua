-- Rouleau du filtre : papier suivi en secondes de moteur × vitesse du papier (cm/s), calibrée par Start / Stop sur la page
-- (ou déduite de la longueur d'une avance saisie). Reprise des valeurs : avance (cm) / durée d'avance, avances × durée.
ALTER TABLE `filter_roll` ADD COLUMN IF NOT EXISTS `motor_seconds` DECIMAL(10,1) NOT NULL DEFAULT 0;
ALTER TABLE `filter_roll` ADD COLUMN IF NOT EXISTS `cm_per_s` DECIMAL(7,3) NOT NULL DEFAULT 0;
UPDATE `filter_roll` SET
  `cm_per_s` = `advance_cm` / COALESCE((SELECT CAST(`value` AS DECIMAL(6,1)) FROM `core_config_value` WHERE `name` = 'temps_moteur_filtre_rouleau' AND `value` + 0 > 0 LIMIT 1), 5),
  `motor_seconds` = `advances` * COALESCE((SELECT CAST(`value` AS DECIMAL(6,1)) FROM `core_config_value` WHERE `name` = 'temps_moteur_filtre_rouleau' AND `value` + 0 > 0 LIMIT 1), 5);
ALTER TABLE `filter_roll` DROP COLUMN IF EXISTS `advance_cm`;
