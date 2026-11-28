<?php

namespace App\Tests\Unit\Cron;

use App\Command\Cron\CuveOsmoseCommand;
use App\Repository\SensorConfigRepository;
use Symfony\Component\Console\Command\Command;
use Symfony\Component\Console\Tester\CommandTester;

/** Cuve d'eau osmosée : niveau bas = état en erreur (mail + To Do list). */
final class CuveOsmoseCommandTest extends CronTestCase
{
    private function runCron(): int
    {
        return (new CommandTester(new CuveOsmoseCommand($this->tools, $this->sensors)))->execute([]);
    }

    public function testLowLevelIsAnError(): void
    {
        $this->gpio->inputs['cuve_osmose'] = 0;
        self::assertSame(Command::SUCCESS, $this->runCron());
        self::assertSame(['state_1', 1], [$this->state('cuve_osmose')['value'], $this->state('cuve_osmose')['error']]);
        self::assertSame(0, (int)$this->db->fetchOne("SELECT mail_send FROM core_config_state WHERE path = 'cuve_osmose'"), 'erreur à notifier par mail');
    }

    public function testOkLevel(): void
    {
        self::assertSame(Command::SUCCESS, $this->runCron());
        self::assertSame('state_2', $this->state('cuve_osmose')['value']);
    }

    public function testInvertedSensor(): void
    {
        (new SensorConfigRepository($this->db))->setInverted('cuve_osmose', true);
        $this->gpio->inputs['cuve_osmose'] = 1; // contact ouvert = niveau bas une fois inversé
        $this->runCron();
        self::assertSame('state_1', $this->state('cuve_osmose')['value']);
    }

    public function testGpioServiceDown(): void
    {
        $this->gpio->down = true;
        self::assertSame(Command::FAILURE, $this->runCron());
        self::assertSame('state_3', $this->state('cuve_osmose')['value']);
    }

    public function testDisabled(): void
    {
        $this->disable('cuve_osmose');
        $this->runCron();
        self::assertSame('state_99', $this->state('cuve_osmose')['value']);
    }
}
