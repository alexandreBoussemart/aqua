-- Rappel de nettoyage du refuge : 45 jours par défaut (au lieu de 12).
UPDATE `core_config_value` SET `value` = '45' WHERE `name` = 'check_clean_refuge';
