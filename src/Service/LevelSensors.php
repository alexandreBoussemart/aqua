<?php

namespace App\Service;

use App\Gpio\GpioClient;
use App\Repository\SensorConfigRepository;

/**
 * Lecture des capteurs de niveau pour les crons : valeurs brutes du service GPIO remises dans le sens par défaut
 * (App\Domain\Levels::SENSORS) selon le réglage « sens » de la page Capteurs. Seul endroit où le sens est appliqué.
 */
class LevelSensors
{
    /** le réglage est relu au plus toutes les 30 s (l'osmolateur lit ses capteurs deux fois par seconde) */
    private const CACHE_SECONDS = 30;

    /** @var array<string, bool>|null */
    private ?array $inversions = null;
    private float $loadedAt = 0;

    public function __construct(
        private readonly GpioClient $gpio,
        private readonly SensorConfigRepository $config,
        private readonly \Closure|null $clock = null,
    ) {
    }

    /**
     * @param list<string> $inputs
     * @return array<string, int>
     */
    public function read(array $inputs): array
    {
        return $this->normalize($this->gpio->read($inputs));
    }

    /**
     * @param list<string> $inputs
     * @return array<string, int>|null null si les deux lectures diffèrent
     */
    public function readStable(array $inputs, float $delaySeconds): ?array
    {
        $values = $this->gpio->readStable($inputs, $delaySeconds);

        return $values === null ? null : $this->normalize($values);
    }

    /**
     * @param array<string, int> $raw
     * @return array<string, int>
     */
    public function normalize(array $raw): array
    {
        $inversions = $this->inversions();
        foreach ($raw as $name => $value) {
            $raw[$name] = !empty($inversions[$name]) ? 1 - (int)$value : (int)$value;
        }

        return $raw;
    }

    /** @return array<string, bool> */
    public function inversions(): array
    {
        $now = $this->clock ? ($this->clock)() : microtime(true);
        if ($this->inversions === null || $now - $this->loadedAt > self::CACHE_SECONDS) {
            $this->inversions = $this->config->inversions();
            $this->loadedAt = $now;
        }

        return $this->inversions;
    }
}
