<?php

namespace App\Tests\Unit\Cron;

use App\Command\Cron\DisqueCommand;

final class DisqueCommandTest extends CronTestCase
{
    private function run_(float $total, float $free): string
    {
        return (new DisqueCommand($this->tools, $this->varDir, fn() => [$total, $free]))->tick();
    }

    public function testAlertFrom85PercentThenRecovery(): void
    {
        self::assertStringContainsString('OK (60 %', $this->run_(32e9, 12.8e9));
        self::assertSame('state_2', $this->state('disque')['value']);

        self::assertStringContainsString('remplie à 90 %', $this->run_(32e9, 3.2e9));
        self::assertSame(['value' => 'state_1', 'error' => 1], array_intersect_key($this->state('disque'), ['value' => 0, 'error' => 0]));

        $this->run_(32e9, 16e9);
        self::assertSame('state_2', $this->state('disque')['value'], 'retour à la normale');
    }
}
