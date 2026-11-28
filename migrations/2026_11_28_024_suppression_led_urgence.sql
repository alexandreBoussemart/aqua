-- LED d'urgence supprimée (GPIO 12 réutilisé pour le nourrisseur) : interrupteur et tâche planifiée retirés.
DELETE FROM `core_config_status` WHERE `name` = 'led_urgence';
DELETE FROM `cron_task` WHERE `name` = 'app:cron:led-urgence';
