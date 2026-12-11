<?php

namespace App\Service;

use App\Repository\DosingRepository;
use App\Repository\MeasureRepository;

/**
 * Conseils de dosage Balling (page Pompes doseuses › Conseils), d'après le mode d'emploi Zoanthus
 * (zoanthus.fr › blog › « Tout savoir sur la méthode Balling ») : recette 358 g / 420 g / 122 g pour 5 L, départ à
 * 20 ml pour 100 L par jour de chaque solution, volumes égaux ajustés ensemble, 4 doses par jour (toutes les 6 h),
 * 30 min au moins entre les solutions, tests tous les 2 jours pendant l'ajustement, Mg apporté par le Balling 3.
 * Pompe 1 = Balling 1 (chlorure de calcium dihydraté → Ca), pompe 2 = Balling 2 (bicarbonate de sodium → KH),
 * pompe 3 = Balling 3 (sels sans NaCl) : même volume que Balling 1.
 *
 * Pour Ca et KH : effet d'1 ml de solution sur le bac (concentration × chimie / volume d'eau), puis sur la période entre
 * les deux dernières analyses (≥ MIN_DAYS jours, ≤ MAX_DAYS) : consommation/jour = dosé/jour × effet − évolution/jour.
 * Conseil = ml/jour pour compenser la consommation + correction vers la cible en CORRECTION_DAYS jours, plafonnée
 * (hausse sûre par jour : MAX_RISE). Indicatif : à vérifier par une nouvelle analyse avant de modifier de nouveau.
 */
final class BallingAdvisor
{
    public const MIN_DAYS = 2;
    /** dose de départ Zoanthus : ml de chaque solution pour 100 L d'eau par jour */
    public const START_ML_PER_100L = 20.0;
    /** répartition conseillée : doses par jour, écart entre deux solutions (minutes) */
    public const DOSES_PER_DAY = 4;
    public const OFFSET_MINUTES = 30;
    public const MG_MIN = 1300.0;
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

    /**
     * Préparation de 5 L de chaque solution (mode d'emploi Zoanthus) : poudre (g / L, Balling 1 et 2 d'après les
     * réglages) et oligo-éléments Zoanthus pour Balling (ml pour 5 L) ; le Balling 3 n'en reçoit pas.
     */
    public const SOLUTION_LITERS = 5;
    public const MINERAL_G_PER_L = 24.4;
    public const TRACE_ML = [1 => ['Oligo-éléments 1' => 25, 'Oligo-éléments 2' => 25], 2 => ['Oligo-éléments 3' => 25], 3 => []];

    /**
     * Recettes des 3 bidons pour SOLUTION_LITERS litres.
     * @param array{ca_g_per_l: float, kh_g_per_l: float} $settings
     * @return array<int, array{title: string, powder: string, grams: float, traces: array<string, int>}>
     */
    public static function recipes(array $settings): array
    {
        $l = self::SOLUTION_LITERS;

        return [
            1 => ['title' => 'Balling 1 · calcium', 'powder' => 'Zoa Calcium (chlorure de calcium CaCl₂·2H₂O)', 'grams' => round($settings['ca_g_per_l'] * $l), 'traces' => self::TRACE_ML[1]],
            2 => ['title' => 'Balling 2 · KH', 'powder' => 'Zoa Bicarbo (bicarbonate de sodium NaHCO₃)', 'grams' => round($settings['kh_g_per_l'] * $l), 'traces' => self::TRACE_ML[2]],
            3 => ['title' => 'Balling 3 · minéraux', 'powder' => 'Zoa Mineral (sels sans NaCl, apporte le magnésium)', 'grams' => round(self::MINERAL_G_PER_L * $l), 'traces' => self::TRACE_ML[3]],
        ];
    }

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
            'start' => $result[0]['start'],
            'missing' => $caAdvice === null ? ['conseil du Balling 1'] : [],
            'note' => 'Même volume par jour que le Balling 1 (méthode Zoanthus : volumes égaux). Il apporte aussi le magnésium.',
        ];

        return $result;
    }

    /**
     * Dose de départ Zoanthus (ml/jour de chaque solution), arrondie au ml.
     * @param array{tank_liters: float, ca_g_per_l: float, kh_g_per_l: float} $settings
     */
    public function startDose(array $settings): float
    {
        return round($settings['tank_liters'] * self::START_ML_PER_100L / 100);
    }

    /**
     * Magnésium : dernière analyse et alerte si sous MG_MIN (le Balling 3 ne suffit pas : complément magnésium).
     * @return array{value: float, date: string, low: bool, old: bool}|null
     */
    public function magnesium(): ?array
    {
        $last = $this->measures->last(MeasureRepository::WATER_PARAMS, 'mg');
        if ($last === null) {
            return null;
        }

        $at = new \DateTimeImmutable((string)$last['created_at']);

        return ['value' => (float)$last['value'], 'date' => $at->format('d/m/Y'), 'low' => (float)$last['value'] < self::MG_MIN, 'old' => $at < new \DateTimeImmutable('-' . self::MAX_DAYS . ' days')];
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
            'programmed' => $this->programmedPerDay($pumpId), 'advice' => null, 'missing' => [], 'note' => null, 'start' => false];

        $effect = $this->effectPerMl($param, $settings);
        if ($effect === null) {
            $row['missing'][] = $settings['tank_liters'] <= 0 ? "volume d'eau du bac" : 'concentration de la solution';
        }
        [$previous, $last] = $this->period($param, $now);
        if ($last === null) {
            $row['missing'][] = sprintf('deux analyses de %s espacées de %d à %d jours (dans les %d derniers jours)', $label, self::MIN_DAYS, self::MAX_DAYS, self::MAX_DAYS);
        }
        if ($effect !== null && ($previous === null || $last === null)) {
            // pas encore deux analyses : dose de départ « générique » Zoanthus, à ajuster ensuite
            $row['advice'] = $this->startDose($settings);
            $row['start'] = true;
            $row['missing'] = [];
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
        return $this->dosing->programmedPerDay($pumpId);
    }
}
