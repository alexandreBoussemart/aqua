<?php

namespace App\Domain;

/**
 * Entités publiées dans Home Assistant par MQTT (découverte automatique) : interrupteurs des prises, boutons
 * d'action, capteurs ; et phrases à dire à Google (via Home Assistant Cloud). Le pont : App\Mqtt\MqttBridge et
 * la commande app:mqtt:bridge (conteneur mqtt).
 */
final class HomeAssistantMqtt
{
    public const BASE = 'myreefpi';
    /** Préfixe d'avant le 2026-12-18 (projet « AQUA ») : ses annonces retenues sont effacées au démarrage du pont. */
    public const LEGACY_BASE = 'aqua';
    public const DISCOVERY = 'homeassistant';
    /** disponibilité du pont (online / offline, retenu ; offline = dernière volonté si la connexion tombe) */
    public const AVAILABILITY = self::BASE . '/status';
    /** Home Assistant publie « online » à son démarrage : on republie alors la découverte */
    public const HA_STATUS = self::DISCOVERY . '/status';

    /** relais exposés en interrupteurs (prises 1 à 7 et éclairage du refuge ; jamais les relais 12 V à watchdog) */
    public const SWITCHES = ['brassage_1', 'brassage_2', 'brassage_3', 'pompe_refuge', 'chauffage', 'ecumeur', 'pompe_remontee', 'refuge_eclairage'];

    /** boutons d'action (Google les voit comme des scènes : « Ok Google, active … ») */
    public const BUTTONS = [
        'nourrir_poissons' => ['name' => 'Nourrir les poissons', 'icon' => 'mdi:fish', 'speech' => 'Nourris les poissons'],
        'nourrir_coraux' => ['name' => 'Nourrir les coraux', 'icon' => 'mdi:flower-tulip', 'speech' => 'Nourris les coraux'],
        'changer_filtre' => ['name' => 'Changer le filtre', 'icon' => 'mdi:paper-roll', 'speech' => 'Change le filtre'],
        'amorcer_pompes' => ['name' => 'Amorcer les pompes', 'icon' => 'mdi:water-pump', 'speech' => 'Amorce les pompes'],
    ];

    /** capteurs (lecture seule) */
    public const SENSORS = [
        'temperature_eau' => ['name' => "Température de l'eau", 'unit' => '°C', 'device_class' => 'temperature', 'state_class' => 'measurement'],
        'temperature_air' => ['name' => "Température de l'air", 'unit' => '°C', 'device_class' => 'temperature', 'state_class' => 'measurement'],
        'etat' => ['name' => 'État', 'icon' => 'mdi:fishbowl-outline'],
        'erreurs' => ['name' => 'Erreurs', 'icon' => 'mdi:alert-circle-outline', 'state_class' => 'measurement'],
        'taches' => ['name' => 'Tâches à faire', 'icon' => 'mdi:clipboard-list-outline', 'state_class' => 'measurement'],
    ];

    public const DEVICE_NAME = 'Aquarium';

    public static function switchCommandTopic(string $key): string
    {
        return self::BASE . '/switch/' . $key . '/set';
    }

    public static function switchStateTopic(string $key): string
    {
        return self::BASE . '/switch/' . $key . '/state';
    }

    public static function buttonTopic(string $key): string
    {
        return self::BASE . '/button/' . $key . '/press';
    }

    public static function sensorTopic(string $key): string
    {
        return self::BASE . '/sensor/' . $key . '/state';
    }

    public const PROBLEM_TOPIC = self::BASE . '/binary_sensor/probleme/state';
    /** détail de l'état (erreurs, tâches, phrase) en attributs du capteur « État » */
    public const ATTRIBUTES_TOPIC = self::BASE . '/sensor/etat/attributes';

    /**
     * Messages vides retenus qui effacent les entités annoncées sous l'ancien préfixe : Home Assistant supprime une
     * entité découverte dont la configuration retenue devient vide (sinon elles resteraient en double, indisponibles).
     *
     * @return array<string, string>
     */
    public static function legacyCleanup(): array
    {
        $messages = [];
        foreach (array_keys(self::discovery('')) as $topic) {
            $parts = explode('/', $topic);
            $parts[2] = self::LEGACY_BASE;
            $messages[implode('/', $parts)] = '';
        }
        $messages[self::LEGACY_BASE . '/status'] = '';

        return $messages;
    }

