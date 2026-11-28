-- Notifications iPhone : envoi à partir du niveau « Info » par défaut (rapport de 8 h compris, défini dans le code).
ALTER TABLE `core_config_push` MODIFY `min_level` VARCHAR(16) NOT NULL DEFAULT 'info';
UPDATE `core_config_push` SET `min_level` = 'info' WHERE `id` = 1;
DELETE FROM `core_config_alert_level` WHERE `source` = 'rapport' AND `level` = 'aucune';
