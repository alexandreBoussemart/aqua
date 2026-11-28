-- Mails : envoi des alertes et rappel quotidien de 19 h activés par défaut.
UPDATE `core_config_status` SET `value` = 1 WHERE `name` IN ('mail', 'cron_rappel');
