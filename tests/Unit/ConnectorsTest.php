<?php

namespace App\Tests\Unit;

use App\Domain\Connectors;
use App\Domain\GpioWiring;
use PHPUnit\Framework\TestCase;

/** Connecteurs GX-12 du boîtier (page Câblage › Connecteurs) : cohérence avec config/gpio.json et le connecteur du Pi. */
final class ConnectorsTest extends TestCase
{
    /** @return array{inputs: array<string, int>, relays: array<string, array{n: int, pin: int, circuit?: string}>} */
    private static function gpioConfig(): array
    {
        return json_decode((string)file_get_contents(dirname(__DIR__, 2) . '/config/gpio.json'), true, flags: JSON_THROW_ON_ERROR);
    }

    public function testEveryInputAndRelayLeavesByExactlyOneConnector(): void
    {
        $config = self::gpioConfig();
        $names = [];
        foreach (Connectors::CONNECTORS as $connector) {
            foreach ($connector['pins'] as $pin) {
                if (in_array($pin[0], [Connectors::INPUT, Connectors::RELAY, Connectors::SW12], true)) {
                    $names[] = $pin[1];
                }
            }
        }
        $expected = [...array_keys($config['inputs']), ...array_keys($config['relays'])];
        sort($expected);
        sort($names);
        self::assertSame($expected, $names);
    }

    public function testRelaysOutsideTheBoxAreTheSocketRelays(): void
    {
        $config = self::gpioConfig();
        foreach (Connectors::CONNECTORS as $connector) {
            foreach ($connector['pins'] as $pin) {
                if ($pin[0] === Connectors::RELAY) {
                    self::assertArrayNotHasKey('circuit', $config['relays'][$pin[1]], "{$pin[1]} : relais de prise (rallonge)");
                } elseif ($pin[0] === Connectors::SW12) {
                    self::assertSame('12v', $config['relays'][$pin[1]]['circuit'] ?? null, "{$pin[1]} : relais 12 V");
                }
            }
        }
    }

    public function testFixedPinsMatchTheHeader(): void
    {
        $expected = [Connectors::GND => 'GND', Connectors::V3 => '3V3'];
        foreach (Connectors::all(self::gpioConfig()) as $c) {
            self::assertGreaterThanOrEqual(2, $c['count']);
            self::assertLessThanOrEqual(7, $c['count'], "{$c['label']} : 7 broches au plus en GX-12");
            self::assertCount($c['count'], $c['face']);
            foreach ($c['pins'] as $p) {
                if (isset($expected[$p['kind']])) {
                    self::assertSame($expected[$p['kind']], GpioWiring::HEADER[$p['pin']][0], "{$c['label']} broche {$p['n']}");
                }
                if ($p['bcm'] !== null && $p['pin'] !== null) {
                    self::assertSame($p['bcm'], GpioWiring::HEADER[$p['pin']][1], "{$c['label']} broche {$p['n']}");
                }
            }
        }
    }

    public function testTwelveVoltMinusIsAlwaysPinOne(): void
    {
        foreach (Connectors::all(self::gpioConfig()) as $c) {
            $kinds = array_column($c['pins'], 'kind');
            if (in_array(Connectors::V12N, $kinds, true)) {
                self::assertSame(Connectors::V12N, $kinds[0], "{$c['label']} : − 12 V en broche 1");
            }
            self::assertSame($c['powered'], (bool)array_intersect($kinds, [Connectors::V3, Connectors::V5, Connectors::V12N, Connectors::V12P, Connectors::SW12]));
        }
    }

    public function testLookalikesGroupSamePinCount(): void
    {
        $groups = Connectors::lookalikes(Connectors::all(self::gpioConfig()));
        self::assertSame([2, 3, 4], array_column($groups, 'count'));
        self::assertSame(['Pompe osmolateur', 'Éclairage refuge', 'Nourrisseur', "Niveau réserve d'eau osmosée", 'Capteur écumeur', 'Trop-plein refuge'], $groups[0]['labels']);
        self::assertTrue($groups[0]['mixed']);
        foreach ($groups as $g) {
            self::assertGreaterThan(1, count($g['labels']));
        }
    }

    /** Numéros gravés sur la façade : même ordre et mêmes nombres de broches que rangees dans boitier-connecteurs.scad. */
    public function testNumbersFollowTheFacadeOfThePrintedBox(): void
    {
        $scad = (string)file_get_contents(dirname(__DIR__, 2) . '/impression-3d/boitier-reef-pi/boitier-connecteurs.scad');
        self::assertSame(1, preg_match('/^rangees = \[(.*?)^\];/ms', $scad, $m));
        preg_match_all('/\["[^"]+", (\d+)\]/', $m[1], $pins);
        $connectors = Connectors::all(self::gpioConfig());
        self::assertSame(range(1, count($connectors)), array_column($connectors, 'number'));
        self::assertSame(array_map('intval', $pins[1]), array_column($connectors, 'count'));
    }
}
