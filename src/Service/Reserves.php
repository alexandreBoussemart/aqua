<?php

namespace App\Service;

use App\Repository\DosingRepository;
use App\Repository\FilterRollRepository;

/**
 * Réserves à surveiller : bidons des pompes doseuses (reste estimé = capacité au remplissage − ml tirés depuis, dose
 * ou amorçage/calibrage) et rouleau de papier du filtre (avances depuis la pose du rouleau). Jours restants d'après
 * la consommation : volume programmé par jour (sinon moyenne des 7 derniers jours), avances des 7 derniers jours.
 * Bientôt vide : au plus LOW_DAYS jours ou LOW_PERCENT % restants.
 */
class Reserves
{
    public const BOTTLE_LOW_DAYS = 5;
    public const ROLL_LOW_DAYS = 3;
    public const LOW_PERCENT = 10;
    public const WINDOW_DAYS = 7;

    public function __construct(
        private readonly DosingRepository $dosing,
        private readonly FilterRollRepository $roll,
        private readonly FilterRoller $roller,
    ) {
    }

    /**
     * Bidon de chaque pompe.
     * @return array<int, array{name: string, tracked: bool, container: int, remaining: ?float, percent: ?int, per_day: float, days: ?float, filled_at: ?string, low: bool}>
     */
    public function bottles(\DateTimeImmutable $now): array
    {
        $result = [];
        foreach ($this->dosing->pumps() as $id => $pump) {
            $perDay = $this->dosing->programmedPerDay($id);
            if ($perDay <= 0) {
                $perDay = round($this->dosing->dosedBetween($id, $now->modify('-' . self::WINDOW_DAYS . ' days'), $now) / self::WINDOW_DAYS, 1);
            }
            $remaining = $pump['remaining_ml'] === null ? null : max(0.0, $pump['remaining_ml']);
            $percent = $remaining === null || $pump['container_ml'] <= 0 ? null : (int)min(100, round(100 * $remaining / $pump['container_ml']));
            $days = $remaining !== null && $perDay > 0 ? round($remaining / $perDay, 1) : null;
            $result[$id] = [
                'name' => $pump['name'],
                'tracked' => $remaining !== null,
                'container' => $pump['container_ml'],
                'remaining' => $remaining,
                'percent' => $percent,
                'per_day' => $perDay,
                'days' => $days,
                'filled_at' => $pump['filled_at'],
                // pompe inactive : pas d'alerte (bidon non utilisé)
                'low' => $pump['enabled'] && $remaining !== null && (($days !== null && $days <= self::BOTTLE_LOW_DAYS) || ($percent !== null && $percent <= self::LOW_PERCENT)),
            ];
        }

        return $result;
    }

    /**
     * Rouleau de papier : papier déroulé = secondes de moteur × vitesse calibrée (cm/s), reste = longueur du rouleau − déroulé ;
     * longueur d'une avance = vitesse × durée d'avance ; jours restants d'après les avances des 7 derniers jours.
     * Sans vitesse : seulement le nombre d'avances.
     * @return array{tracked: bool, changed_at: ?string, advances: int, motor_seconds: float, length_m: float, cm_per_s: float, advance_cm: ?float, used_m: ?float, remaining_m: ?float, remaining_advances: ?int, percent: ?int, per_day: float, days: ?float, low: bool}
     */
    public function roll(\DateTimeImmutable $now): array
    {
        $roll = $this->roll->get();
        $tracked = $roll['changed_at'] !== null;
        $advanceCm = $roll['cm_per_s'] > 0 ? round($roll['cm_per_s'] * $this->roller->duration(), 1) : null;
        $known = $tracked && $advanceCm !== null && $advanceCm > 0 && $roll['length_m'] > 0;
        $perDay = round($this->roller->countSince($now->modify('-' . self::WINDOW_DAYS . ' days')) / self::WINDOW_DAYS, 1);
        $used = $known ? round($roll['motor_seconds'] * $roll['cm_per_s'] / 100, 2) : null;
        $remaining = $known ? max(0.0, round($roll['length_m'] - (float)$used, 2)) : null;
        $remainingAdvances = $remaining !== null ? (int)floor($remaining * 100 / $advanceCm) : null;   // $remaining connu ⇒ $advanceCm > 0
        $percent = $remaining !== null ? (int)round(100 * $remaining / $roll['length_m']) : null;
        $days = $remainingAdvances !== null && $perDay > 0 ? round($remainingAdvances / $perDay, 1) : null;

        return [
            'tracked' => $tracked,
            'changed_at' => $roll['changed_at'],
            'advances' => $roll['advances'],
            'motor_seconds' => $roll['motor_seconds'],
            'length_m' => $roll['length_m'],
            'cm_per_s' => $roll['cm_per_s'],
            'advance_cm' => $advanceCm,
            'used_m' => $used,
            'remaining_m' => $remaining,
            'remaining_advances' => $remainingAdvances,
            'percent' => $percent,
            'per_day' => $perDay,
            'days' => $days,
            'low' => $percent !== null && (($days !== null && $days <= self::ROLL_LOW_DAYS) || $percent <= self::LOW_PERCENT),
        ];
    }

    /** « 4,5 jours » / « 12 jours » */
    public static function days(float $days): string
    {
        return ($days < 10 ? rtrim(rtrim(number_format($days, 1, ',', ''), '0'), ',') : (string)(int)round($days)) . ($days < 2 ? ' jour' : ' jours');
    }
}
