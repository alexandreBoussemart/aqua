-- Pause du filtre à rouleau (bouton de l'accueil et « Changement d'eau ») : aucune avance du papier pendant la pause.
INSERT INTO core_config_value (name, value, type, groupe, label, show_time_left, description)
SELECT 'timer_filtre_rouleau', '25 minutes', 'string', 4, 'Durée de pause du filtre à rouleau', 0, 'Durée pendant laquelle le papier du filtre à rouleau n''avance pas (bouton « Pause filtre à rouleau » et « Changement d''eau »). Ex. « 25 minutes ».'
WHERE NOT EXISTS (SELECT 1 FROM core_config_value WHERE name = 'timer_filtre_rouleau');
