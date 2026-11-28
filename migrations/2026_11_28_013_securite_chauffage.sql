-- Sécurité chauffage : relais du chauffage coupé si la température de l'eau dépasse temperature_max (cron température).
INSERT INTO `core_config_status` (`name`, `value`, `label`, `groupe`, `description`)
SELECT 'securite_chauffage', 1, 'Coupure du chauffage si l''eau est trop chaude', 1, 'Coupe le relais du chauffage quand la température de l''eau dépasse la température maximale, et le rallume quand elle est redescendue de 0,5 °C sous ce seuil (seulement s''il avait été coupé par cette sécurité). Alerte par mail à chaque coupure.'
WHERE NOT EXISTS (SELECT 1 FROM `core_config_status` WHERE `name` = 'securite_chauffage');
INSERT INTO `core_config_state` (`created_at`, `path`, `value`, `error`, `message`, `mail_send`, `exclude_check`, `label`)
SELECT now(), 'chauffage', 'state_0', 0, 'Chauffage - en attente de mesure', 1, 0, 'Chauffage'
WHERE NOT EXISTS (SELECT 1 FROM `core_config_state` WHERE `path` = 'chauffage');
