-- Suivi de l'évaporation : durée de chaque remplissage de l'osmolateur (appoint compris), débit de la pompe, alerte quotidienne.
CREATE TABLE IF NOT EXISTS `osmo_fill` (
  `id` INT UNSIGNED NOT NULL AUTO_INCREMENT,
  `created_at` DATETIME NOT NULL,
  `seconds` DECIMAL(7,1) NOT NULL,
  PRIMARY KEY (`id`),
  KEY `idx_osmo_fill_created_at` (`created_at`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;
INSERT INTO core_config_value (name, value, type, groupe, label, show_time_left, description)
SELECT 'debit_pompe_osmolateur', '0', 'numeric', 5, 'Débit de la pompe de l''osmolateur (L/min)', 0, 'Pour afficher l''appoint d''eau osmosée en litres par jour (évaporation). Mesure : faire tourner la pompe 1 minute dans un récipient gradué. 0 = inconnu : l''appoint est affiché en secondes de pompe par jour.'
WHERE NOT EXISTS (SELECT 1 FROM core_config_value WHERE name = 'debit_pompe_osmolateur');
INSERT IGNORE INTO cron_task (name, expression) VALUES ('app:cron:evaporation', '50 7 * * *');
UPDATE cron_task SET expression = '50 7 * * *' WHERE name = 'app:cron:evaporation' AND expression = '* * * * *';
