<?php

namespace App\Service;

use App\Repository\FeedingRepository;

/**
 * Nourrissage automatique : nourrisseur à moteur 12 V (relais « nourrisseur », watchdog 3 s).
 * Une portion = PORTION seconds de marche (réglable). Créneaux heure / jours / portions, versés une seule fois par jour,
 * rattrapés seulement dans les CATCH_UP_MINUTES ; « désactiver aujourd'hui » (accueil) saute les créneaux restants du jour.
 */
class Feeding
{
    public const RELAY = 'nourrisseur';
    public const MAX_PORTIONS = 10;
    public const MAX_SECONDS = 120.0;
    public const CATCH_UP_MINUTES = 5;

    private readonly TimedRelay $timed;

    public function __construct(private readonly FeedingRepository $repository, Relay $relay, ?\Closure $sleep = null)
    {
        $this->timed = new TimedRelay($relay, $sleep);
    }

    /**
     * Distribue $portions portions.
     * @throws \InvalidArgumentException|\App\Gpio\GpioException
     * @return float durée de marche (s)
     */
    public function feed(int $portions, string $kind = 'manuel', ?int $scheduleId = null): float
    {
        $seconds = $portions * $this->repository->portionSeconds();
        if ($portions < 1 || $portions > self::MAX_PORTIONS || $seconds > self::MAX_SECONDS) {
            throw new \InvalidArgumentException(sprintf('De 1 à %d portions, %d s de marche au maximum.', self::MAX_PORTIONS, self::MAX_SECONDS));
        }
        try {
            $this->timed->run(self::RELAY, $seconds);
        } catch (\Throwable $e) {
            $this->repository->log($kind, $portions, 0, false, 'Erreur : ' . $e->getMessage(), $scheduleId);
            throw $e;
        }
        $this->repository->log($kind, $portions, $seconds, true, sprintf('%d portion%s en %s s', $portions, $portions > 1 ? 's' : '', Dosing::ml($seconds)), $scheduleId);

        return $seconds;
    }

    public function isSkippedOn(\DateTimeInterface $day): bool
    {
        return $this->repository->skipDate() === $day->format('Y-m-d');
    }

    /**
     * Créneaux à traiter maintenant : jour coché, heure passée depuis moins de CATCH_UP_MINUTES, pas encore traité aujourd'hui.
     * @return list<array{id: int, time: string, portions: int, days: string, enabled: bool}>
     */
    public function due(\DateTimeInterface $now): array
    {
        $handled = $this->repository->handledOn($now);
        $due = [];
        foreach ($this->repository->schedules() as $s) {
            if (!$s['enabled'] || isset($handled[$s['id']]) || !str_contains($s['days'], $now->format('N'))) {
                continue;
            }
            $late = ($now->getTimestamp() - strtotime($now->format('Y-m-d') . ' ' . $s['time'])) / 60;
            if ($late >= 0 && $late < self::CATCH_UP_MINUTES) {
                $due[] = $s;
            }
        }

        return $due;
    }

    /**
     * Créneaux du jour pour l'accueil : heure, portions et statut (fait, sauté, erreur, à venir, manqué, désactivé aujourd'hui).
     * @return list<array{time: string, portions: int, status: string}>
     */
    public function today(\DateTimeInterface $now): array
    {
        $handled = $this->repository->handledOn($now);
        $skipped = $this->isSkippedOn($now);
        $today = [];
        foreach ($this->repository->schedules() as $s) {
            if (!$s['enabled'] || !str_contains($s['days'], $now->format('N'))) {
                continue;
            }
            $past = $now->format('H:i') >= $s['time'];
            $status = match (true) {
                ($handled[$s['id']] ?? null) === 'auto' => 'fait',
                ($handled[$s['id']] ?? null) === 'saute' => 'saute',
                isset($handled[$s['id']]) => 'erreur',
                $skipped => 'desactive',
                $past => 'manque',
                default => 'a_venir',
            };
            $today[] = ['time' => $s['time'], 'portions' => $s['portions'], 'status' => $status];
        }

        return $today;
    }
}
