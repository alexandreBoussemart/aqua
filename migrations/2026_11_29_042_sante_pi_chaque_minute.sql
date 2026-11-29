-- Santé du Pi : lecture toutes les 2 s pendant chaque minute (l'alarme de sous-tension du pilote rpi_volt ne dure que 2 s).
UPDATE `cron_task` SET `expression` = '* * * * *' WHERE `name` = 'app:cron:sante-pi' AND `expression` = '*/5 * * * *';
