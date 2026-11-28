-- Pause brassage (bouton de l'accueil) et pompe de remontée (changement d'eau) : prises coupées puis rallumées à la fin de la pause.
-- timer.relays : prises réellement coupées par la pause (seules celles-ci sont rallumées).
ALTER TABLE `timer` ADD COLUMN `relays` VARCHAR(255) NULL DEFAULT NULL AFTER `off_until`;
INSERT INTO core_config_value (name, value, type, groupe, label, show_time_left, description)
SELECT 'timer_brassage', '25 minutes', 'string', 4, 'Durée de pause du brassage', 0, 'Durée pendant laquelle les pompes de brassage allumées sont coupées (bouton « Pause brassage » et « Changement d''eau »), puis rallumées. Ex. « 25 minutes ».'
WHERE NOT EXISTS (SELECT 1 FROM core_config_value WHERE name = 'timer_brassage');
INSERT INTO core_config_value (name, value, type, groupe, label, show_time_left, description)
SELECT 'timer_remontee', '25 minutes', 'string', 4, 'Durée de pause de la pompe de remontée', 0, 'Durée pendant laquelle la pompe de remontée est coupée lors d''un « Changement d''eau », puis rallumée. Ex. « 25 minutes ».'
WHERE NOT EXISTS (SELECT 1 FROM core_config_value WHERE name = 'timer_remontee');
