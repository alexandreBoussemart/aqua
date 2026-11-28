<?php

namespace App\Tests\Unit\Cron;

use App\Service\Relay;

/** Prise de l'écumeur : son bouton commande l'interrupteur « Écumeur en marche », pas le relais. */
final class RelaySocketsTest extends CronTestCase
{
    /** @return array<string, mixed> */
    private function socket(string $name): array
    {
        $relay = new Relay($this->gpio, $this->tools->status);
        foreach ($relay->sockets() as $socket) {
            if ($socket['name'] === $name) {
                return $socket;
            }
        }
        self::fail('prise absente : ' . $name);
    }

    public function testSkimmerSocketFollowsSwitch(): void
    {
        $this->gpio->relays['ecumeur'] = true;
        self::assertSame(['on' => true, 'text' => 'En marche'], array_intersect_key($this->socket('ecumeur'), ['on' => 0, 'text' => 0]));

        $this->gpio->relays['ecumeur'] = false; // godet plein ou pause : le cron a coupé la prise
        self::assertSame(['on' => true, 'text' => 'En marche · prise coupée'], array_intersect_key($this->socket('ecumeur'), ['on' => 0, 'text' => 0]));

        $this->tools->status->set('on_off_ecumeur', false);
        self::assertSame(['on' => false, 'text' => 'Arrêté'], array_intersect_key($this->socket('ecumeur'), ['on' => 0, 'text' => 0]));
    }

    public function testOtherSocketsFollowRelay(): void
    {
        self::assertSame(['on' => true, 'text' => 'Allumée'], array_intersect_key($this->socket('brassage_1'), ['on' => 0, 'text' => 0]));
        $this->gpio->down = true;
        self::assertSame(['on' => null, 'text' => 'Inconnu'], array_intersect_key($this->socket('brassage_1'), ['on' => 0, 'text' => 0]));
    }
}
