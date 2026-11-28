<?php

namespace App\Service;

use App\Repository\DosingRepository;
use App\Repository\MeasureRepository;

/**
 * Conseils de dosage Balling (page Pompes doseuses › Conseils).
 * Pompe 1 = Balling 1 (chlorure de calcium dihydraté → Ca), pompe 2 = Balling 2 (bicarbonate de sodium → KH),
 * pompe 3 = Balling 3 (sels sans NaCl) : même volume que Balling 1 (méthode Balling classique).
 *
 * Pour Ca et KH : effet d'1 ml de solution sur le bac (concentration × chimie / volume d'eau), puis sur la période entre
 * les deux dernières analyses (≥ MIN_DAYS jours, ≤ MAX_DAYS) : consommation/jour = dosé/jour × effet − évolution/jour.
 * Conseil = ml/jour pour compenser la consommation + correction vers la cible en CORRECTION_DAYS jours, plafonnée
 * (hausse sûre par jour : MAX_RISE). Indicatif : à vérifier par une nouvelle analyse avant de modifier de nouveau.
 */
final class BallingAdvisor
{
    public const MIN_DAYS = 3;
    public const MAX_DAYS = 30;
    public const CORRECTION_DAYS = 7;
    /** hausse maximale conseillée par jour (unités du paramètre) */
    public const MAX_RISE = ['ca' => 20.0, 'kh' => 0.5];

    /** masses molaires (g/mol) */
    private const CACL2_2H2O = 147.01;
    private const CA = 40.078;
    private const NAHCO3 = 84.007;
    /** 1 meq/L d'alcalinité = 2,8 °dKH */
    private const DKH_PER_MEQ = 2.8;

    /** pompe => [paramètre, produit] */
    public const ELEMENTS = [
        1 => ['ca', 'Balling 1 · chlorure de calcium (Zoa Calcium)'],
        2 => ['kh', 'Balling 2 · bicarbonate de sodium (Zoa Bicarbo)'],
    ];

    public function __construct(private readonly DosingRepository $dosing, private readonly MeasureRepository $measures)
    {
    }

    /**
     * Effet d'1 ml de solution sur le bac (mg/L de Ca ou °dKH), null si réglages incomplets.
     * @param array{tank_liters: float, ca_g_per_l: float, kh_g_per_l: float}|null $settings
     */
    public function effectPerMl(string $param, ?array $settings = null): ?float
    {
        $s = $settings ?? $this->dosing->ballingSettings();
        if ($s['tank_liters'] <= 0) {
            return null;
        }

        return match ($param) {
            'ca' => $s['ca_g_per_l'] > 0 ? $s['ca_g_per_l'] / self::CACL2_2H2O * self::CA / $s['tank_liters'] : null,
            'kh' => $s['kh_g_per_l'] > 0 ? $s['kh_g_per_l'] / self::NAHCO3 / $s['tank_liters'] * self::DKH_PER_MEQ : null,
            default => null,
        };
    }

    /**
     * Conseil pour chaque pompe.
     * @return list<array<string, mixed>>
     */
    public function advice(\DateTimeImmutable $now): array
    {
        $settings = $this->dosing->ballingSettings();
        $result = [];
        $caAdvice = null;
        foreach (self::ELEMENTS as $pumpId => [$param, $product]) {
            $row = $this->one($pumpId, $param, $product, $settings, $now);
            if ($pumpId === 1) {
                $caAdvice = $row['advice'];
            }
            $result[] = $row;
        }
        $result[] = [
            'pump' => 3,
            'param' => null,
            'product' => 'Balling 3 · sels sans NaCl (Zoa Mineral)',
            'programmed' => $this->programmedPerDay(3),
            'advice' => $caAdvice,
            'missing' => $caAdvice === null ? ['conseil du Balling 1'] : [],
            'note' => 'Méthode Balling classique : même volume par jour que le Balling 1.',
        ];

        return $result;
    }

