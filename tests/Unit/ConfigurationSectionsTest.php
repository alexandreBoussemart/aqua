<?php

namespace App\Tests\Unit;

use App\Controller\ConfigurationController as C;
use PHPUnit\Framework\TestCase;

/** Répartition des réglages et interrupteurs dans les sous-onglets de la page Configuration. */
final class ConfigurationSectionsTest extends TestCase
{
    public function testRefugeLightingSwitchesAreWithTheirSettings(): void
    {
        $values = [['name' => 'eclairage_refuge_debut'], ['name' => 'eclairage_refuge_fin'], ['name' => 'inconnu']];
        $statuses = [
            ['name' => 'refuge_eclairage', 'groupe' => 2], ['name' => 'force_turn_on_eclairage', 'groupe' => 6],
            ['name' => 'disable_all_cron', 'groupe' => 6], ['name' => 'mail', 'groupe' => 3], ['name' => 'nouveau', 'groupe' => 42],
            ['name' => 'on_off_osmolateur', 'groupe' => 5], ['name' => 'on_off_ecumeur', 'groupe' => 5], ['name' => 'filtre_rouleau', 'groupe' => 1],
        ];

        $refuge = C::valueSections($values, $statuses)['reglages'][0];
        self::assertSame('Éclairage du refuge', $refuge['title']);
        self::assertSame(['refuge_eclairage', 'force_turn_on_eclairage'], array_column($refuge['statuses'], 'name'));
        self::assertSame('Autres', C::valueSections($values, $statuses)['reglages'][1]['title'], 'réglage sans section');

        $sections = C::statusSections($statuses);
        $shown = array_merge(...array_map(fn(array $s) => array_column($s['items'], 'name'), array_merge(...array_values($sections))));
        self::assertNotContains('refuge_eclairage', $shown, 'pas affiché deux fois');
        self::assertNotContains('force_turn_on_eclairage', $shown);
        self::assertContains('disable_all_cron', $shown);
        self::assertNotContains('on_off_osmolateur', $shown, 'marche / arrêt : seulement sur l\'accueil');
        self::assertNotContains('on_off_ecumeur', $shown);
        self::assertNotContains('filtre_rouleau', $shown, 'réglé sur la page Filtre à rouleau');
        self::assertCount(1, C::valueSections([['name' => 'temps_moteur_filtre_rouleau'], ['name' => 'temperature_max']])['reglages'], 'durée d\'avance : page Filtre à rouleau');
        $interrupteurs = $sections['interrupteurs'];
        self::assertSame('Autres', $interrupteurs[count($interrupteurs) - 1]['title'], 'groupe inconnu');
        self::assertSame(['mail'], array_column($sections['notifications'][0]['items'], 'name'));
    }
}
