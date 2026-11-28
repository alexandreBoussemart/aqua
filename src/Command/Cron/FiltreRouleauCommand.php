<?php

namespace App\Command\Cron;

use App\Domain\Equipment as E;
use App\Domain\Levels;
use App\Gpio\GpioException;
use App\Service\FilterRoller;
use App\Service\LevelSensors;
use Symfony\Component\Console\Attribute\AsCommand;
use Symfony\Component\Console\Command\Command;
use Symfony\Component\Console\Input\InputInterface;
use Symfony\Component\Console\Output\OutputInterface;

/**
 * Filtre à rouleau : quand le niveau d'eau monte (papier encrassé), le moteur 12 V fait avancer le papier pendant
 * « temps_moteur_filtre_rouleau » secondes. On laisse ensuite le niveau redescendre (SETTLE_SECONDS) avant de relire.
 * Après MAX_ADVANCES avances sans retour au niveau normal : erreur (rouleau vide ou bloqué), plus d'avance jusqu'au
 * retour du niveau normal. Le moteur a un watchdog de 3 s côté service GPIO (commande « on » renouvelée pendant l'avance).
 * États (path « filtre_rouleau ») : state_2 niveau normal, state_3 / state_4 / state_5 avance 1, 2, 3 ;
 * state_1 erreur niveau toujours haut ; state_6 erreur GPIO ; state_7 erreur cron ; state_98 / state_99 désactivé.
 */
#[AsCommand('app:cron:filtre-rouleau', 'Filtre à rouleau : avance du papier quand le niveau monte (lecture toutes les 5 s)')]
final class FiltreRouleauCommand extends Command
{
    public const MOTOR = FilterRoller::MOTOR;
    public const MAX_ADVANCES = 3;
    public const SETTLE_SECONDS = 30;
    /** avance n (1 à MAX_ADVANCES) => état */
    private const ADVANCE_STATES = [1 => 'state_3', 2 => 'state_4', 3 => 'state_5'];

    public function __construct(private readonly CronTools $t, private readonly LevelSensors $sensors, private readonly FilterRoller $roller)
    {
        parent::__construct();
    }

    protected function execute(InputInterface $input, OutputInterface $output): int
    {
        try {
            if ($this->t->skipEquipment(E::FILTRE_ROULEAU, E::CONTROLE_FILTRE_ROULEAU, 'Filtre à rouleau')) {
                $this->t->relay->tryOff(self::MOTOR);

                return Command::SUCCESS;
            }
            $this->t->untilEndOfMinute(fn() => $this->tick(), 20, 5);
        } catch (\Throwable $e) {
            $this->t->relay->tryOff(self::MOTOR); // le moteur d'abord
            try {
                $e instanceof GpioException
                    ? $this->t->states->set(E::FILTRE_ROULEAU, 'state_6', true, 'Filtre à rouleau - ERREUR GPIO - ' . $e->getMessage())
                    : $this->t->states->set(E::FILTRE_ROULEAU, 'state_7', true, 'Cron filtre à rouleau - ERREUR - ' . $e->getMessage());
            } catch (\Throwable) {
            }
            $output->writeln('<error>' . $e->getMessage() . '</error>');

            return Command::FAILURE;
        }

        return Command::SUCCESS;
    }

    /** Un passage : lecture du niveau, avance du papier si nécessaire. */
    public function tick(): void
    {
        $this->t->activity->touch(E::CONTROLE_FILTRE_ROULEAU);
        $values = $this->sensors->readStable(Levels::FILTRE_ROULEAU_INPUTS, 1.0);
        if ($values === null) {
            return; // niveau en mouvement
        }
        if (!Levels::filtreRouleauHigh($values)) {
            $this->t->states->set(E::FILTRE_ROULEAU, 'state_2', false, 'Filtre à rouleau - niveau normal');

            return;
        }

        $state = $this->t->states->find(E::FILTRE_ROULEAU);
        $done = (int)(array_search($state['value'] ?? '', self::ADVANCE_STATES, true) ?: 0);
        if ($done > 0 && time() - strtotime((string)($state['created_at'] ?? '')) < self::SETTLE_SECONDS) {
            return; // avance récente : on laisse le niveau redescendre
        }
        if (($state['value'] ?? '') === 'state_1' || $done >= self::MAX_ADVANCES) {
            $this->t->states->set(E::FILTRE_ROULEAU, 'state_1', true, sprintf(
                'Filtre à rouleau - ERREUR - niveau toujours haut après %d avances (rouleau vide ou bloqué)',
                self::MAX_ADVANCES
            ));

            return;
        }

        $seconds = $this->roller->advance();
        $this->t->states->set(E::FILTRE_ROULEAU, self::ADVANCE_STATES[$done + 1], false, sprintf(
            'Filtre à rouleau - avance du papier %d/%d (%d s)',
            $done + 1,
            self::MAX_ADVANCES,
            $seconds
        ));
    }
}
