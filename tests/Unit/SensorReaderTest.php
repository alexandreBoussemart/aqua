<?php

namespace App\Tests\Unit;

use App\Config\AppConfig;
use App\Repository\TemperatureProbeRepository;
use Doctrine\DBAL\DriverManager;
use App\Service\SensorReader;
use PHPUnit\Framework\TestCase;

final class SensorReaderTest extends TestCase
{
    private SensorReader $reader;

    protected function setUp(): void
    {
        $this->reader = new SensorReader(new AppConfig('/dev/null'));
    }

    public function testParseValidReading(): void
    {
        $content = "7a 01 4b 46 7f ff 06 10 5c : crc=5c YES\n7a 01 4b 46 7f ff 06 10 5c t=25625\n";
        self::assertSame(25.625, $this->reader->parse($content));
    }

    public function testParseNegativeReading(): void
    {
        self::assertSame(-1.5, $this->reader->parse("xx : crc=00 YES\nxx t=-1500"));
    }

    public function testRejectsBadCrc(): void
    {
        self::assertNull($this->reader->parse("7a 01 : crc=5c NO\n7a 01 t=25625"));
    }

    public function testRejectsPowerOnResetValue(): void
    {
        self::assertNull($this->reader->parse("xx : crc=00 YES\nxx t=85000"));
    }

    public function testRejectsGarbage(): void
    {
        self::assertNull($this->reader->parse(''));
        self::assertNull($this->reader->parse('n/a'));
    }

    public function testMissingFileThrows(): void
    {
        $this->expectException(\RuntimeException::class);
        $this->reader->readRaw('/nope/w1_slave');
    }

    /** Bus 1-Wire factice (2 sondes + un dossier qui n'est pas une DS18B20) et config.json de repli. */
    private function busReader(?TemperatureProbeRepository $probes = null): SensorReader
    {
        $dir = sys_get_temp_dir() . '/aqua-w1-' . bin2hex(random_bytes(4));
        foreach (['28-0000000000e1' => 21500, '28-0000000000a2' => 19250, 'w1_bus_master1' => null] as $name => $t) {
            mkdir("{$dir}/devices/{$name}", 0777, true);
            if ($t !== null) {
                file_put_contents("{$dir}/devices/{$name}/w1_slave", "xx : crc=00 YES\nxx t={$t}\n");
            }
        }
        file_put_contents("{$dir}/config.json", json_encode([
            'file_temperature_eau' => '/repli/eau', 'file_temperature_air' => '/repli/air', 'w1_devices_dir' => "{$dir}/devices/",
        ]));

        return new SensorReader(new AppConfig("{$dir}/config.json"), $probes);
    }

    private function probeRepository(): TemperatureProbeRepository
    {
        $db = DriverManager::getConnection(['driver' => 'pdo_sqlite', 'memory' => true]);
        $db->executeStatement('CREATE TABLE core_config_probe (role VARCHAR(8) PRIMARY KEY, serial VARCHAR(32) NOT NULL UNIQUE, updated_at DATETIME NULL)');

        return new TemperatureProbeRepository($db);
    }

    public function testDetectsOnlyDs18b20Probes(): void
    {
        self::assertSame(['28-0000000000a2', '28-0000000000e1'], $this->busReader()->detected());
    }

    public function testSerialValidation(): void
    {
        self::assertTrue(SensorReader::isSerial('28-011921136350'));
        self::assertFalse(SensorReader::isSerial('w1_bus_master1'));
        self::assertFalse(SensorReader::isSerial('28-../../etc'));
    }

    public function testFallsBackToConfigJsonWithoutAssignment(): void
    {
        $reader = $this->busReader($this->probeRepository());
        self::assertSame('/repli/eau', $reader->waterFile());
        self::assertSame('/repli/air', $reader->airFile());
    }

    public function testUsesAssignedProbes(): void
    {
        $probes = $this->probeRepository();
        $probes->replace(['eau' => '28-0000000000a2', 'air' => '28-0000000000e1']);
        $reader = $this->busReader($probes);
        self::assertSame(19.25, $reader->read($reader->waterFile()));
        self::assertSame(21.5, $reader->read($reader->airFile()));

        $probes->replace(['air' => '28-0000000000a2']);
        self::assertSame('/repli/eau', $reader->waterFile());
        self::assertSame(19.25, $reader->read($reader->airFile()));
    }

    public function testFallsBackWhenDatabaseFails(): void
    {
        $db = DriverManager::getConnection(['driver' => 'pdo_sqlite', 'memory' => true]);   // table absente
        self::assertSame('/repli/eau', $this->busReader(new TemperatureProbeRepository($db))->waterFile());
    }
}
