# Base de test de la CI (test de bout en bout)

Importée au premier démarrage de MariaDB par `docker-compose.ci.yml` :

- `01-structure.sql` : structure de toutes les tables, **sans aucune donnée** ;
- `02-config.sql` : lignes de configuration non sensibles (réglages, interrupteurs, états, crons, migrations appliquées, pompes doseuses, nourrisseur, sens des capteurs) ;
- `03-defaults.sql` : lignes vides des tables qui contiennent des secrets en production (ntfy, jeton Home Assistant, SMTP).

Les migrations ajoutées ensuite s'appliquent par-dessus (`app:db:migrate` dans la CI). Pour rafraîchir la base de test après de nombreuses migrations :

```bash
docker exec myreefpi-db mariadb-dump -uroot -proot --no-data --skip-comments --skip-dump-date myreefpi > docker/ci/initdb/01-structure.sql
docker exec myreefpi-db mariadb-dump -uroot -proot --no-create-info --skip-comments --skip-dump-date --skip-extended-insert aqua \
  core_config_value core_config_status core_config_state last_activity cron_task app_migration dosing_pump feeding_settings core_config_sensor \
  > docker/ci/initdb/02-config.sql
```

Ne jamais y exporter `core_config_push`, `core_config_api`, `core_config_mail` ni de mesures ou de journaux.
