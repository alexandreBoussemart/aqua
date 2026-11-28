-- Interrupteur de l'osmolateur (Actions rapides de l'accueil) : libellé plus parlant.
UPDATE `core_config_status` SET `label` = 'Activer l''osmolateur', `description` = 'Interrupteur général de l''osmolateur : désactivé, la pompe n''est plus relancée.' WHERE `name` = 'on_off_osmolateur';
