<?php

namespace App\Tests\Unit;

use App\Domain\Equipment;
use App\Domain\GpioWiring;
use App\Domain\Levels;
use PHPUnit\Framework\TestCase;

/** Le schéma de câblage (page Câblage GPIO) doit correspondre au brochage du service GPIO (config/gpio.json). */
final class GpioWiringTest extends TestCase
{
    /** @return array{inputs: array<string, int>, relays: array<string, array{n: int, pin: int, active_low?: bool, contact: string, watchdog?: int}>} */
    private static function gpioConfig(): array
    {
        return json_decode((string)file_get_contents(dirname(__DIR__, 2) . '/config/gpio.json'), true, flags: JSON_THROW_ON_ERROR);
    }

    public function testWiringMatchesGpioConfig(): void
    {
        $config = self::gpioConfig();
        $declared = [];
        foreach (GpioWiring::CONNECTIONS as $pin => $connection) {
            if (empty($connection['gpio'])) {
                continue;
            }
            $name = $connection['gpio'];
            $bcm = $connection['type'] === GpioWiring::TYPE_RELAY ? ($config['relays'][$name]['pin'] ?? null) : ($config['inputs'][$name] ?? null);
            self::assertSame($connection['bcm'], $bcm, "Broche $pin ($name) : config/gpio.json déclare GPIO " . var_export($bcm, true));
            self::assertSame($connection['bcm'], GpioWiring::HEADER[$pin][1], "Broche physique $pin ≠ GPIO {$connection['bcm']}");
            $declared[] = $name;
        }
        sort($declared);
        $expected = [...array_keys($config['inputs']), ...array_keys($config['relays'])];
        sort($expected);
        self::assertSame($expected, $declared, 'Chaque entrée / relais de config/gpio.json doit figurer sur le schéma');
    }

    public function testNamesUsedByPhpExistInGpioConfig(): void
    {
        $config = self::gpioConfig();
        self::assertSame(array_keys(Equipment::RELAYS), array_keys($config['relays']));
        foreach ([...Levels::ECUMEUR_INPUTS, ...Levels::OSMOLATEUR_INPUTS, ...Levels::BAILLING_INPUTS, ...Levels::CUVE_OSMOSE_INPUTS] as $input) {
            self::assertArrayHasKey($input, $config['inputs']);
        }
    }

    public function testEverySensorHasSettings(): void
    {
        self::assertEqualsCanonicalizing(array_keys(self::gpioConfig()['inputs']), array_keys(Levels::SENSORS), 'page Capteurs : un réglage par entrée de config/gpio.json');
        $migration = (string)file_get_contents(dirname(__DIR__, 2) . '/migrations/2026_11_28_012_cuve_osmose_et_sens_capteurs.sql');
        foreach (array_keys(Levels::SENSORS) as $name) {
            self::assertStringContainsString("('$name')", $migration, "$name : ligne de core_config_sensor");
        }
    }

    public function testNoPinUsedTwice(): void
    {
        $config = self::gpioConfig();
        $pins = [...array_values($config['inputs']), ...array_column($config['relays'], 'pin')];
        self::assertCount(count($pins), array_unique($pins));
    }

    public function testPumpHasWatchdog(): void
    {
        self::assertGreaterThan(0, self::gpioConfig()['relays']['pompe_osmolateur']['watchdog'] ?? 0, 'la pompe doit être coupée si le cron ne la confirme plus');
    }

    public function testRelaysAreNumberedSocketsWithKnownContact(): void
    {
        $relays = self::gpioConfig()['relays'];
        self::assertSame(range(1, 15), array_column($relays, 'n'), 'prises numérotées 1 à 15, dans l\'ordre');
        foreach ($relays as $name => $relay) {
            self::assertContains($relay['contact'], ['NO', 'NC'], $name);
        }
    }

    public function testFailSafeWiring(): void
    {
        $relays = self::gpioConfig()['relays'];
        self::assertSame('NO', $relays['pompe_osmolateur']['contact'], 'pompe de l\'osmolateur coupée si le Pi est éteint');
        self::assertSame('NC', $relays['alimentation_raspberry']['contact'], 'le Pi doit rester alimenté quand le relais est au repos');
        foreach (['eclairage_aquarium', 'eclairage_decante'] as $name) {
            self::assertSame('NC', $relays[$name]['contact'], "$name : allumé par défaut (au repos, Pi éteint)");
        }
        // modules déclenchés à l'état haut (cavalier H) : les GPIO 9 à 27, tirés à l'état bas à la mise sous tension,
        // gardent les relais au repos pendant le démarrage ; les GPIO 0 à 8 (tirés à l'état haut) sont réservés aux prises libres
        foreach ($relays as $name => $relay) {
            self::assertFalse($relay['active_low'] ?? true, "$name : module 1 relais, cavalier sur H");
            if (!str_starts_with($name, 'prise_')) {
                self::assertGreaterThanOrEqual(9, $relay['pin'], "$name : broche tirée à l'état bas au démarrage");
            }
        }
    }

    public function testBootConfigCoversAllRelays(): void
    {
        $relays = self::gpioConfig()['relays'];
        $lines = GpioWiring::bootConfig($relays);
        self::assertCount(1, $lines);
        self::assertMatchesRegularExpression('/^gpio=[\d,]+=op,dl$/', $lines[0]);
        $pins = array_map('intval', explode(',', explode('=', $lines[0])[1]));
        self::assertEqualsCanonicalizing(array_column($relays, 'pin'), $pins);
    }

    public function testSocketsFillThreeStripsOfFive(): void
    {
        $sockets = GpioWiring::sockets(self::gpioConfig()['relays']);
        $strips = array_chunk($sockets, GpioWiring::SOCKETS_PER_STRIP);
        self::assertCount(3, $strips);
        self::assertSame([1, 2, 3, 4, 5], array_column($strips[0], 'n'));
        self::assertSame([11, 12, 13, 14, 15], array_column($strips[2], 'n'));
        foreach ($sockets as $socket) {
            self::assertSame($socket['bcm'], GpioWiring::HEADER[$socket['pin']][1], "prise {$socket['n']} : broche physique");
            self::assertSame($socket['name'], GpioWiring::CONNECTIONS[$socket['pin']]['gpio'] ?? null, "prise {$socket['n']} : schéma GPIO");
        }
    }

    public function testHeaderHas40Pins(): void
    {
        self::assertCount(20, GpioWiring::rows());
    }
}
