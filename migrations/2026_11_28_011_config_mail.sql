-- Notifications mail : serveur SMTP, expéditeur et destinataires réglables depuis la page Configuration.
-- Une seule ligne (id = 1). Tant que `host` est vide, l'appli utilise le SMTP de config.json (mailer_dsn ou bloc gmail).
CREATE TABLE IF NOT EXISTS `core_config_mail` (
  `id` TINYINT UNSIGNED NOT NULL PRIMARY KEY,
  `host` VARCHAR(255) NOT NULL DEFAULT '',
  `port` SMALLINT UNSIGNED NOT NULL DEFAULT 587,
  `encryption` VARCHAR(8) NOT NULL DEFAULT 'tls',
  `username` VARCHAR(255) NOT NULL DEFAULT '',
  `password` VARCHAR(255) NOT NULL DEFAULT '',
  `from_email` VARCHAR(255) NOT NULL DEFAULT '',
  `from_name` VARCHAR(255) NOT NULL DEFAULT '',
  `to_email` VARCHAR(1000) NOT NULL DEFAULT '',
  `updated_at` DATETIME NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
INSERT IGNORE INTO `core_config_mail` (`id`) VALUES (1);
