-- LED d'urgence (GPIO 12) : allumée tant qu'une erreur est active ou que la To Do list n'est pas vide (cron app:cron:led-urgence).
INSERT INTO `core_config_status` (`name`, `value`, `label`, `groupe`, `description`)
SELECT 'led_urgence', 1, 'LED d''urgence', 3, 'Allume la LED d''urgence du boîtier tant qu''un équipement est en erreur ou qu''une tâche est à faire dans la To Do list (cuve à remplir, entretien en retard…). Désactivée : la LED reste éteinte.'
WHERE NOT EXISTS (SELECT 1 FROM `core_config_status` WHERE `name` = 'led_urgence');
