<?php

namespace App\Tests\Unit\Cron;

use App\Command\Cron\RefugeTropPleinCommand;

/** Trop-plein du refuge : flotteur déclenché ⇒ pompe du refuge coupée, jamais rallumée automatiquement. */
final class RefugeTropPleinCommandTest extends CronTestCase
{
    /** @return array{0: string, 1: int} */
    private function value(): array
    {
        $state = $this->state('refuge_trop_plein');

        return [(string)$state['value'], (int)$state['error']];
    }

    /** relu à chaque fois (pas de déduction statique sur la propriété du faux GPIO) */
    private function pumpOn(): bool
    {
        return $this->gpio->relays['pompe_refuge'];
    }

    public function testOverflowCutsPumpUntilTurnedBackOnByHand(): void
    {
        $command = new RefugeTropPleinCommand($this->tools, $this->sensors);
        $command->tick();
        self::assertSame(['state_2', 0], $this->value());
        self::assertTrue($this->pumpOn());

        $this->gpio->inputs['refuge_trop_plein'] = 0;
        $command->tick();
        self::assertSame(['state_1', 1], $this->value());
        self::assertFalse($this->pumpOn(), 'pompe coupée');

        $this->gpio->relays['pompe_refuge'] = true; // rallumée à la main alors que le niveau est encore haut
        $command->tick();
        self::assertFalse($this->pumpOn(), 'recoupée tant que le niveau est haut');

        $this->gpio->inputs['refuge_trop_plein'] = 1;
        $command->tick();
        self::assertSame(['state_5', 1], $this->value(), 'niveau redescendu, pompe toujours coupée');
        self::assertFalse($this->pumpOn(), 'jamais rallumée automatiquement');

        $this->gpio->relays['pompe_refuge'] = true; // prise n° 4 rallumée depuis l'accueil
        $command->tick();
        self::assertSame(['state_2', 0], $this->value());
    }

    public function testInvertedSensor(): void
    {
        $this->db->insert('core_config_sensor', ['name' => 'refuge_trop_plein', 'inverted' => 1]);
        $command = new RefugeTropPleinCommand($this->tools, $this->sensors);
        $command->tick();
        self::assertSame(['state_1', 1], $this->value(), 'sens inversé : contact ouvert = trop haut');
        self::assertFalse($this->pumpOn());
    }
}
