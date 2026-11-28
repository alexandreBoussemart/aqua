-- Pompes doseuses : suppression du plafond journalier (restent : calibrage obligatoire, 100 ml et 600 s max. par dose).
ALTER TABLE `dosing_pump` DROP COLUMN IF EXISTS `max_ml_day`;
