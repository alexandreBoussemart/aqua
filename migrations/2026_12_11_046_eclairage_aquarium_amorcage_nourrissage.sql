-- Accueil : plage d'éclairage de l'aquarium (jour / nuit du calendrier ; prise sans relais, réglage informatif).
INSERT INTO core_config_value (name, value, type, groupe, label, show_time_left, description)
SELECT 'eclairage_aquarium_debut', '10:00', 'time', 3, 'Éclairage de l''aquarium : allumage', 0, 'Heure d''allumage de l''éclairage de l''aquarium (programmateur de la rampe) : début du « jour » sur le calendrier de l''accueil.'
WHERE NOT EXISTS (SELECT 1 FROM core_config_value WHERE name = 'eclairage_aquarium_debut');
INSERT INTO core_config_value (name, value, type, groupe, label, show_time_left, description)
SELECT 'eclairage_aquarium_fin', '22:00', 'time', 3, 'Éclairage de l''aquarium : extinction', 0, 'Heure d''extinction de l''éclairage de l''aquarium : début de la « nuit » sur le calendrier de l''accueil.'
WHERE NOT EXISTS (SELECT 1 FROM core_config_value WHERE name = 'eclairage_aquarium_fin');

-- Bouton « Amorcer les pompes » des Actions rapides : durée de marche des 3 pompes doseuses.
INSERT INTO core_config_value (name, value, type, groupe, label, show_time_left, description)
SELECT 'duree_amorcage_pompes', '15', 'numeric', 5, 'Amorçage des pompes doseuses (secondes)', 0, 'Durée pendant laquelle le bouton « Amorcer les pompes » de l''accueil fait tourner les 3 pompes doseuses ensemble (tuyaux remplis, liquide sans bulles). Entre 1 et 120 secondes.'
WHERE NOT EXISTS (SELECT 1 FROM core_config_value WHERE name = 'duree_amorcage_pompes');

-- Pompe de l'osmolateur : 10 L/min (débit nominal, 0,5 bar), si le débit n'avait pas été mesuré.
UPDATE core_config_value SET value = '10', description = 'Pour afficher l''appoint d''eau osmosée en litres par jour (évaporation). Pompe actuelle : 12 V, 10 L/min nominal, 0,5 bar (le débit réel baisse avec la hauteur de refoulement). Mesure : faire tourner la pompe 1 minute dans un récipient gradué. 0 = inconnu : l''appoint est affiché en secondes de pompe par jour.'
WHERE name = 'debit_pompe_osmolateur' AND (value = '0' OR value = '');

-- Nourrisseur : poissons nourris à 11 h, 16 h et 19 h 30 (1 portion, tous les jours), si aucun créneau n'existe encore.
INSERT INTO feeding_schedule (time, portions, days, enabled)
SELECT t.time, 1, '1234567', 1 FROM (SELECT '11:00' AS time UNION ALL SELECT '16:00' UNION ALL SELECT '19:30') t
WHERE NOT EXISTS (SELECT 1 FROM feeding_schedule);
