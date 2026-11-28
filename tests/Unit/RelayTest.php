<?php

namespace App\Tests\Unit;

use App\Domain\Equipment;
use App\Service\Relay;
use App\Tests\Unit\Cron\FakeGpioClient;
use PHPUnit\Framework\TestCase;

/** Prises pilotées depuis l'interface (accueil, page Relais). */
final class RelayTest extends TestCase
{
    public function testManualSwitch(): void
    {
        $gpio = new FakeGpioClient();
        (new Relay($gpio))->switch('chauffage', 'off');
        self::assertSame(['chauffage:off'], $gpio->commands);
    }

    public function testSocketsListAllRelaysInOrderWithState(): void
    {
        $gpio = new FakeGpioClient();
        $gpio->relays = ['brassage_1' => true, 'pompe_osmolateur' => false];
        $sockets = (new Relay($gpio))->sockets();
        self::assertSame(array_keys(Equipment::RELAYS), array_column($sockets, 'name'));
        self::assertTrue($sockets[0]['on']);
        self::assertFalse($sockets[3]['on']);
        self::assertNull($sockets[1]['on'], 'état absent = inconnu');
        self::assertSame('cron osmolateur', $sockets[3]['auto']);
        self::assertSame('chauffage', $sockets[4]['name']);
    }

    public function testSocketsStateUnknownWhenGpioServiceIsDown(): void
    {
        $gpio = new FakeGpioClient();
        $gpio->down = true;
        self::assertSame([null], array_unique(array_column((new Relay($gpio))->sockets(), 'on')));
    }
}
