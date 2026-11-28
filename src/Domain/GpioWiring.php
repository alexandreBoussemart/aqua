<?php

namespace App\Domain;

/**
 * Câblage du connecteur GPIO 40 broches du Raspberry Pi 4 (numérotation BCM).
 * Source de la page « Câblage GPIO » ; tests/Unit/GpioWiringTest.php vérifie la cohérence avec config/gpio.json
 * (brochage utilisé par le service GPIO scripts/gpio_service.py).
 */
final class GpioWiring
{
    public const TYPE_POWER_3V3 = 'power-3v3';
    public const TYPE_POWER_5V = 'power-5v';
    public const TYPE_GROUND = 'ground';
    public const TYPE_GPIO = 'gpio';
    public const TYPE_ONEWIRE = 'onewire';
    public const TYPE_SENSOR = 'sensor';
    public const TYPE_RELAY = 'relay';
    public const TYPE_LED = 'led';

    /** broche physique => [nom, numéro BCM ou null] */
    public const HEADER = [
        1 => ['3V3', null], 2 => ['5V', null],
        3 => ['GPIO 2 (SDA)', 2], 4 => ['5V', null],
        5 => ['GPIO 3 (SCL)', 3], 6 => ['GND', null],
        7 => ['GPIO 4', 4], 8 => ['GPIO 14 (TXD)', 14],
        9 => ['GND', null], 10 => ['GPIO 15 (RXD)', 15],
        11 => ['GPIO 17', 17], 12 => ['GPIO 18', 18],
        13 => ['GPIO 27', 27], 14 => ['GND', null],
        15 => ['GPIO 22', 22], 16 => ['GPIO 23', 23],
        17 => ['3V3', null], 18 => ['GPIO 24', 24],
        19 => ['GPIO 10 (MOSI)', 10], 20 => ['GND', null],
        21 => ['GPIO 9 (MISO)', 9], 22 => ['GPIO 25', 25],
        23 => ['GPIO 11 (SCLK)', 11], 24 => ['GPIO 8 (CE0)', 8],
        25 => ['GND', null], 26 => ['GPIO 7 (CE1)', 7],
        27 => ['ID_SD', null], 28 => ['ID_SC', null],
        29 => ['GPIO 5', 5], 30 => ['GND', null],
        31 => ['GPIO 6', 6], 32 => ['GPIO 12', 12],
        33 => ['GPIO 13', 13], 34 => ['GND', null],
        35 => ['GPIO 19', 19], 36 => ['GPIO 16', 16],
        37 => ['GPIO 26', 26], 38 => ['GPIO 20', 20],
        39 => ['GND', null], 40 => ['GPIO 21', 21],
    ];

