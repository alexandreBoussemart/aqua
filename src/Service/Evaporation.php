<?php

namespace App\Service;

use App\Repository\ConfigRepository;
use App\Repository\OsmoFillRepository;

/**
 * Suivi de l'évaporation : appoint d'eau osmosée par jour (temps de marche de la pompe de l'osmolateur × débit réglé).
 * Alerte (cron app:cron:evaporation, chaque matin) si l'appoint d'hier est anormal par rapport aux 14 jours précédents :
 * plus du double de l'habitude (fuite, écumeur qui déborde ?) ou nul (osmolateur, flotteur ou pompe bloqués ?).
 */
final class Evaporation
{
    public const REFERENCE_DAYS = 14;
    public const MIN_REFERENCE_DAYS = 7;
    public const HIGH_FACTOR = 2.0;
    /** en dessous (s/jour), une hausse n'est pas signalée (quelques secondes de plus ne veulent rien dire) */
    public const MIN_HIGH_SECONDS = 60.0;

    public function __construct(private readonly OsmoFillRepository $fills, private readonly ConfigRepository $config)
    {
    }

    /** Débit de la pompe (L/min), 0 si non renseigné. */
    public function flow(): float
    {
        $flow = $this->config->getFloat('debit_pompe_osmolateur');

        return $flow > 0 ? $flow : 0.0;
    }

    /** Appoint lisible : « 1,8 L » si le débit est connu, sinon « 3 min 20 s de pompe ». */
    public function format(float $seconds): string
    {
        if ($this->flow() > 0) {
            return number_format($seconds / 60 * $this->flow(), 1, ',', ' ') . ' L';
        }
        $s = (int)round($seconds);
        $text = $s >= 60 ? trim(intdiv($s, 60) . ' min ' . ($s % 60 ? ($s % 60) . ' s' : '')) : $s . ' s';

        return $text . ' de pompe';
    }

    /**
     * Graphique : appoint par jour sur $days jours (litres, ou secondes de pompe si le débit est inconnu).
     * @return array{rows: list<array{created_at: string, value: float}>, unit: string, median: ?float}
     */
    public function chart(\DateTimeImmutable $today, int $days = 30): array
    {
        $daily = $this->fills->daily($today->modify('-' . ($days - 1) . ' days'), $today);
        $first = $this->fills->first();
        $factor = $this->flow() > 0 ? $this->flow() / 60 : 1.0; // litres, sinon secondes de pompe
        $rows = [];
        foreach ($daily as $day => $seconds) {
            if ($first === null || $day < $first->format('Y-m-d')) {
                continue; // avant le premier remplissage enregistré : pas de donnée (≠ 0)
            }
            $rows[] = ['created_at' => $day . ' 12:00:00', 'value' => round($seconds * $factor, 2)];
        }
        $median = $this->median($today->modify('+1 day')); // médiane des 14 jours jusqu'à $today inclus

        return ['rows' => $rows, 'unit' => $this->flow() > 0 ? 'L' : 's', 'median' => $median === null ? null : round($median * $factor, 2)];
    }

    /** Médiane des REFERENCE_DAYS jours avant $day (s/jour), null si moins de MIN_REFERENCE_DAYS jours de suivi. */
    public function median(\DateTimeImmutable $day): ?float
    {
        $first = $this->fills->first();
        if ($first === null) {
            return null;
        }
        $from = $day->modify('-' . self::REFERENCE_DAYS . ' days');
        $values = [];
        foreach ($this->fills->daily($from, $day->modify('-1 day')) as $d => $seconds) {
            if ($d >= $first->format('Y-m-d')) {
                $values[] = $seconds;
            }
        }
        if (count($values) < self::MIN_REFERENCE_DAYS) {
            return null;
        }
        sort($values);
        $n = count($values);

        return $n % 2 ? $values[intdiv($n, 2)] : ($values[$n / 2 - 1] + $values[$n / 2]) / 2;
    }

    /** Message d'alerte pour la journée $day (hier, en pratique), null si l'appoint est normal ou s'il manque du recul. */
    public function check(\DateTimeImmutable $day): ?string
    {
        $median = $this->median($day);
        if ($median === null || $median <= 0) {
            return null;
        }
        $seconds = $this->fills->daily($day, $day)[$day->format('Y-m-d')] ?? 0.0;
        if ($seconds <= 0) {
            return sprintf("Aucun appoint d'eau osmosée le %s (habituellement %s par jour) : osmolateur, flotteur ou pompe bloqués ?", $day->format('d/m'), $this->format($median));
        }
        if ($seconds > $median * self::HIGH_FACTOR && $seconds - $median >= self::MIN_HIGH_SECONDS) {
            return sprintf("Appoint d'eau osmosée anormal le %s : %s au lieu de %s habituellement. Fuite, écumeur qui déborde, ventilation ?", $day->format('d/m'), $this->format($seconds), $this->format($median));
        }

        return null;
    }
}
