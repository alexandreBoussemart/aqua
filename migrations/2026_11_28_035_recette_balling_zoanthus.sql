-- Recette Zoanthus (358 g de chlorure de calcium dihydraté pour 5 L) : 71,6 g/L par défaut au lieu de 72.
ALTER TABLE `dosing_balling` ALTER `ca_g_per_l` SET DEFAULT 71.6;
UPDATE `dosing_balling` SET `ca_g_per_l` = 71.6 WHERE `ca_g_per_l` = 72.0;
