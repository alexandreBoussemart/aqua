<?php

namespace App\Tests\Unit\Cron;

use App\Command\Cron\SantePiCommand;
use App\Config\AppConfig;
use App\Service\PiHealth;
use App\Service\SensorReader;

/** Santé du Pi : drapeaux get_throttled du firmware et température du CPU. */
final class SantePiCommandTest extends CronTestCase
{
    private function run_(?string $throttled, ?float $cpu = 50.0): string
    {
        $file = $this->varDir . '/cpu';
        $cpu === null ? @unlink($file) : file_put_contents($file, (string)(int)($cpu * 1000));
        file_put_contents($this->varDir . '/config.json', json_encode(['file_temperature_rpi' => $file]));
        $health = new PiHealth(new SensorReader(new AppConfig($this->varDir . '/config.json')), fn() => $throttled);

        return (new SantePiCommand($this->tools, $health))->tick();
    }

    public function testStates(): void
    {
        self::assertStringContainsString('OK (alimentation et température normales, CPU 50,0 °C)', $this->run_("0x0\n"));
        self::assertSame('state_2', $this->state('sante_pi')['value']);

        self::assertStringContainsString('sous-tension depuis le démarrage', $this->run_('0x50000'));
        self::assertSame(['state_1', 1], [$this->state('sante_pi')['value'], (int)$this->state('sante_pi')['error']]);
        self::assertStringContainsString('sous-tension en ce moment', $this->run_('0x50005'));

        self::assertStringContainsString('surchauffe depuis le démarrage', $this->run_('0x80000'));
        self::assertSame('state_3', $this->state('sante_pi')['value']);
        self::assertStringContainsString('surchauffe en ce moment', $this->run_('0x0', 82.0));

        self::assertStringContainsString('non disponible', $this->run_(null, null));
        self::assertSame(['state_4', 0], [$this->state('sante_pi')['value'], (int)$this->state('sante_pi')['error']]);
    }
}
