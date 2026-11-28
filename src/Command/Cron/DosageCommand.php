<?php

namespace App\Command\Cron;

use App\Domain\Equipment as E;
use App\Gpio\GpioException;
use App\Repository\DosingRepository;
use App\Service\Dosing;
use App\Service\DosingException;
use Symfony\Component\Console\Attribute\AsCommand;
use Symfony\Component\Console\Command\Command;
use Symfony\Component\Console\Input\InputInterface;
use Symfony\Component\Console\Output\OutputInterface;

/**
 * Pompes doseuses : verse les créneaux dus (heure atteinte depuis moins de 5 min, jour coché, pas encore traité aujourd'hui),
 * l'un après l'autre. Dose refusée (non calibrée, durée trop longue…) : état en erreur, alerte critique.
 * États (path « dosage ») : state_2 OK, state_1 dose refusée, state_3 erreur GPIO, state_4 erreur cron, state_98 / state_99.
 */
#[AsCommand('app:cron:dosage', 'Pompes doseuses : verse les quantités programmées')]
final class DosageCommand extends Command
{
    public function __construct(private readonly CronTools $t, private readonly Dosing $dosing, private readonly DosingRepository $repository)
    {
        parent::__construct();
    }

    protected function execute(InputInterface $input, OutputInterface $output): int
    {
        try {
            if ($this->t->skipEquipment(E::DOSAGE, E::CONTROLE_DOSAGE, 'Dosage automatique')) {
                return Command::SUCCESS;
            }
            $this->t->activity->touch(E::CONTROLE_DOSAGE);
            $this->tick(new \DateTimeImmutable());
        } catch (\Throwable $e) {
            try {
                $e instanceof GpioException
                    ? $this->t->states->set(E::DOSAGE, 'state_3', true, 'Pompes doseuses - ERREUR GPIO - ' . $e->getMessage())
                    : $this->t->states->set(E::DOSAGE, 'state_4', true, 'Cron pompes doseuses - ERREUR - ' . $e->getMessage());
            } catch (\Throwable) {
            }
            $output->writeln('<error>' . $e->getMessage() . '</error>');

            return Command::FAILURE;
        }

        return Command::SUCCESS;
    }

    /** Verse les créneaux dus à $now. @throws GpioException */
    public function tick(\DateTimeInterface $now): void
    {
        foreach ($this->dosing->due($now) as $schedule) {
            try {
                $this->dosing->dose($schedule['pump_id'], $schedule['ml'], 'auto', $schedule['id']);
                $pump = $this->repository->find($schedule['pump_id']);
                $this->t->states->set(E::DOSAGE, 'state_2', false, sprintf('Pompes doseuses - OK (%s : %s ml à %s)', $pump['name'] ?? '?', Dosing::ml($schedule['ml']), $schedule['time']));
            } catch (DosingException $e) {
                $this->t->states->set(E::DOSAGE, 'state_1', true, 'Pompes doseuses - ERREUR - ' . $e->getMessage());
            }
        }
        // erreur GPIO / cron d'un passage précédent : un passage complet la lève (une dose refusée reste signalée)
        if ($this->t->states->isIn(E::DOSAGE, ['state_3', 'state_4'])) {
            $this->t->states->set(E::DOSAGE, 'state_2', false, 'Pompes doseuses - OK (cron rétabli)');
        }
    }
}
