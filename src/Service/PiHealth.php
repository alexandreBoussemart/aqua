<?php

namespace App\Service;

/**
 * Santé du Raspberry Pi : drapeaux du firmware (get_throttled, lisible dans /sys sans vcgencmd) et température du CPU.
 * Bits : 0 sous-tension, 1 fréquence plafonnée, 2 bridé, 3 limite de température ; bits 16 à 19 : idem « depuis le démarrage ».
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

    /** @var \Closure(): ?string contenu de get_throttled, null si absent (pas un Pi) */
    private \Closure $throttled;

    public function __construct(private readonly SensorReader $sensors, ?\Closure $throttled = null)
    {
        $this->throttled = $throttled ?? static fn(): ?string => is_readable(self::THROTTLED_FILE) ? (string)@file_get_contents(self::THROTTLED_FILE) : null;
    }

    /**
     * @return array{available: bool, flags: ?int, undervoltage: bool, undervoltage_now: bool, overheating: bool, overheating_now: bool, cpu: ?float}
     */
    public function read(): array
    {
        $raw = ($this->throttled)();
        $flags = $raw !== null && preg_match('/^\s*(0x)?([0-9a-f]+)\s*$/i', $raw, $m) ? (int)hexdec($m[2]) : null;
        $cpu = $this->sensors->cpuTemperature();
        $f = $flags ?? 0;

        return [
            'available' => $flags !== null,
            'flags' => $flags,
            'undervoltage' => (bool)($f & (self::UNDERVOLT_NOW | self::UNDERVOLT_SINCE_BOOT)),
            'undervoltage_now' => (bool)($f & self::UNDERVOLT_NOW),
            // bridage sans sous-tension = chaleur (la sous-tension bride aussi le CPU)
            'overheating' => (bool)($f & (self::TEMP_LIMIT_NOW | self::TEMP_LIMIT_SINCE_BOOT)) || ($cpu !== null && $cpu >= self::HOT_CELSIUS)
                || (!($f & (self::UNDERVOLT_NOW | self::UNDERVOLT_SINCE_BOOT)) && (bool)($f & (self::THROTTLED_NOW | self::THROTTLED_SINCE_BOOT | self::CAPPED_NOW))),
            'overheating_now' => (bool)($f & self::TEMP_LIMIT_NOW) || ($cpu !== null && $cpu >= self::HOT_CELSIUS),
            'cpu' => $cpu,
        ];
    }
}
