<?php

namespace App\Service;

use App\Config\AppConfig;
use App\Repository\TemperatureProbeRepository;

/**
 * Lecture des sondes DS18B20 (1-Wire) et de la température du CPU.
 * La sonde de l'eau et celle de l'air sont celles affectées sur la page Configuration (core_config_probe) ;
 * sans affectation (ou table absente), les chemins de config.json servent de repli.
 */
final class SensorReader
{
    public const SERIAL_PATTERN = '/^28-[0-9a-f]{12}$/';

    public function __construct(private readonly AppConfig $config, private readonly ?TemperatureProbeRepository $probes = null)
    {
    }

    public function waterFile(): string
    {
        return $this->roleFile('eau', $this->config->waterSensorFile());
    }

    public function airFile(): string
    {
        return $this->roleFile('air', $this->config->airSensorFile());
    }

    /** @return array<string, string> rôle (eau|air) => numéro, vide si rien n'est affecté ou si la base est indisponible */
    public function assignments(): array
    {
        try {
            return $this->probes?->assignments() ?? [];
        } catch (\Throwable) {
            return [];
        }
    }

    /**
     * Numéros des sondes DS18B20 présentes sur le bus (dossiers 28-… de /sys/bus/w1/devices), triés.
     * @return list<string>
     */
    public function detected(): array
    {
        $serials = array_values(array_filter(
            array_map('basename', glob($this->config->w1DevicesDir() . '/28-*', GLOB_ONLYDIR) ?: []),
            static fn(string $s) => self::isSerial($s)
        ));
        sort($serials);

        return $serials;
    }

    public static function isSerial(string $serial): bool
    {
        return preg_match(self::SERIAL_PATTERN, $serial) === 1;
    }

    /** Fichier w1_slave d'une sonde (numéro 28-…). */
    public function serialFile(string $serial): string
    {
        return $this->config->w1DevicesDir() . '/' . $serial . '/w1_slave';
    }

    private function roleFile(string $role, string $fallback): string
    {
        $serial = $this->assignments()[$role] ?? null;

        return $serial !== null && self::isSerial($serial) ? $this->serialFile($serial) : $fallback;
    }

    /** @throws \RuntimeException si le fichier de la sonde n'existe pas */
    public function readRaw(string $file): string
    {
        if ($file === '' || !is_readable($file)) {
            throw new \RuntimeException("ERREUR - Le fichier : {$file} n'existe pas.");
        }

        return (string)file_get_contents($file);
    }

    /**
     * Format w1_slave : ligne 1 "... crc=xx YES", ligne 2 "... t=25625".
     * Retourne null si CRC invalide, valeur 85000 (erreur de conversion) ou format inattendu.
     */
    public function parse(string $content): ?float
    {
        $lines = preg_split('/\n/', trim($content)) ?: [];
        if (count($lines) < 2 || str_contains($lines[0], 'NO') || !preg_match('/t=(-?\d+)/', $lines[1], $m) || $m[1] === '85000') {
            return null;
        }

        return ((float)$m[1]) / 1000;
    }

    public function read(string $file): ?float
    {
        return $this->parse($this->readRaw($file));
    }

    /** Valeur affichable "25.63°C" ou message d'erreur. */
    public function display(string $file): string
    {
        try {
            $value = $this->read($file);

            return $value === null ? 'Lecture de la sonde invalide' : \App\Twig\AppExtension::number($value) . ' °C';
        } catch (\RuntimeException $e) {
            return $e->getMessage();
        }
    }

    public function cpuTemperature(): ?float
    {
        $file = $this->config->cpuTemperatureFile();
        if (!is_readable($file)) {
            return null;
        }

        return round(((float)file_get_contents($file)) / 1000, 2);
    }
}
