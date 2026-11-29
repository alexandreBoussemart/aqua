<?php

namespace App\Tests\Unit\Cron;

use App\Command\Cron\SantePiCommand;
use App\Config\AppConfig;
use App\Service\PiHealth;
use App\Service\SensorReader;

/** Santé du Pi : drapeaux get_throttled du firmware ou alarme rpi_volt, température du CPU, sous-tension gardée 24 h. */
final class SantePiCommandTest extends CronTestCase
{
    private int $now = 1_800_000_000;
    private ?SantePiCommand $command = null;
    private ?string $throttled = null;
    private ?string $alarm = null;
    private ?float $cpu = 50.0;

    private function run_(): string
    {
        $file = $this->varDir . '/cpu';
        $this->cpu === null ? @unlink($file) : file_put_contents($file, (string)(int)($this->cpu * 1000));
        file_put_contents($this->varDir . '/config.json', json_encode(['file_temperature_rpi' => $file]));
        $health = new PiHealth(new SensorReader(new AppConfig($this->varDir . '/config.json')), fn() => $this->throttled, fn() => $this->alarm);
        $this->command ??= new SantePiCommand($this->tools, $health, $this->varDir . '/sante-pi.json', fn() => $this->now);

        return $this->command->tick();
    }

    private function value(): string
    {
        return (string)$this->state('sante_pi')['value'];
    }

    public function testThrottledFlags(): void
    {
        $this->throttled = "0x0\n";
        self::assertStringContainsString('OK (alimentation et température normales, CPU 50,0 °C)', $this->run_());
        self::assertSame('state_2', $this->value());

        $this->throttled = '0x80000';
        self::assertStringContainsString('surchauffe depuis le démarrage', $this->run_());
        self::assertSame('state_3', $this->value());
        $this->throttled = '0x0';
        $this->cpu = 82.0;
        self::assertStringContainsString('surchauffe en ce moment', $this->run_());

        $this->cpu = 50.0;
        $this->throttled = '0x50005';
        self::assertStringContainsString('sous-tension en ce moment', $this->run_());
        self::assertSame(['state_1', 1], [$this->value(), (int)$this->state('sante_pi')['error']]);
    }

    public function testRpiVoltAlarmIsKeptFor24Hours(): void
    {
        $this->alarm = "0\n";
        $this->run_();
        self::assertSame('state_2', $this->value(), 'rpi_volt lisible : disponible');

        $this->alarm = "1\n";                      // sous-tension de 2 s
        self::assertStringContainsString('sous-tension en ce moment', $this->run_());
        $this->alarm = "0\n";
        $this->now += 3600;
        self::assertStringContainsString('sous-tension détectée le', $this->run_(), 'gardée après la fin de l\'alarme');
        self::assertSame('state_1', $this->value());

        $this->now += 24 * 3600;
        $this->run_();
        self::assertSame('state_2', $this->value(), 'plus de 24 h sans sous-tension : retour à la normale');
    }

    public function testNotAPi(): void
    {
        $this->cpu = null;
        self::assertStringContainsString('non disponible', $this->run_());
        self::assertSame(['state_4', 0], [$this->value(), (int)$this->state('sante_pi')['error']]);
    }
}
