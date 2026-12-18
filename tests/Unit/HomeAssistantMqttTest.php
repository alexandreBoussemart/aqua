<?php

namespace App\Tests\Unit;

use App\Domain\Equipment;
use App\Domain\HomeAssistantMqtt as Ha;
use App\Mqtt\MqttBridge;
use PHPUnit\Framework\TestCase;

/** Entités MQTT de Home Assistant : découverte cohérente, jamais de relais 12 V à watchdog en interrupteur. */
final class HomeAssistantMqttTest extends TestCase
{
    public function testSwitchesAreKnownRelaysWithoutWatchdog(): void
    {
        $gpio = json_decode((string)file_get_contents(__DIR__ . '/../../config/gpio.json'), true);
        self::assertIsArray($gpio);
        foreach (Ha::SWITCHES as $name) {
            self::assertArrayHasKey($name, Equipment::RELAYS);
            self::assertArrayNotHasKey('watchdog', $gpio['relays'][$name], "$name : un relais à watchdog ne se pilote pas en marche continue");
        }
        self::assertContains('pompe_remontee', Ha::SWITCHES);
    }

    public function testDiscoveryDescribesEveryEntity(): void
    {
        $discovery = Ha::discovery('test');
        self::assertCount(count(Ha::SWITCHES) + count(Ha::BUTTONS) + count(Ha::SENSORS) + 1, $discovery);
        $ids = [];
        foreach ($discovery as $topic => $json) {
            self::assertMatchesRegularExpression('#^homeassistant/(switch|button|sensor|binary_sensor)/myreefpi/[a-z0-9_]+/config$#', $topic);
            $config = json_decode($json, true);
            self::assertIsArray($config);
            self::assertSame(Ha::AVAILABILITY, $config['availability_topic']);
            self::assertSame(['myreefpi'], $config['device']['identifiers']);
            self::assertStringStartsWith(explode('/', $topic)[1] . '.myreefpi_', $config['default_entity_id']);
            $ids[] = $config['unique_id'];
        }
        self::assertSame($ids, array_unique($ids));
        $remontee = json_decode($discovery['homeassistant/switch/myreefpi/pompe_remontee/config'], true);
        self::assertSame('Pompe de remontée', $remontee['name']);
        self::assertSame(Ha::switchCommandTopic('pompe_remontee'), $remontee['command_topic']);
    }

    public function testSubscriptionsMatchCommandTopics(): void
    {
        $matches = static function (string $filter, string $topic): bool {
            return (bool)preg_match('#^' . str_replace('\+', '[^/]+', preg_quote($filter, '#')) . '$#', $topic);
        };
        $filters = MqttBridge::subscriptions();
        foreach (Ha::SWITCHES as $name) {
            self::assertTrue(array_any($filters, fn($f) => $matches($f, Ha::switchCommandTopic($name))));
        }
        foreach (array_keys(Ha::BUTTONS) as $key) {
            self::assertTrue(array_any($filters, fn($f) => $matches($f, Ha::buttonTopic($key))));
        }
    }

    public function testPhrasesCoverSwitchesAndButtons(): void
    {
        $phrases = Ha::phrases();
        self::assertCount(count(Ha::SWITCHES), $phrases['Prises']);
        self::assertCount(count(Ha::BUTTONS), $phrases['Actions']);
        self::assertContains('Allume la pompe de remontée / Éteins la pompe de remontée', array_column($phrases['Prises'], 'say'));
        self::assertContains("Allume l'écumeur / Éteins l'écumeur", array_column($phrases['Prises'], 'say'));
        self::assertContains('Allume le chauffage aquarium / Éteins le chauffage aquarium', array_column($phrases['Prises'], 'say'));
        self::assertContains('Nourris les poissons', array_column($phrases['Actions'], 'routine'));
    }

    public function testLegacyCleanupEmptiesEveryOldDiscoveryTopic(): void
    {
        $cleanup = Ha::legacyCleanup();
        self::assertCount(count(Ha::discovery('')) + 1, $cleanup);
        self::assertSame('', $cleanup['homeassistant/switch/aqua/pompe_remontee/config']);
        self::assertSame('', $cleanup['aqua/status']);
        foreach (array_keys($cleanup) as $topic) {
            self::assertStringNotContainsString('myreefpi', $topic);
        }
    }
}