    /**
     * Branchements : broche physique => détail.
     * gpio = nom de l'entrée ou du relais dans config/gpio.json (vérifié par test).
     */
    public const CONNECTIONS = [
        1 => ['type' => self::TYPE_POWER_3V3, 'label' => 'Alimentation sondes DS18B20', 'detail' => 'VDD des sondes + résistance de tirage 4,7 kΩ vers DATA'],
        6 => ['type' => self::TYPE_GROUND, 'label' => 'Masse commune', 'detail' => 'GND sondes et capteurs de niveau'],
        7 => ['type' => self::TYPE_ONEWIRE, 'bcm' => 4, 'label' => 'Sondes DS18B20 (eau + air)', 'detail' => 'Bus 1-Wire (dtoverlay=w1-gpio), les deux sondes en parallèle', 'gpio' => null],
        8 => ['type' => self::TYPE_SENSOR, 'bcm' => 14, 'label' => "Cuve d'eau osmosée : niveau", 'detail' => 'Entrée pull-up ; 0 = niveau bas (sens réglable, page Capteurs). Port série désactivé (enable_uart=0, pas de console série)', 'gpio' => 'cuve_osmose'],
        11 => ['type' => self::TYPE_RELAY, 'bcm' => 17, 'label' => 'Prise 1 : Pompe de brassage 1', 'detail' => 'Entrée IN du module relais 1, borne NC : prise alimentée au repos (Pi éteint)', 'gpio' => 'brassage_1'],
        12 => ['type' => self::TYPE_SENSOR, 'bcm' => 18, 'label' => 'Écumeur : niveau du godet', 'detail' => 'Entrée pull-up ; 0 = godet trop plein', 'gpio' => 'ecumeur_godet'],
        13 => ['type' => self::TYPE_RELAY, 'bcm' => 27, 'label' => 'Prise 2 : Pompe de brassage 2', 'detail' => 'Entrée IN du module relais 2, borne NC : prise alimentée au repos (Pi éteint)', 'gpio' => 'brassage_2'],
        15 => ['type' => self::TYPE_SENSOR, 'bcm' => 22, 'label' => 'Bailling : capteur 3', 'detail' => 'Entrée pull-up ; 0 = niveau bas', 'gpio' => 'bailling_3'],
        16 => ['type' => self::TYPE_SENSOR, 'bcm' => 23, 'label' => 'Osmolateur : niveau trop haut', 'detail' => 'Entrée pull-up ; 1 = niveau trop haut', 'gpio' => 'osmolateur_trop_haut'],
        18 => ['type' => self::TYPE_SENSOR, 'bcm' => 24, 'label' => 'Osmolateur : niveau OK', 'detail' => 'Entrée pull-up ; 0 = remplissage nécessaire', 'gpio' => 'osmolateur_niveau_ok'],
        19 => ['type' => self::TYPE_RELAY, 'bcm' => 10, 'label' => 'Prise 3 : Pompe de brassage 3', 'detail' => 'Entrée IN du module relais 3, borne NC : prise alimentée au repos (Pi éteint)', 'gpio' => 'brassage_3'],
        21 => ['type' => self::TYPE_RELAY, 'bcm' => 9, 'label' => 'Prise 7 : Pompe de remontée', 'detail' => 'Entrée IN du module relais 7, borne NC : prise alimentée au repos (Pi éteint)', 'gpio' => 'pompe_remontee'],
        22 => ['type' => self::TYPE_RELAY, 'bcm' => 25, 'label' => 'Prise 5 : Chauffage', 'detail' => 'Entrée IN du module relais 5, borne NC : prise alimentée au repos (Pi éteint)', 'gpio' => 'chauffage'],
        23 => ['type' => self::TYPE_RELAY, 'bcm' => 11, 'label' => 'Prise 6 : Écumeur', 'detail' => 'Entrée IN du module relais 6, borne NC : prise alimentée au repos (Pi éteint)', 'gpio' => 'ecumeur'],
        24 => ['type' => self::TYPE_SENSOR, 'bcm' => 8, 'label' => 'Bailling : capteur 1', 'detail' => 'Entrée pull-up ; 0 = niveau bas', 'gpio' => 'bailling_1'],
        29 => ['type' => self::TYPE_SENSOR, 'bcm' => 5, 'label' => 'Filtre à rouleau : niveau', 'detail' => 'Entrée pull-up ; 0 = niveau trop haut, papier encrassé (sens réglable, page Capteurs)', 'gpio' => 'filtre_rouleau'],
        30 => ['type' => self::TYPE_GROUND, 'label' => 'Masse capteur filtre à rouleau', 'detail' => 'Deuxième fil du flotteur du filtre à rouleau (broche 29)'],
        32 => ['type' => self::TYPE_LED, 'bcm' => 12, 'label' => "LED d'urgence", 'detail' => "LED rouge : anode (patte longue) via une résistance de 330 Ω, cathode (patte courte) sur la masse broche 34. Allumée si une erreur est active ou si la To Do list n'est pas vide", 'gpio' => 'led_urgence'],
        33 => ['type' => self::TYPE_SENSOR, 'bcm' => 13, 'label' => 'Bailling : capteur 2', 'detail' => 'Entrée pull-up ; 0 = niveau bas', 'gpio' => 'bailling_2'],
        34 => ['type' => self::TYPE_GROUND, 'label' => "Masse LED d'urgence", 'detail' => "Cathode (patte courte) de la LED d'urgence"],
        35 => ['type' => self::TYPE_RELAY, 'bcm' => 19, 'label' => 'Relais 10 (12 V) : Moteur filtre à rouleau', 'detail' => 'Entrée IN du module relais 10, borne NO : + 12 V coupé au repos (Pi éteint) ; watchdog 3 s', 'gpio' => 'moteur_filtre_rouleau'],
        36 => ['type' => self::TYPE_RELAY, 'bcm' => 16, 'label' => 'Prise 4 : Pompe du refuge', 'detail' => 'Entrée IN du module relais 4, borne NC : prise alimentée au repos (Pi éteint)', 'gpio' => 'pompe_refuge'],
        37 => ['type' => self::TYPE_RELAY, 'bcm' => 26, 'label' => 'Relais 8 (12 V) : Pompe osmolateur', 'detail' => 'Entrée IN du module relais 8, borne NO : + 12 V coupé au repos (Pi éteint) ; watchdog 15 s', 'gpio' => 'pompe_osmolateur'],
        39 => ['type' => self::TYPE_GROUND, 'label' => 'Masse des modules relais', 'detail' => 'Reliée au GND des 10 modules relais et au − de l\'alimentation 5 V (masse commune obligatoire)'],
        40 => ['type' => self::TYPE_RELAY, 'bcm' => 21, 'label' => 'Relais 9 (12 V) : Éclairage refuge', 'detail' => 'Entrée IN du module relais 9, borne NO : + 12 V coupé au repos (Pi éteint)', 'gpio' => 'refuge_eclairage'],
    ];

