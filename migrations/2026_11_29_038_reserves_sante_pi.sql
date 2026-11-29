-- Réserves : niveau estimé des bidons des pompes doseuses (capacité, reste, date de remplissage) et du rouleau de papier
-- du filtre (avances depuis la pose du rouleau, capacité) ; santé du Pi (sous-tension, surchauffe). États, crons.
ALTER TABLE `dosing_pump` ADD COLUMN IF NOT EXISTS `container_ml` INT UNSIGNED NOT NULL DEFAULT 5000;
ALTER TABLE `dosing_pump` ADD COLUMN IF NOT EXISTS `remaining_ml` DECIMAL(8,1) NULL DEFAULT NULL;
ALTER TABLE `dosing_pump` ADD COLUMN IF NOT EXISTS `filled_at` DATETIME NULL DEFAULT NULL;
CREATE TABLE IF NOT EXISTS `filter_roll` (
  `id` TINYINT UNSIGNED NOT NULL,
  `changed_at` DATETIME NULL,
  `advances` INT UNSIGNED NOT NULL DEFAULT 0,
  `capacity` INT UNSIGNED NOT NULL DEFAULT 0,
  `last_roll_advances` INT UNSIGNED NULL,
  PRIMARY KEY (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;
INSERT IGNORE INTO `filter_roll` (`id`) VALUES (1);
INSERT INTO `core_config_state` (`created_at`, `path`, `value`, `error`, `message`, `mail_send`, `exclude_check`, `label`)
SELECT now(), 'bidons', 'state_0', 0, 'Bidons des pompes doseuses - en attente de vérification', 1, 0, 'Bidons Balling'
WHERE NOT EXISTS (SELECT 1 FROM `core_config_state` WHERE `path` = 'bidons');
INSERT INTO `core_config_state` (`created_at`, `path`, `value`, `error`, `message`, `mail_send`, `exclude_check`, `label`)
SELECT now(), 'rouleau', 'state_0', 0, 'Rouleau du filtre - en attente de vérification', 1, 0, 'Rouleau du filtre'
WHERE NOT EXISTS (SELECT 1 FROM `core_config_state` WHERE `path` = 'rouleau');
INSERT INTO `core_config_state` (`created_at`, `path`, `value`, `error`, `message`, `mail_send`, `exclude_check`, `label`)
SELECT now(), 'sante_pi', 'state_0', 0, 'Santé du Pi - en attente de vérification', 1, 0, 'Santé du Pi'
WHERE NOT EXISTS (SELECT 1 FROM `core_config_state` WHERE `path` = 'sante_pi');
INSERT IGNORE INTO `cron_task` (`name`, `expression`) VALUES ('app:cron:reserves', '12 * * * *');
UPDATE `cron_task` SET `expression` = '12 * * * *' WHERE `name` = 'app:cron:reserves' AND `expression` = '* * * * *';
INSERT IGNORE INTO `cron_task` (`name`, `expression`) VALUES ('app:cron:sante-pi', '*/5 * * * *');
UPDATE `cron_task` SET `expression` = '*/5 * * * *' WHERE `name` = 'app:cron:sante-pi' AND `expression` = '* * * * *';
