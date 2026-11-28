<?php

namespace App\Command\Cron;

use App\Domain\Equipment as E;
use App\Domain\Levels;
use App\Gpio\GpioException;
use App\Service\LevelSensors;
use Symfony\Component\Console\Attribute\AsCommand;
use Symfony\Component\Console\Command\Command;
use Symfony\Component\Console\Input\InputInterface;
use Symfony\Component\Console\Output\OutputInterface;

/**
 * Détecteur de fuite (contact sec) : lu toutes les 5 s, double lecture à 1 s. Fuite = état en erreur (alerte critique :
 * mail, iPhone, To Do list). Aucune action automatique sur les pompes.
 * États (path « fuite ») : state_1 fuite, state_2 sec, state_3 erreur GPIO, state_4 erreur cron, state_98 / state_99.
 */
#[AsCommand('app:cron:fuite', 'Détecteur de fuite : alerte critique dès que de l\'eau est détectée (lecture toutes les 5 s)')]
final class FuiteCommand extends Command
{
    public function __construct(private readonly CronTools $t, private readonly LevelSensors $sensors)
    {
        parent::__construct();
    }

    protected function execute(InputInterface $input, OutputInterface $output): int
    {
        try {
            if ($this->t->skipEquipment(E::FUITE, E::CONTROLE_FUITE, 'Détecteur de fuite')) {
                return Command::SUCCESS;
            }
            $this->t->untilEndOfMinute(fn() => $this->tick(), 12, 4);
        } catch (\Throwable $e) {
            try {
                $e instanceof GpioException
                    ? $this->t->states->set(E::FUITE, 'state_3', true, 'Détecteur de fuite - ERREUR GPIO - ' . $e->getMessage())
                    : $this->t->states->set(E::FUITE, 'state_4', true, 'Cron détecteur de fuite - ERREUR - ' . $e->getMessage());
            } catch (\Throwable) {
            }
            $output->writeln('<error>' . $e->getMessage() . '</error>');

            return Command::FAILURE;
        }

        return Command::SUCCESS;
    }

    public function tick(): void
    {
        $this->t->activity->touch(E::CONTROLE_FUITE);
        $values = $this->sensors->readStable(Levels::FUITE_INPUTS, 1.0);
        if ($values !== null) {
            [$state, $error, $message] = Levels::fuite($values);
            $this->t->states->set(E::FUITE, $state, $error, $message);
        }
    }
}
