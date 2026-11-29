-- Filtre à rouleau : l'avance ne part que si le flotteur signale le niveau haut sans interruption pendant ce délai
-- (évite les avances sur une vague ou un remous), réglé sur la page Filtre à rouleau.
INSERT INTO `core_config_value` (`name`, `value`, `type`, `groupe`, `label`, `show_time_left`, `description`)
SELECT 'delai_niveau_filtre_rouleau', '20', 'numeric', 6, 'Délai niveau haut avant avance (secondes)', 0, 'Le papier n''avance que si le niveau reste haut sans interruption pendant ce délai (évite une avance sur une vague). Entre 0 et 600 secondes.'
WHERE NOT EXISTS (SELECT 1 FROM `core_config_value` WHERE `name` = 'delai_niveau_filtre_rouleau');