    public const TYPE_LABELS = [
        self::TYPE_POWER_3V3 => 'Alimentation 3,3 V',
        self::TYPE_POWER_5V => 'Alimentation 5 V',
        self::TYPE_GROUND => 'Masse (GND)',
        self::TYPE_ONEWIRE => 'Bus 1-Wire (températures)',
        self::TYPE_SENSOR => 'Capteur de niveau (entrée)',
        self::TYPE_RELAY => 'Relais / prise (sortie)',
        self::TYPE_LED => 'LED (sortie)',
    ];

    /** rallonges posées à l'horizontale, 5 prises chacune */
    public const SOCKETS_PER_STRIP = 5;

    /**
     * Relais dans l'ordre, avec la broche qui les commande : prises des rallonges, ou appareils 12 V si $dc12v.
     * @param array<string, array{n: int, pin: int, contact?: string, watchdog?: int, circuit?: string}> $relays relais de config/gpio.json
     * @return list<array{n: int, name: string, label: string, icon: string, relay: bool, contact: string, bcm: int, pin: int, auto: ?string, free: bool}>
     */
    public static function sockets(array $relays, bool $dc12v = false): array
    {
        $sockets = [];
        foreach ($relays as $name => $relay) {
            if ((($relay['circuit'] ?? '') === '12v') !== $dc12v) {
                continue;
            }
            $equipment = Equipment::RELAYS[$name] ?? ['label' => $name, 'icon' => 'fa-plug'];
            $sockets[] = [
                'n' => $relay['n'],
                'name' => $name,
                'label' => $equipment['label'],
                'icon' => $equipment['icon'],
                'relay' => true,
                'contact' => $relay['contact'] ?? 'NO',
                'bcm' => $relay['pin'],
                'pin' => self::physicalPin($relay['pin']),
                'auto' => $equipment['auto'] ?? null,
                'free' => str_starts_with($name, 'prise_'),
            ];
        }
        usort($sockets, fn(array $a, array $b) => $a['n'] <=> $b['n']);

        return $sockets;
    }

