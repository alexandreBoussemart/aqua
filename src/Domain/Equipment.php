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
    public const CHAUFFAGE = 'chauffage';
    public const FILTRE_ROULEAU = 'filtre_rouleau';
    public const TEMPERATURE = 'temperature';
    public const TEMPERATURE_AIR = 'temperature_air';
    public const TEMPERATURE_RPI = 'temperature_rpi';

    public const CONTROLE_ECUMEUR = 'controle_ecumeur';
    public const CONTROLE_BAILLING = 'controle_bailling';
    public const CONTROLE_OSMOLATEUR = 'controle_osmolateur';
    public const CONTROLE_TEMPERATURE = 'controle_temperature';
    public const CONTROLE_CUVE_OSMOSE = 'controle_cuve_osmose';
    public const CONTROLE_FILTRE_ROULEAU = 'controle_filtre_rouleau';

    /** contrôle => message d'erreur si l'équipement ne s'est pas manifesté depuis 1 minute */
    public const CONTROLES = [
        self::CONTROLE_BAILLING => 'Cron - ERREUR - script bailling',
        self::CONTROLE_ECUMEUR => 'Cron - ERREUR - script écumeur',
        self::CONTROLE_OSMOLATEUR => 'Cron - ERREUR - script osmolateur',
        self::CONTROLE_TEMPERATURE => 'Cron - ERREUR - script température',
        self::CONTROLE_CUVE_OSMOSE => 'Cron - ERREUR - script cuve eau osmosée',
        self::CONTROLE_FILTRE_ROULEAU => 'Cron - ERREUR - script filtre à rouleau',
    ];

    public const DISABLE_ALL_CRON = 'disable_all_cron';

    /** LED d'urgence (config/gpio.json, section leds) et son interrupteur */
    public const LED_URGENCE = 'led_urgence';

    /** équipements pouvant être mis en pause (timer) => libellé */
    public const PAUSABLE = [
        self::ECUMEUR => "L'écumeur",
        self::OSMOLATEUR => "L'osmolateur",
    ];

    /**
     * Relais (noms de config/gpio.json, dans l'ordre des relais) : prises 1 à 7 des rallonges (relais 1 à 7) puis
     * appareils 12 V sur l'alimentation commune (relais 8 à 10, circuit « 12v » dans gpio.json).
     * label, icon (Font Awesome 4), auto = ce qui pilote la prise automatiquement (un changement manuel peut être annulé).
     */
    public const RELAYS = [
        'brassage_1' => ['label' => 'Pompe de brassage 1', 'icon' => 'fa-refresh'],
        'brassage_2' => ['label' => 'Pompe de brassage 2', 'icon' => 'fa-refresh'],
        'brassage_3' => ['label' => 'Pompe de brassage 3', 'icon' => 'fa-refresh'],
        'pompe_refuge' => ['label' => 'Pompe du refuge', 'icon' => 'fa-recycle'],
        'chauffage' => ['label' => 'Chauffage', 'icon' => 'fa-fire', 'auto' => 'coupé si l\'eau dépasse la température max.'],
        'ecumeur' => ['label' => 'Écumeur', 'icon' => 'fa-filter', 'auto' => 'cron écumeur'],
        'pompe_remontee' => ['label' => 'Pompe de remontée', 'icon' => 'fa-arrow-circle-up'],
        'pompe_osmolateur' => ['label' => 'Pompe osmolateur', 'icon' => 'fa-tint', 'auto' => 'cron osmolateur', 'dc12v' => true],
        'refuge_eclairage' => ['label' => 'Éclairage refuge', 'icon' => 'fa-leaf', 'auto' => 'plage horaire du refuge', 'dc12v' => true],
        'moteur_filtre_rouleau' => ['label' => 'Moteur filtre à rouleau', 'icon' => 'fa-film', 'auto' => 'avance du papier quand le niveau monte ; allumé à la main, coupé au bout de 3 s', 'dc12v' => true],
    ];

    /** Prises sans relais, toujours alimentées : n° de prise => appareil (null = prise libre). */
    public const DIRECT_SOCKETS = [
        8 => null,
        9 => null,
        10 => null,
        11 => ['name' => 'eclairage_aquarium', 'label' => 'Éclairage aquarium', 'icon' => 'fa-sun-o'],
        12 => ['name' => 'eclairage_decante', 'label' => 'Éclairage décante', 'icon' => 'fa-lightbulb-o'],
        13 => ['name' => 'alimentation_raspberry', 'label' => 'Alimentation Raspberry', 'icon' => 'fa-power-off'],
        14 => null,
        15 => null,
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
