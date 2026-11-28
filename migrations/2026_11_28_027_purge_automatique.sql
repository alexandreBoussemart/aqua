-- Purge automatique des mesures de température et des journaux de plus de 30 jours : chaque nuit à 3 h 15.
INSERT IGNORE INTO `cron_task` (`name`, `expression`) VALUES ('app:cron:purge', '15 3 * * *');
UPDATE `cron_task` SET `expression` = '15 3 * * *' WHERE `name` = 'app:cron:purge' AND `expression` = '* * * * *';