    /**
     * Les 3 rallonges (onglet « Câblage prises ») : 5 prises chacune, sur relais (prises 1 à 8) ou directes.
     * @param array<string, array{n: int, pin: int, contact?: string, watchdog?: int, circuit?: string}> $relays relais de config/gpio.json
     * @return list<array{sockets: list<array<string, mixed>>, summary: string, direct: bool}>
     */
    public static function strips(array $relays): array
    {
        $positions = array_column(self::sockets($relays), null, 'n');
        foreach (Equipment::DIRECT_SOCKETS as $n => $equipment) {
            $positions[$n] = [
                'n' => $n,
                'name' => $equipment['name'] ?? 'libre_' . $n,
                'label' => $equipment['label'] ?? 'Libre',
                'icon' => $equipment['icon'] ?? 'fa-plug',
                'relay' => false,
                'auto' => null,
                'free' => $equipment === null,
            ];
        }
        ksort($positions);
        $strips = [];
        foreach (array_chunk(array_values($positions), self::SOCKETS_PER_STRIP) as $sockets) {
            $onRelay = array_column(array_filter($sockets, fn(array $s) => $s['relay']), 'n');
            $direct = array_column(array_filter($sockets, fn(array $s) => !$s['relay']), 'n');
            $summary = sprintf('prises %d à %d', $sockets[0]['n'], $sockets[count($sockets) - 1]['n']);
            if ($onRelay) {
                $summary .= sprintf(' · relais %d à %d', min($onRelay), max($onRelay));
            }
            if ($direct) {
                $last = array_pop($direct);
                $list = $direct ? implode(', ', $direct) . ' et ' . $last : (string)$last;
                $summary .= $onRelay ? sprintf(' · prise%s %s sans relais', $direct ? 's' : '', $list) : ' · sans relais, branchée directement au secteur';
            }
            $strips[] = ['sockets' => $sockets, 'summary' => $summary, 'direct' => !$onRelay];
        }

        return $strips;
    }

    /** Broche physique (1 à 40) d'un numéro BCM. */
    public static function physicalPin(int $bcm): int
    {
        foreach (self::HEADER as $pin => [, $number]) {
            if ($number === $bcm) {
                return $pin;
            }
        }
        throw new \LogicException(sprintf('GPIO %d absent du connecteur', $bcm));
    }

    /**
     * Ligne à ajouter dans /boot/firmware/config.txt : le firmware met les broches des relais au repos (bobine
     * non alimentée) dès la mise sous tension, avant le démarrage du service GPIO.
     * @param array<string, array{pin: int, active_low?: bool}> $relays relais de config/gpio.json
     * @return list<string>
     */
    public static function bootConfig(array $relays): array
    {
        $levels = [];
        foreach ($relays as $relay) {
            $levels[($relay['active_low'] ?? true) ? 'dh' : 'dl'][] = $relay['pin'];
        }
        $lines = [];
        foreach ($levels as $level => $pins) {
            sort($pins);
            $lines[] = sprintf('gpio=%s=op,%s', implode(',', $pins), $level);
        }

        return $lines;
    }

    public static function pinType(int $pin): string
    {
        if (isset(self::CONNECTIONS[$pin])) {
            return self::CONNECTIONS[$pin]['type'];
        }
        return match (self::HEADER[$pin][0]) {
            '3V3' => self::TYPE_POWER_3V3,
            '5V' => self::TYPE_POWER_5V,
            'GND' => self::TYPE_GROUND,
            default => self::TYPE_GPIO,
        };
    }

    /**
     * Lignes du connecteur (broche impaire à gauche, paire à droite). @return list<array<string, mixed>>
     * @return list<array{left: array<string, mixed>, right: array<string, mixed>}>
     */
    public static function rows(): array
    {
        $rows = [];
        for ($odd = 1; $odd < 40; $odd += 2) {
            $rows[] = ['left' => self::pin($odd), 'right' => self::pin($odd + 1)];
        }

        return $rows;
    }

    /** @return array<string, mixed> */
    private static function pin(int $pin): array
    {
        return [
            'number' => $pin,
            'name' => self::HEADER[$pin][0],
            'type' => self::pinType($pin),
            'connection' => self::CONNECTIONS[$pin] ?? null,
        ];
    }
}
