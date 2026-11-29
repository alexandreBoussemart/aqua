-- Rouleau du filtre : suivi en longueur (demande de l'utilisateur) au lieu d'un nombre d'avances par rouleau.
-- length_m = longueur d'un rouleau neuf (28 m par défaut), advance_cm = papier déroulé par une avance (0 = à renseigner).
ALTER TABLE `filter_roll` ADD COLUMN IF NOT EXISTS `length_m` DECIMAL(5,1) NOT NULL DEFAULT 28.0;
ALTER TABLE `filter_roll` ADD COLUMN IF NOT EXISTS `advance_cm` DECIMAL(5,1) NOT NULL DEFAULT 0.0;
ALTER TABLE `filter_roll` DROP COLUMN IF EXISTS `capacity`;
ALTER TABLE `filter_roll` DROP COLUMN IF EXISTS `last_roll_advances`;
