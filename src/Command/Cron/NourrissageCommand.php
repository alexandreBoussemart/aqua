<?php

namespace App\Command\Cron;

use App\Domain\Equipment as E;
use App\Gpio\GpioException;
use App\Repository\FeedingRepository;
use App\Service\Feeding;
use Symfony\Component\Console\Attribute\AsCommand;
use Symfony\Component\Console\Command\Command;
use Symfony\Component\Console\Input\InputInterface;
use Symfony\Component\Console\Output\OutputInterface;

/**
 * Nourrissage automatique (poissons et coraux) : distribue les créneaux dus ; s'ils sont désactivés pour aujourd'hui (accueil), ils sont notés « sautés ».
 * États (path « nourrissage ») : state_2 OK, state_3 erreur GPIO, state_4 erreur cron, state_98 / state_99.
 */
#[AsCommand('app:cron:nourrissage', 'Nourrissage : distribue les portions programmées')]
final class NourrissageCommand extends Command
{
    public function __construct(private readonly CronTools $t, private readonly Feeding $feeding, private readonly FeedingRepository $repository)
    {
        parent::__construct();
    }

    protected function execute(InputInterface $input, OutputInterface $output): int
    {
        try {
            if ($this->t->skipEquipment(E::NOURRISSAGE, E::CONTROLE_NOURRISSAGE, 'Nourrissage automatique')) {
                return Command::SUCCESS;
            }
            $this->t->activity->touch(E::CONTROLE_NOURRISSAGE);
            $this->tick(new \DateTimeImmutable());
            // mode nourrissage en cours : rallumer le brassage à l'heure (vérifié toutes les 5 s jusqu'à la fin de la minute)
            $this->t->untilEndOfMinute(function () {
                if ($this->repository->pause()['until'] !== null) {
                    $this->feeding->resumeCirculation(new \DateTimeImmutable());
                }
            }, 12, 5);
        } catch (\Throwable $e) {
            try {
                $e instanceof GpioException
                    ? $this->t->states->set(E::NOURRISSAGE, 'state_3', true, 'Nourrissage - ERREUR GPIO - ' . $e->getMessage())
                    : $this->t->states->set(E::NOURRISSAGE, 'state_4', true, 'Cron nourrissage - ERREUR - ' . $e->getMessage());
            } catch (\Throwable) {
            }
            $output->writeln('<error>' . $e->getMessage() . '</error>');

            return Command::FAILURE;
        }

        return Command::SUCCESS;
    }

    /** @throws GpioException */
    public function tick(\DateTimeInterface $now): void
    {
        $this->feeding->resumeCirculation($now);
        foreach ($this->feeding->due($now) as $schedule) {
            if ($this->feeding->isSkippedOn($now)) {
                $this->repository->log('saute', $schedule['portions'], 0, true, 'Créneau sauté (désactivé pour aujourd\'hui depuis l\'accueil)', $schedule['id']);
                continue;
            }
            $this->feeding->feed($schedule['portions'], 'auto', $schedule['id'], $schedule['feeder']);
            $this->t->states->set(E::NOURRISSAGE, 'state_2', false, sprintf('Nourrissage - OK (%s : %d portion%s à %s)', mb_strtolower(Feeding::FEEDERS[$schedule['feeder']]['label'] ?? '?'), $schedule['portions'], $schedule['portions'] > 1 ? 's' : '', $schedule['time']));
        }
        // erreur GPIO / cron d'un passage précédent : un passage complet la lève, sans attendre le prochain repas
        if ($this->t->states->isIn(E::NOURRISSAGE, ['state_3', 'state_4'])) {
            $this->t->states->set(E::NOURRISSAGE, 'state_2', false, 'Nourrissage - OK (cron rétabli)');
        }
    }
}
