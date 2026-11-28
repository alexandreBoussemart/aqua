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
 * Cuve d'eau osmosée (réserve de l'osmolateur) : niveau bas = état en erreur, donc mail d'alerte (cron mail,
 * relancé selon « temps_rappel_mail ») et tâche dans la To Do list du dashboard (Reminders::todo()).
 */
#[AsCommand('app:cron:cuve-osmose', "Cuve d'eau osmosée : niveau (double lecture à 2 s), alerte si bas")]
final class CuveOsmoseCommand extends Command
{
    public function __construct(private readonly CronTools $t, private readonly LevelSensors $sensors)
    {
        parent::__construct();
    }

    protected function execute(InputInterface $input, OutputInterface $output): int
    {
        try {
            if ($this->t->skipEquipment(E::CUVE_OSMOSE, E::CONTROLE_CUVE_OSMOSE, "Cuve d'eau osmosée")) {
                return Command::SUCCESS;
            }
            $values = $this->sensors->readStable(Levels::CUVE_OSMOSE_INPUTS, 2.0);
            if ($values !== null) {
                [$state, $error, $message] = Levels::cuveOsmose($values);
                $this->t->states->set(E::CUVE_OSMOSE, $state, $error, $message);
            }
            $this->t->activity->touch(E::CONTROLE_CUVE_OSMOSE);
        } catch (\Throwable $e) {
            try {
                $e instanceof GpioException
                    ? $this->t->states->set(E::CUVE_OSMOSE, 'state_3', true, 'Cuve eau osmosée - ERREUR GPIO - ' . $e->getMessage())
                    : $this->t->states->set(E::CUVE_OSMOSE, 'state_4', true, 'Cron cuve eau osmosée - ERREUR - ' . $e->getMessage());
            } catch (\Throwable) {
            }
            $output->writeln('<error>' . $e->getMessage() . '</error>');

            return Command::FAILURE;
        }

        return Command::SUCCESS;
    }
}
