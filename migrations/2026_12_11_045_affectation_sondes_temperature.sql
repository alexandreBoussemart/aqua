-- Affectation des sondes DS18B20 (bus 1-Wire) : quelle sonde (numéro 28-…) mesure l'eau, laquelle l'air.
-- Choisie sur la page Configuration › Entretien ; sans ligne ici, config.json (file_temperature_eau / _air) sert de repli.
CREATE TABLE IF NOT EXISTS `core_config_probe` (
  `role` VARCHAR(8) NOT NULL PRIMARY KEY,
  `serial` VARCHAR(32) NOT NULL,
  `updated_at` DATETIME NULL,
  UNIQUE KEY `uniq_probe_serial` (`serial`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
