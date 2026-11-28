-- Alerte d'espace disque (carte SD du Pi) : vérifiée chaque heure, erreur à partir de 85 % (mail, iPhone, LED, To Do).
INSERT INTO `core_config_state` (`created_at`, `path`, `value`, `error`, `message`, `mail_send`, `exclude_check`, `label`)
SELECT now(), 'disque', 'state_0', 0, 'Espace disque - en attente de vérification', 1, 0, 'Espace disque'
WHERE NOT EXISTS (SELECT 1 FROM `core_config_state` WHERE `path` = 'disque');
INSERT IGNORE INTO `cron_task` (`name`, `expression`) VALUES ('app:cron:disque', '7 * * * *');
UPDATE `cron_task` SET `expression` = '7 * * * *' WHERE `name` = 'app:cron:disque' AND `expression` = '* * * * *';
