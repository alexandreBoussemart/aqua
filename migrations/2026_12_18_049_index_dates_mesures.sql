-- Index sur la date des tables de mesures et de logs : graphiques (période), dernières valeurs et purges filtrent
-- sur created_at ; sans index, chaque requête parcourait toute la table (dizaines de milliers de lignes).
CREATE INDEX IF NOT EXISTS `idx_created_at` ON `data_temperature_eau` (`created_at`);
CREATE INDEX IF NOT EXISTS `idx_created_at` ON `data_temperature_air` (`created_at`);
CREATE INDEX IF NOT EXISTS `idx_created_at` ON `data_temperature_rpi` (`created_at`);
CREATE INDEX IF NOT EXISTS `idx_created_at` ON `log` (`created_at`);
CREATE INDEX IF NOT EXISTS `idx_created_at` ON `log_mail` (`created_at`);
