<?php

namespace App\Tests\Unit\Cron;

use App\Command\Cron\LedUrgenceCommand;
use App\Repository\StateRepository;
use App\Service\Urgency;

/** LED d'urgence : allumée si une erreur est active ou si la To Do list n'est pas vide. */
final class LedUrgenceCommandTest extends CronTestCase
{
    /** @var list<string> */
    private array $todo = [];
    private LedUrgenceCommand $command;

    protected function setUp(): void
    {
        parent::setUp();
        $this->enable('led_urgence');
        $states = $this->tools->states;
        $test = $this;
        // erreurs réelles (base SQLite) + To Do list simulée
        $urgency = new class ($states, $test) extends Urgency {
            public function __construct(private readonly StateRepository $s, private readonly LedUrgenceCommandTest $test)
            {
            }

            public function reasons(): array
            {
                return [...$this->s->activeErrorMessages(), ...$this->test->todo()];
            }
        };
        $this->command = new LedUrgenceCommand($this->tools, $this->gpio, $urgency);
    }

    /** @return list<string> */
    public function todo(): array
    {
        return $this->todo;
    }

    private function led(): bool
    {
        return $this->gpio->relays['led_urgence'];
    }

    public function testOffWhenAllIsWell(): void
    {
        $this->command->tick();
        self::assertFalse($this->led());
        self::assertSame([], $this->gpio->commands, 'déjà éteinte : aucune commande');
    }

    public function testLitOnActiveError(): void
    {
        $this->tools->states->set('cuve_osmose', 'state_1', true, 'Cuve eau osmosée - ERREUR - niveau bas');
        $this->command->tick();
        self::assertTrue($this->led());
        self::assertStringContainsString("LED d'urgence allumée : Cuve eau osmosée", (string)$this->db->fetchOne('SELECT message FROM log ORDER BY id DESC'));

        $this->tools->states->set('cuve_osmose', 'state_2', false, 'Cuve eau osmosée - niveau OK');
        $this->command->tick();
        self::assertFalse($this->led());
    }

    public function testExcludedErrorDoesNotLight(): void
    {
        $this->tools->states->set('ecumeur', 'state_4', true, 'Ecumeur - off', true); // mis sur « off » volontairement
        $this->command->tick();
        self::assertFalse($this->led());
    }

    public function testLitWhenTodoListIsNotEmpty(): void
    {
        $this->todo = ["Pas de changement d'eau depuis 15 jours !"];
        $this->command->tick();
        self::assertTrue($this->led());
    }

    public function testSwitchedOffOrAllCronsPausedKeepsLedOff(): void
    {
        $this->todo = ['à faire'];
        $this->disable('led_urgence');
        $this->command->tick();
        self::assertFalse($this->led());

        $this->enable('led_urgence', 'disable_all_cron');
        $this->command->tick();
        self::assertFalse($this->led());
    }
}
