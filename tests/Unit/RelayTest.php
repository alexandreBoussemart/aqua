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
        $osmo = array_search('pompe_osmolateur', array_keys(Equipment::RELAYS), true);
        $sockets = (new Relay($gpio))->sockets();
        $shown = array_keys(array_filter(Equipment::RELAYS, fn(array $r) => ($r['dashboard'] ?? true) !== false));
        self::assertSame($shown, array_column($sockets, 'name'));
        self::assertNotContains('dose_1', array_column($sockets, 'name'), 'pompes doseuses : page dédiée');
        self::assertTrue($sockets[0]['on']);
        self::assertFalse($sockets[$osmo]['on']);
        self::assertNull($sockets[1]['on'], 'état absent = inconnu');
        self::assertSame('cron osmolateur', $sockets[$osmo]['auto']);
        self::assertTrue($sockets[$osmo]['dc12v']);
        self::assertSame('chauffage', $sockets[4]['name']);
    }

    public function testSocketsStateUnknownWhenGpioServiceIsDown(): void
    {
        $gpio = new FakeGpioClient();
        $gpio->down = true;
        self::assertSame([null], array_unique(array_column((new Relay($gpio))->sockets(), 'on')));
    }
}
