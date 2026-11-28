<?php

namespace App\Domain;

/**
 * Codes utilisés dans core_config_status / core_config_state / last_activity / timer.
 */
final class Equipment
{
    public const OSMOLATEUR = 'osmolateur';
    public const ECUMEUR = 'ecumeur';
    public const BAILLING = 'bailling';
    public const CUVE_OSMOSE = 'cuve_osmose';
    public const TEMPERATURE = 'temperature';
    public const TEMPERATURE_AIR = 'temperature_air';
    public const TEMPERATURE_RPI = 'temperature_rpi';

    public const CONTROLE_ECUMEUR = 'controle_ecumeur';
    public const CONTROLE_BAILLING = 'controle_bailling';
    public const CONTROLE_OSMOLATEUR = 'controle_osmolateur';
    public const CONTROLE_TEMPERATURE = 'controle_temperature';
    public const CONTROLE_CUVE_OSMOSE = 'controle_cuve_osmose';

    /** contrôle => message d'erreur si l'équipement ne s'est pas manifesté depuis 1 minute */
    public const CONTROLES = [
        self::CONTROLE_BAILLING => 'Cron - ERREUR - script bailling',
        self::CONTROLE_ECUMEUR => 'Cron - ERREUR - script écumeur',
        self::CONTROLE_OSMOLATEUR => 'Cron - ERREUR - script osmolateur',
        self::CONTROLE_TEMPERATURE => 'Cron - ERREUR - script température',
        self::CONTROLE_CUVE_OSMOSE => 'Cron - ERREUR - script cuve eau osmosée',
    ];

    public const DISABLE_ALL_CRON = 'disable_all_cron';

    /** équipements pouvant être mis en pause (timer) => libellé */
    public const PAUSABLE = [
        self::ECUMEUR => "L'écumeur",
        self::OSMOLATEUR => "L'osmolateur",
    ];

    /**
     * Relais / prises (noms de config/gpio.json, dans l'ordre des prises) :
     * label, icon (Font Awesome 4), auto = cron qui pilote la prise (un changement manuel peut être annulé au tour suivant),
     * locked = non pilotable depuis l'interface.
     */
    public const RELAYS = [
        'brassage_1' => ['label' => 'Pompe de brassage 1', 'icon' => 'fa-refresh'],
        'brassage_2' => ['label' => 'Pompe de brassage 2', 'icon' => 'fa-refresh'],
        'brassage_3' => ['label' => 'Pompe de brassage 3', 'icon' => 'fa-refresh'],
        'pompe_osmolateur' => ['label' => 'Pompe osmolateur', 'icon' => 'fa-tint', 'auto' => 'cron osmolateur'],
        'pompe_remontee' => ['label' => 'Pompe de remontée', 'icon' => 'fa-arrow-circle-up'],
        'pompe_refuge' => ['label' => 'Pompe du refuge', 'icon' => 'fa-recycle'],
        'ecumeur' => ['label' => 'Écumeur', 'icon' => 'fa-filter', 'auto' => 'cron écumeur'],
        'refuge_eclairage' => ['label' => 'Éclairage refuge', 'icon' => 'fa-leaf', 'auto' => 'plage horaire du refuge'],
        'eclairage_aquarium' => ['label' => 'Éclairage aquarium', 'icon' => 'fa-sun-o'],
        'eclairage_decante' => ['label' => 'Éclairage décante', 'icon' => 'fa-lightbulb-o'],
        'chauffage' => ['label' => 'Chauffage', 'icon' => 'fa-fire'],
        'alimentation_raspberry' => ['label' => 'Alimentation Raspberry', 'icon' => 'fa-power-off', 'locked' => true],
        'prise_13' => ['label' => 'Prise 13', 'icon' => 'fa-plug'],
        'prise_14' => ['label' => 'Prise 14', 'icon' => 'fa-plug'],
        'prise_15' => ['label' => 'Prise 15', 'icon' => 'fa-plug'],
    ];

    public static function relayLabel(string $relay): string
    {
        return self::RELAYS[$relay]['label'] ?? $relay;
    }

    /** Rappels hebdomadaires (mail quotidien + calendrier du dashboard) */
    public const WEEKLY_FEEDING = [
        'Mon' => ['surgele' => 'Nourriture congelée', 'coraux' => 'Nourriture coraux', 'bacterie' => 'Bactérie', 'algue' => 'Algue'],
        'Tue' => ['surgele' => 'Nourriture congelée'],
        'Wed' => ['surgele' => 'Nourriture congelée', 'algue' => 'Algue'],
        'Thu' => ['surgele' => 'Nourriture congelée', 'coraux' => 'Nourriture coraux'],
        'Fri' => ['surgele' => 'Nourriture congelée', 'algue' => 'Algue'],
        'Sat' => ['surgele' => 'Nourriture congelée'],
        'Sun' => ['surgele' => 'Nourriture congelée'],
    ];

    public const FEEDING_COLORS = [
        'surgele' => '#3a87ad',
        'coraux' => '#E74C3C',
        'bacterie' => '#9B59B6',
        'algue' => '#1ABB9C',
    ];
}
