<?php

namespace App\Tests\Unit;

use App\Controller\ConfigurationController;
use App\Service\Urgency;
use PHPUnit\Framework\TestCase;
use Symfony\Component\Yaml\Yaml;

/** Phrase lue par Home Assistant / Google Home et configuration YAML proposée. */
final class UrgencySpeechTest extends TestCase
{
    public function testAllGood(): void
    {
        self::assertSame('Eau à 25,6 degrés. Tout va bien, rien à faire.', Urgency::speech([], [], 25.6));
        self::assertSame('Tout va bien, rien à faire.', Urgency::speech([], [], null));
    }

    public function testProblemsAndTasks(): void
    {
        $speech = Urgency::speech(
            ['Cuve eau osmosée - ERREUR - niveau bas, cuve à remplir', 'Osmolateur - ERREUR GPIO - Service GPIO injoignable (gpio:7070) : php_network_getaddresses'],
            ['Pas de mesure du Ca depuis 31 jours !'],
            25.63,
        );
        self::assertSame(
            'Eau à 25,63 degrés. Attention, 2 problèmes : cuve eau osmosée : niveau bas, cuve à remplir ; osmolateur : erreur de communication avec les capteurs. '
            . '1 chose à faire : pas de mesure du Ca depuis 31 jours.',
            $speech
        );
    }

    public function testLongTodoListIsSummarized(): void
    {
        $speech = Urgency::speech([], array_map(fn(int $i) => "Tâche $i", range(1, 8)), null);
        self::assertStringStartsWith('Aucun problème. 8 choses à faire : tâche 1 ; tâche 2 ; tâche 3 ; tâche 4 ; tâche 5, et 3 autres.', $speech);
    }

    public function testHomeAssistantYamlIsValid(): void
    {
        $config = Yaml::parse(ConfigurationController::homeAssistantYaml('https://myreefpi.app.local/api/etat', 'abc123'));
        self::assertSame('https://myreefpi.app.local/api/etat', $config['rest'][0]['resource']);
        self::assertSame('Bearer abc123', $config['rest'][0]['headers']['Authorization']);
        self::assertFalse($config['rest'][0]['verify_ssl'], 'certificat local');
        self::assertSame(['speech', 'errors', 'tasks', 'temperature'], $config['rest'][0]['sensor'][0]['json_attributes']);
        self::assertSame('tts.speak', $config['script aquarium']['etat_aquarium']['sequence'][2]['action']);
        self::assertSame(['aquarium_injoignable', 'aquarium_de_retour'], array_column($config['automation aquarium'], 'id'), 'surveillance extérieure');
        self::assertSame('unavailable', $config['automation aquarium'][0]['triggers'][0]['to']);
        self::assertArrayNotHasKey('verify_ssl', Yaml::parse(ConfigurationController::homeAssistantYaml('http://192.168.1.16/aqua/api/etat', 't'))['rest'][0]);
    }
}