    /**
     * Messages de découverte (retenus) : topic => configuration JSON.
     * @return array<string, string>
     */
    public static function discovery(string $version): array
    {
        $device = ['identifiers' => [self::BASE], 'name' => self::DEVICE_NAME, 'manufacturer' => 'MyReefPi', 'model' => 'Raspberry Pi 4', 'sw_version' => $version];
        $common = fn(string $component, string $key, string $name) => [
            'name' => $name,
            'unique_id' => self::BASE . '_' . $key,
            'default_entity_id' => $component . '.' . self::BASE . '_' . $key,
            'availability_topic' => self::AVAILABILITY,
            'device' => $device,
        ];
        $messages = [];
        foreach (self::SWITCHES as $key) {
            $messages[self::DISCOVERY . '/switch/' . self::BASE . '/' . $key . '/config'] = $common('switch', $key, Equipment::relayLabel($key)) + [
                'command_topic' => self::switchCommandTopic($key),
                'state_topic' => self::switchStateTopic($key),
                'icon' => 'mdi:' . ($key === 'refuge_eclairage' ? 'lightbulb' : ($key === 'chauffage' ? 'radiator' : 'power-socket-eu')),
            ];
        }
        foreach (self::BUTTONS as $key => $button) {
            $messages[self::DISCOVERY . '/button/' . self::BASE . '/' . $key . '/config'] = $common('button', $key, $button['name']) + [
                'command_topic' => self::buttonTopic($key),
                'payload_press' => 'PRESS',
                'icon' => $button['icon'],
            ];
        }
        foreach (self::SENSORS as $key => $sensor) {
            $config = $common('sensor', $key, $sensor['name']) + ['state_topic' => self::sensorTopic($key)];
            foreach (['unit' => 'unit_of_measurement', 'device_class' => 'device_class', 'state_class' => 'state_class', 'icon' => 'icon'] as $from => $to) {
                if (isset($sensor[$from])) {
                    $config[$to] = $sensor[$from];
                }
            }
            if ($key === 'etat') {
                $config['json_attributes_topic'] = self::ATTRIBUTES_TOPIC;
            }
            $messages[self::DISCOVERY . '/sensor/' . self::BASE . '/' . $key . '/config'] = $config;
        }
        $messages[self::DISCOVERY . '/binary_sensor/' . self::BASE . '/probleme/config'] = $common('binary_sensor', 'probleme', 'Problème') + [
            'state_topic' => self::PROBLEM_TOPIC,
            'device_class' => 'problem',
        ];

        return array_map(static fn(array $c) => json_encode($c, JSON_UNESCAPED_UNICODE | JSON_UNESCAPED_SLASHES | JSON_THROW_ON_ERROR), $messages);
    }

    /**
     * Phrases à dire à Google, par groupe : [phrase directe, phrase d'une routine Google Home (facultative), effet].
     * Les noms courts (« pompe de remontée »…) sont des alias des entités dans Home Assistant.
     * @return array<string, list<array{say: string, routine: ?string, effect: string}>>
     */
    public static function phrases(): array
    {
        $switches = [];
        foreach (self::SWITCHES as $key) {
            // chauffage : alias « Chauffage aquarium » dans Home Assistant (« éteins le chauffage » viserait celui de la maison)
            $name = $key === 'chauffage' ? 'chauffage aquarium' : mb_strtolower(Equipment::relayLabel($key));
            $article = preg_match('/^[aeiouéèh]/u', $name) ? "l'" : (str_starts_with($name, 'pompe') ? 'la ' : 'le ');
            $switches[] = [
                'say' => sprintf('Allume %s%s / Éteins %s%s', $article, $name, $article, $name),
                'routine' => null,
                'effect' => match ($key) {
                    'ecumeur' => "Bascule « Écumeur en marche » (comme le bouton de l'accueil : le cron allume la prise si le godet est OK)",
                    'chauffage' => 'Prise du chauffage (la sécurité de température reste active)',
                    'refuge_eclairage' => "Éclairage du refuge (la plage horaire le rallume / l'éteint au passage suivant)",
                    default => 'Prise ' . Equipment::relayLabel($key),
                },
            ];
        }
        $buttons = [];
        foreach (self::BUTTONS as $key => $button) {
            $buttons[] = [
                'say' => 'Active ' . mb_strtolower($button['name']),
                'routine' => $button['speech'],
                'effect' => match ($key) {
                    'nourrir_poissons' => 'Un repas du nourrisseur des poissons (portions réglées ci-dessus, mode nourrissage compris)',
                    'nourrir_coraux' => 'Un repas du nourrisseur des coraux (portions réglées ci-dessus, mode nourrissage compris)',
                    'changer_filtre' => 'Avance du papier du filtre à rouleau (comme « Avancer maintenant »)',
                    default => 'Les 3 pompes doseuses tournent ensemble (durée d\'amorçage des réglages)',
                },
            ];
        }

        return [
            'Prises' => $switches,
            'Actions' => $buttons,
            'Questions' => [
                ['say' => "Quelle est la température de l'eau de l'aquarium ?", 'routine' => null, 'effect' => "Capteur « Température de l'eau »"],
                ['say' => 'État aquarium', 'routine' => null, 'effect' => 'Phrase lue par le script Home Assistant (encart ci-dessus)'],
            ],
        ];
    }
}
