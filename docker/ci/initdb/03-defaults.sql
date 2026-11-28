-- Tables contenant des secrets en production : lignes par défaut vides (jamais copiées depuis une vraie base).
INSERT IGNORE INTO `core_config_push` (`id`) VALUES (1);
INSERT IGNORE INTO `core_config_api` (`id`) VALUES (1);
INSERT IGNORE INTO `core_config_mail` (`id`) VALUES (1);
