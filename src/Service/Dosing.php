<?php

namespace App\Service;

use App\Repository\DosingRepository;

/**
 * Pompes doseuses : dose en ml (durée = ml / débit calibré), amorçage, calibrage, créneaux à verser.
 * Sécurités : jamais de dose sans calibrage, durée et quantité bornées par dose,
 * une seule pompe à la fois (verrou fichier), relais à watchdog (TimedRelay).
 */
class Dosing
{
    /** dose maximale d'un coup (ml) et durée maximale de marche (s) */
    public const MAX_DOSE_ML = 100.0;
    public const MAX_RUN_SECONDS = 600.0;
    /** amorçage / calibrage : durée maximale (s) */
    public const MAX_TEST_SECONDS = 120.0;
    /** un créneau manqué (Pi arrêté, cron en retard) est encore versé pendant ce délai, jamais au-delà */
    public const CATCH_UP_MINUTES = 5;
    /** volume de vérification proposé après calibrage */
    public const CHECK_ML = 50.0;

    private readonly TimedRelay $timed;

    public function __construct(
        private readonly DosingRepository $repository,
        Relay $relay,
        private readonly string $lockDir,
        ?\Closure $sleep = null,
    ) {
        $this->timed = new TimedRelay($relay, $sleep);
    }

    /**
     * Durée de marche pour verser $ml (null si non calibrée).
     * @param array{flow_ml_s: ?float} $pump
     */
    public static function secondsFor(array $pump, float $ml): ?float
    {
        return $pump['flow_ml_s'] ? round($ml / $pump['flow_ml_s'], 1) : null;
    }

    /**
     * Verse $ml dans le bac (créneau ou dose manuelle) ; refus journalisé.
     * @throws DosingException|\App\Gpio\GpioException
     * @return float durée de marche (s)
     */
    public function dose(int $pumpId, float $ml, string $kind = 'manuel', ?int $scheduleId = null): float
    {
        $pump = $this->repository->find($pumpId) ?? throw new DosingException("Pompe doseuse $pumpId inconnue.");
        try {
            if ($ml <= 0 || $ml > self::MAX_DOSE_ML) {
                throw new DosingException(sprintf('%s : quantité de %s ml hors bornes (0 à %d ml).', $pump['name'], self::ml($ml), self::MAX_DOSE_ML));
            }
            $seconds = self::secondsFor($pump, $ml) ?? throw new DosingException($pump['name'] . ' : pompe non calibrée, aucune dose possible.');
            if ($seconds > self::MAX_RUN_SECONDS) {
                throw new DosingException(sprintf('%s : %s ml demanderaient %d s de marche (max. %d s).', $pump['name'], self::ml($ml), $seconds, self::MAX_RUN_SECONDS));
            }
        } catch (DosingException $e) {
            $this->repository->log($pumpId, $kind, $ml, 0, false, $e->getMessage(), $scheduleId);
            throw $e;
        }

        $this->locked(fn() => $this->timed->run($pump['relay'], $seconds));
        $this->repository->draw($pumpId, $ml);
        $this->repository->log($pumpId, $kind, $ml, $seconds, true, sprintf('%s : %s ml en %s s', $pump['name'], self::ml($ml), self::ml($seconds)), $scheduleId);

        return $seconds;
    }

    /**
     * Fait tourner la pompe $seconds secondes (amorçage du tuyau, calibrage, vérification dans l'éprouvette) : hors volumes versés.
     * @throws DosingException|\App\Gpio\GpioException
     */
    public function run(int $pumpId, float $seconds, string $kind): void
    {
        $pump = $this->repository->find($pumpId) ?? throw new DosingException("Pompe doseuse $pumpId inconnue.");
        $max = $kind === 'verification' ? self::MAX_RUN_SECONDS : self::MAX_TEST_SECONDS;
        if ($seconds <= 0 || $seconds > $max) {
            throw new DosingException(sprintf('Durée de 1 à %d secondes.', $max));
        }
        $this->locked(fn() => $this->timed->run($pump['relay'], $seconds));
        if ($pump['flow_ml_s']) {
            $this->repository->draw($pumpId, $seconds * $pump['flow_ml_s']); // tiré du bidon (estimé avec le débit connu)
        }
        $this->repository->log($pumpId, $kind, 0, $seconds, true, sprintf('%s : %s pendant %s s', $pump['name'], $kind, self::ml($seconds)));
    }

    /**
     * Calibrage : la pompe a tourné $seconds secondes et versé $measuredMl ml (mesurés à l'éprouvette).
     * @return float débit (ml/s)
     */
    public function calibrate(int $pumpId, float $seconds, float $measuredMl): float
    {
        $pump = $this->repository->find($pumpId) ?? throw new DosingException("Pompe doseuse $pumpId inconnue.");
        if ($seconds <= 0 || $seconds > self::MAX_TEST_SECONDS || $measuredMl <= 0 || $measuredMl > 1000) {
            throw new DosingException('Calibrage : durée de 1 à 120 s et volume mesuré de 0,1 à 1000 ml.');
        }
        $flow = $measuredMl / $seconds;
        $this->repository->setFlow($pumpId, $flow);
        $this->repository->log($pumpId, 'calibrage', 0, $seconds, true, sprintf(
            '%s : calibrée à %s ml/min (%s ml en %s s)', $pump['name'], self::ml($flow * 60), self::ml($measuredMl), self::ml($seconds)
        ));

        return $flow;
    }

    /**
     * Créneaux à verser maintenant : pompe active et calibrée, jour coché, heure passée depuis moins de CATCH_UP_MINUTES,
     * pas encore traité aujourd'hui.
     * @return list<array{id: int, pump_id: int, time: string, ml: float, days: string, enabled: bool}>
     */
    public function due(\DateTimeInterface $now): array
    {
        $pumps = $this->repository->pumps();
        $due = [];
        foreach ($this->repository->schedules() as $s) {
            $pump = $pumps[$s['pump_id']] ?? null;
            if (!$s['enabled'] || !$pump || !$pump['enabled'] || !$pump['flow_ml_s'] || !str_contains($s['days'], $now->format('N'))) {
                continue;
            }
            $at = \DateTimeImmutable::createFromFormat('Y-m-d H:i', $now->format('Y-m-d') . ' ' . $s['time']);
            $late = $at ? ($now->getTimestamp() - $at->getTimestamp()) / 60 : -1;
            if ($late >= 0 && $late < self::CATCH_UP_MINUTES && !$this->repository->scheduleHandledOn($s['id'], $now)) {
                $due[] = $s;
            }
        }

        return $due;
    }

    public static function ml(float $value): string
    {
        return rtrim(rtrim(number_format($value, 1, ',', ''), '0'), ',');
    }

    /** Une seule pompe à la fois (cron et page). @param callable(): void $run */
    private function locked(callable $run): void
    {
        if (!is_dir($this->lockDir)) {
            @mkdir($this->lockDir, 0775, true);
        }
        $handle = fopen($this->lockDir . '/pompes-doseuses.lock', 'c');
        if ($handle === false || !flock($handle, LOCK_EX)) {
            throw new DosingException('Verrou des pompes doseuses indisponible.');
        }
        try {
            $run();
        } finally {
            flock($handle, LOCK_UN);
            fclose($handle);
        }
    }
}
