<?php

namespace App\Tests\Unit\Cron;

use App\Command\Cron\OsmolateurCommand;
use App\Repository\OsmoFillRepository;
use App\Service\Evaporation;

/** Suivi de l'évaporation : durée des remplissages, appoint par jour, alertes. */
final class EvaporationTest extends CronTestCase
{
    private OsmoFillRepository $fills;
    private Evaporation $evaporation;
    private \DateTimeImmutable $today;

    protected function setUp(): void
    {
        parent::setUp();
        $this->db->insert('core_config_value', ['name' => 'debit_pompe_osmolateur', 'value' => '0', 'type' => 'numeric']);
        $this->fills = new OsmoFillRepository($this->db);
        $this->evaporation = new Evaporation($this->fills, $this->tools->config);
        $this->today = new \DateTimeImmutable('2026-11-28');
    }

    /** $perDay secondes de pompe chaque jour pendant les $days jours avant aujourd'hui */
    private function history(int $days, float $perDay): void
    {
        for ($i = $days; $i >= 1; $i--) {
            $this->fills->add($perDay / 2, $this->today->modify("-$i days 08:00"));
            $this->fills->add($perDay / 2, $this->today->modify("-$i days 20:00"));
        }
    }

    public function testFillDurationIsRecordedWhenFillingEnds(): void
    {
        $command = new OsmolateurCommand($this->tools, $this->sensors, $this->fills);
        $this->gpio->inputs['osmolateur_niveau_ok'] = 0;
        $command->tick(25, 0);
        $this->setState('osmolateur', 'state_3', 20); // remplissage commencé il y a 20 s
        $this->gpio->inputs['osmolateur_niveau_ok'] = 1;
        $command->tick(25, 0);

        self::assertSame('state_2', $this->state('osmolateur')['value']);
        $total = array_sum($this->fills->daily(new \DateTimeImmutable('today'), new \DateTimeImmutable('today')));
        self::assertEqualsWithDelta(20, $total, 2);
    }

    public function testNormalDayRaisesNothing(): void
    {
        $this->history(14, 300);
        $this->fills->add(320, $this->today->modify('10:00'));
        self::assertNull($this->evaporation->check($this->today));
    }

    public function testHighTopUpIsReported(): void
    {
        $this->history(14, 300);
        $this->fills->add(900, $this->today->modify('10:00'));
        self::assertStringContainsString('anormal', (string)$this->evaporation->check($this->today));
        self::assertStringContainsString('15 min de pompe', (string)$this->evaporation->check($this->today));
    }

    public function testNoTopUpIsReported(): void
    {
        $this->history(14, 300);
        self::assertStringContainsString('Aucun appoint', (string)$this->evaporation->check($this->today));
    }

    public function testNotEnoughHistoryRaisesNothing(): void
    {
        $this->history(5, 300);
        self::assertNull($this->evaporation->check($this->today), 'moins de 7 jours de suivi');
    }

    public function testLitresWhenFlowIsKnown(): void
    {
        $this->db->update('core_config_value', ['value' => '1.5'], ['name' => 'debit_pompe_osmolateur']);
        $this->history(10, 120);
        $chart = $this->evaporation->chart($this->today->modify('-1 day'), 30);
        self::assertSame('L', $chart['unit']);
        self::assertSame(3.0, $chart['rows'][0]['value'], '2 min × 1,5 L/min');
        self::assertCount(10, $chart['rows'], 'rien avant le premier remplissage');
        self::assertSame('3,0 L', $this->evaporation->format(120));
    }
}
