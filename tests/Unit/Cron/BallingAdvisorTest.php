<?php

namespace App\Tests\Unit\Cron;

use App\Repository\DosingRepository;
use App\Repository\MeasureRepository;
use App\Service\BallingAdvisor;

/** Conseils de dosage Balling : effet d'1 ml, consommation entre deux analyses, conseil plafonné. */
final class BallingAdvisorTest extends CronTestCase
{
    private BallingAdvisor $advisor;
    private DosingRepository $dosing;
    private \DateTimeImmutable $now;

    protected function setUp(): void
    {
        parent::setUp();
        $this->db->executeStatement('CREATE TABLE data_parametres_eau (id INTEGER PRIMARY KEY AUTOINCREMENT, created_at TEXT, type TEXT, value REAL)');
        $this->db->executeStatement('CREATE TABLE data_changement_eau (id INTEGER PRIMARY KEY AUTOINCREMENT, created_at TEXT, value REAL)');
        $this->db->executeStatement('CREATE TABLE dosing_balling (id INTEGER PRIMARY KEY, tank_liters REAL NOT NULL DEFAULT 0, ca_g_per_l REAL NOT NULL DEFAULT 72, kh_g_per_l REAL NOT NULL DEFAULT 84, updated_at TEXT)');
        foreach ([1, 2, 3] as $id) {
            $this->db->insert('dosing_pump', ['id' => $id, 'relay' => 'dose_' . $id, 'name' => 'Pompe ' . $id, 'flow_ml_s' => 1]);
        }
        $this->dosing = new DosingRepository($this->db);
        $this->advisor = new BallingAdvisor($this->dosing, new MeasureRepository($this->db));
        $this->now = new \DateTimeImmutable('2026-11-28 12:00');
    }

    private function analysis(string $type, float $value, int $daysAgo): void
    {
        $this->db->insert('data_parametres_eau', ['created_at' => $this->now->modify("-$daysAgo days")->format('Y-m-d H:i:s'), 'type' => $type, 'value' => $value]);
    }

    /** $mlPerDay versés chaque jour à 8 h pendant les $days derniers jours (entre les deux analyses de 12 h) */
    private function doses(int $pump, float $mlPerDay, int $days): void
    {
        for ($i = $days - 1; $i >= 0; $i--) {
            $this->dosing->log($pump, 'auto', $mlPerDay, $mlPerDay, true);
            $this->db->executeStatement('UPDATE dosing_log SET created_at = ? WHERE id = (SELECT MAX(id) FROM dosing_log)', [$this->now->modify("-$i days")->format('Y-m-d 08:00:00')]);
        }
    }

    /** @return array<string, mixed> */
    private function advice(int $pump): array
    {
        return $this->advisor->advice($this->now)[$pump - 1];
    }

    public function testEffectPerMlFromChemistry(): void
    {
        $settings = ['tank_liters' => 100.0, 'ca_g_per_l' => 72.0, 'kh_g_per_l' => 84.0];
        self::assertEqualsWithDelta(0.1963, $this->advisor->effectPerMl('ca', $settings), 0.001, '72 g/L de CaCl2·2H2O : 1 ml = +0,196 mg/l dans 100 L');
        self::assertEqualsWithDelta(0.028, $this->advisor->effectPerMl('kh', $settings), 0.0005, '84 g/L de NaHCO3 : 1 ml = +0,028 °dKH dans 100 L');
        self::assertNull($this->advisor->effectPerMl('kh', ['tank_liters' => 0.0] + $settings));
    }

    public function testMissingDataIsExplained(): void
    {
        $advice = $this->advice(2);
        self::assertNull($advice['advice']);
        self::assertStringContainsString("volume d'eau", implode(' ', $advice['missing']));
        self::assertStringContainsString('deux analyses', implode(' ', $advice['missing']));
    }

    public function testStableKhKeepsTheCurrentDose(): void
    {
        $this->dosing->saveBallingSettings(['tank_liters' => 100.0, 'ca_g_per_l' => 72.0, 'kh_g_per_l' => 84.0]);
        $this->analysis('kh', 9.0, 7);
        $this->analysis('kh', 9.0, 0);
        $this->doses(2, 20, 7); // 20 ml/jour = 0,56 °dKH/jour consommés, KH stable à la cible (9)
        $advice = $this->advice(2);
        self::assertEqualsWithDelta(0.56, $advice['consumption'], 0.01);
        self::assertSame(20.0, $advice['advice']);
    }

    public function testFallingKhRaisesTheDose(): void
    {
        $this->dosing->saveBallingSettings(['tank_liters' => 100.0, 'ca_g_per_l' => 72.0, 'kh_g_per_l' => 84.0]);
        $this->analysis('kh', 9.0, 7);
        $this->analysis('kh', 8.3, 0); // -0,1 °dKH/jour avec 20 ml/jour : consommation 0,66, cible 9 (+0,1/jour en 7 jours)
        $this->doses(2, 20, 7);
        $advice = $this->advice(2);
        self::assertEqualsWithDelta(0.66, $advice['consumption'], 0.01);
        self::assertSame(27.0, $advice['advice'], '(0,66 + 0,1) / 0,028 ≈ 27 ml');
    }

    public function testMineralFollowsCalcium(): void
    {
        $this->dosing->saveBallingSettings(['tank_liters' => 100.0, 'ca_g_per_l' => 72.0, 'kh_g_per_l' => 84.0]);
        $this->analysis('ca', 420, 7);
        $this->analysis('ca', 420, 0);
        $this->doses(1, 30, 7);
        self::assertSame(30.0, $this->advice(1)['advice']);
        self::assertSame(30.0, $this->advice(3)['advice'], 'Balling 3 : même volume que Balling 1');
    }

    public function testAnalysesTooCloseAreIgnored(): void
    {
        $this->dosing->saveBallingSettings(['tank_liters' => 100.0, 'ca_g_per_l' => 72.0, 'kh_g_per_l' => 84.0]);
        $this->analysis('kh', 7.0, 1);
        $this->analysis('kh', 6.9, 0);
        $advice = $this->advice(2);
        self::assertTrue($advice['start'], 'moins de 2 jours entre les analyses : dose de départ');
        self::assertSame(20.0, $advice['advice']);
    }

    public function testZoanthusStartDoseWithoutAnalyses(): void
    {
        $this->dosing->saveBallingSettings(['tank_liters' => 350.0, 'ca_g_per_l' => 71.6, 'kh_g_per_l' => 84.0]);
        foreach ([1, 2, 3] as $pump) {
            self::assertSame(70.0, $this->advice($pump)['advice'], '20 ml pour 100 L par jour de chaque solution');
            self::assertTrue($this->advice($pump)['start']);
        }
    }

    public function testDailyRiseIsCapped(): void
    {
        $this->dosing->saveBallingSettings(['tank_liters' => 100.0, 'ca_g_per_l' => 72.0, 'kh_g_per_l' => 84.0]);
        $this->analysis('ca', 250, 7);
        $this->analysis('ca', 250, 0); // très bas, aucune dose : (420 − 250) / 7 = 24 mg/l/jour, plafonné à 20
        $advice = $this->advice(1);
        self::assertEqualsWithDelta(20 / 0.19629, $advice['advice'], 0.5);
    }
}
