<?php

namespace App\Service;

/**
 * Santé du Raspberry Pi : sous-tension et surchauffe.
 * Sources (lisibles dans /sys sans vcgencmd) : drapeaux du firmware `get_throttled` quand le noyau les expose (bits 0
 * sous-tension, 1 fréquence plafonnée, 2 bridé, 3 limite de température ; 16 à 19 : idem « depuis le démarrage »),
 * sinon l'alarme du pilote `rpi_volt` (hwmon, in0_lcrit_alarm : sous-tension sur les 2 dernières secondes, c'est
 * pourquoi le cron la surveille en continu), et la température du CPU.
 * Une sous-tension (alimentation trop faible, câble trop fin) provoque plantages et cartes SD abîmées.
 */
class PiHealth
{
    public const THROTTLED_FILE = '/sys/devices/platform/soc/soc:firmware/get_throttled';
    /** à partir de 80 °C, le Pi 4 baisse sa fréquence */
    public const HOT_CELSIUS = 80.0;

    private const UNDERVOLT_NOW = 0x1;
    private const CAPPED_NOW = 0x2;
    private const THROTTLED_NOW = 0x4;
    private const TEMP_LIMIT_NOW = 0x8;
    private const UNDERVOLT_SINCE_BOOT = 0x10000;
    private const THROTTLED_SINCE_BOOT = 0x40000;
    private const TEMP_LIMIT_SINCE_BOOT = 0x80000;

    /** @var \Closure(): ?string contenu de get_throttled, null si absent */
    private \Closure $throttled;
    /** @var \Closure(): ?string contenu de in0_lcrit_alarm du pilote rpi_volt, null si absent */
    private \Closure $voltAlarm;

    public function __construct(private readonly SensorReader $sensors, ?\Closure $throttled = null, ?\Closure $voltAlarm = null)
    {
        $this->throttled = $throttled ?? static fn(): ?string => is_readable(self::THROTTLED_FILE) ? (string)@file_get_contents(self::THROTTLED_FILE) : null;
        $this->voltAlarm = $voltAlarm ?? static function (): ?string {
            foreach (glob('/sys/class/hwmon/hwmon*/name') ?: [] as $name) {
                if (trim((string)@file_get_contents($name)) === 'rpi_volt') {
                    $alarm = dirname($name) . '/in0_lcrit_alarm';

                    return is_readable($alarm) ? (string)@file_get_contents($alarm) : null;
                }
            }

            return null;
        };
    }

    /**
     * @return array{available: bool, source: ?string, flags: ?int, undervoltage: bool, undervoltage_now: bool, overheating: bool, overheating_now: bool, cpu: ?float}
     */
    public function read(): array
    {
        $raw = ($this->throttled)();
        $flags = $raw !== null && preg_match('/^\s*(0x)?([0-9a-f]+)\s*$/i', $raw, $m) ? (int)hexdec($m[2]) : null;
        $alarm = $flags === null ? ($this->voltAlarm)() : null;
        $alarmNow = $alarm !== null && trim($alarm) === '1';
        $cpu = $this->sensors->cpuTemperature();
        $f = $flags ?? 0;
        $undervolt = (bool)($f & (self::UNDERVOLT_NOW | self::UNDERVOLT_SINCE_BOOT)) || $alarmNow;

        return [
            'available' => $flags !== null || $alarm !== null,
            'source' => $flags !== null ? 'get_throttled' : ($alarm !== null ? 'rpi_volt' : null),
            'flags' => $flags,
            'undervoltage' => $undervolt,
            'undervoltage_now' => (bool)($f & self::UNDERVOLT_NOW) || $alarmNow,
            // bridage sans sous-tension = chaleur (la sous-tension bride aussi le CPU)
            'overheating' => (bool)($f & (self::TEMP_LIMIT_NOW | self::TEMP_LIMIT_SINCE_BOOT)) || ($cpu !== null && $cpu >= self::HOT_CELSIUS)
                || (!$undervolt && (bool)($f & (self::THROTTLED_NOW | self::THROTTLED_SINCE_BOOT | self::CAPPED_NOW))),
            'overheating_now' => (bool)($f & self::TEMP_LIMIT_NOW) || ($cpu !== null && $cpu >= self::HOT_CELSIUS),
            'cpu' => $cpu,
        ];
    }
}