    /**
     * @param array{tank_liters: float, ca_g_per_l: float, kh_g_per_l: float} $settings
     * @return array<string, mixed>
     */
    private function one(int $pumpId, string $param, string $product, array $settings, \DateTimeImmutable $now): array
    {
        [$label, $unit, $limits] = WaterParams::PARAMS[$param];
        $target = (float)($limits['ideal'] ?? $limits['max']); // Ca et KH ont toujours une valeur idéale (WaterParams)
        $row = ['pump' => $pumpId, 'param' => $param, 'label' => $label, 'unit' => $unit, 'product' => $product, 'target' => $target,
            'programmed' => $this->programmedPerDay($pumpId), 'advice' => null, 'missing' => [], 'note' => null];

        $effect = $this->effectPerMl($param, $settings);
        if ($effect === null) {
            $row['missing'][] = $settings['tank_liters'] <= 0 ? "volume d'eau du bac" : 'concentration de la solution';
        }
        [$previous, $last] = $this->period($param, $now);
        if ($last === null) {
            $row['missing'][] = sprintf('deux analyses de %s espacées de %d à %d jours (dans les %d derniers jours)', $label, self::MIN_DAYS, self::MAX_DAYS, self::MAX_DAYS);
        }
        if ($effect === null || $previous === null || $last === null) {
            return $row;
        }

        $from = new \DateTimeImmutable((string)$previous['created_at']);
        $to = new \DateTimeImmutable((string)$last['created_at']);
        $days = max(1 / 24, ($to->getTimestamp() - $from->getTimestamp()) / 86400);
        $value = (float)$last['value'];
        $trend = ((float)$last['value'] - (float)$previous['value']) / $days;
        $dosed = $this->dosing->dosedBetween($pumpId, $from, $to) / $days;
        $consumption = $dosed * $effect - $trend;
        $hold = max(0.0, $consumption) / $effect;
        $correction = ($target - $value) / self::CORRECTION_DAYS;
        $correction = max(-$hold * $effect, min(self::MAX_RISE[$param], $correction)); // jamais négatif au total, hausse plafonnée
        $advice = max(0.0, round(($hold + $correction / $effect) * 2) / 2);

        return [
            'advice' => $advice,
            'value' => $value,
            'date' => $to->format('d/m/Y'),
            'days' => round($days, 1),
            'trend' => round($trend, 2),
            'dosed' => round($dosed, 1),
            'consumption' => round($consumption, 2),
            'effect' => $effect,
            'water_change' => $this->measures->waterChangeDatesSince($from->format('Y-m-d H:i:s')) !== [],
        ] + $row;
    }

    /**
     * Les deux analyses servant au calcul : la dernière (de moins de MAX_DAYS jours) et la plus récente au moins MIN_DAYS jours avant.
     * @return array{0: array<string, mixed>|null, 1: array<string, mixed>|null}
     */
    private function period(string $param, \DateTimeImmutable $now): array
    {
        $rows = array_reverse($this->measures->lastWaterParams($param, 30));
        $last = $rows[0] ?? null;
        if ($last === null || new \DateTimeImmutable((string)$last['created_at']) < $now->modify('-' . self::MAX_DAYS . ' days')) {
            return [null, null];
        }
        $lastAt = new \DateTimeImmutable((string)$last['created_at']);
        foreach (array_slice($rows, 1) as $row) {
            $at = new \DateTimeImmutable((string)$row['created_at']);
            $gap = ($lastAt->getTimestamp() - $at->getTimestamp()) / 86400;
            if ($gap >= self::MIN_DAYS && $gap <= self::MAX_DAYS) {
                return [$row, $last];
            }
            if ($gap > self::MAX_DAYS) {
                break;
            }
        }

        return [null, null];
    }

    /** ml programmés par jour en moyenne (créneaux actifs, jours de la semaine cochés). */
    public function programmedPerDay(int $pumpId): float
    {
        $total = 0.0;
        foreach ($this->dosing->schedules($pumpId) as $s) {
            if ($s['enabled']) {
                $total += $s['ml'] * strlen($s['days']) / 7;
            }
        }

        return round($total, 1);
    }
}
