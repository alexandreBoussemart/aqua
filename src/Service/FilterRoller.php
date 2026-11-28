<?php

namespace App\Service;

use App\Repository\ConfigRepository;
use App\Repository\LogRepository;

/**
 * Filtre à rouleau : avance du papier (moteur 12 V, relais « moteur_filtre_rouleau ») et historique des avances.
 * Utilisé par le cron app:cron:filtre-rouleau et par la page Filtre à rouleau (avance manuelle).
 */
class FilterRoller
{
    public const MOTOR = 'moteur_filtre_rouleau';
    public const DURATION = 'temps_moteur_filtre_rouleau';
    /** début des messages de journal d'une avance (cron : « … avance du papier n/3 », page : « … avance manuelle ») */
    public const LOG_PREFIX = 'Filtre à rouleau - avance';

    /** @var \Closure(float): void */
    private readonly \Closure $sleep;

    public function __construct(
        private readonly Relay $relay,
        private readonly ConfigRepository $config,
        private readonly LogRepository $logs,
        ?\Closure $sleep = null,
    ) {
        $this->sleep = $sleep ?? static fn(float $seconds) => usleep((int)($seconds * 1_000_000));
    }

    /** Durée d'une avance (secondes, bornée : ConfigRepository::BOUNDS). */
    public function duration(): int
    {
        return $this->config->getBounded(self::DURATION);
    }

    /**
     * Fait tourner le moteur $seconds secondes : commande renouvelée toutes les 0,5 s (watchdog de 3 s du service GPIO),
     * moteur coupé quoi qu'il arrive.
     * @throws \App\Gpio\GpioException
     */
    public function advance(?int $seconds = null): int
    {
        $seconds ??= $this->duration();
        try {
            for ($elapsed = 0.0; $elapsed < $seconds; $elapsed += 0.5) {
                $this->relay->on(self::MOTOR);
                ($this->sleep)(min(0.5, $seconds - $elapsed));
            }
        } finally {
            $this->relay->tryOff(self::MOTOR);
        }

        return $seconds;
    }

    /** Avance demandée depuis la page (journalisée). */
    public function advanceManually(): int
    {
        $seconds = $this->advance();
        $this->logs->log(sprintf('%s manuelle du papier (%d s)', self::LOG_PREFIX, $seconds));

        return $seconds;
    }

    /** @return list<array{created_at: string, message: string}> dernières avances (journal, 30 jours max.) */
    public function history(int $limit = 10): array
    {
        return $this->logs->search(self::LOG_PREFIX, $limit);
    }

    public function countSince(\DateTimeInterface $since): int
    {
        return $this->logs->countSince(self::LOG_PREFIX, $since);
    }
}
