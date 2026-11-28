<?php

namespace App\Tests\Unit\Cron;

use App\Command\Cron\FuiteCommand;

/** Détecteur de fuite : contact fermé = fuite (alerte critique). */
final class FuiteCommandTest extends CronTestCase
{
    public function testLeakRaisesErrorThenClears(): void
    {
        $command = new FuiteCommand($this->tools, $this->sensors);
        $command->tick();
        self::assertSame('state_2', $this->state('fuite')['value']);
        $this->gpio->inputs['fuite'] = 0;
        $command->tick();
        self::assertSame(['state_1', 1], [$this->state('fuite')['value'], $this->state('fuite')['error']]);
        $this->gpio->inputs['fuite'] = 1;
        $command->tick();
        self::assertSame(['state_2', 0], [$this->state('fuite')['value'], $this->state('fuite')['error']]);
    }
}
