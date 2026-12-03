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
 * Trop-plein du refuge (flotteur anti-débordement, GPIO 0) : lu toutes les 5 s, double lecture à 1 s.
 * Niveau trop haut ⇒ pompe du refuge (prise n° 4) coupée tout de suite, puis recoupée à chaque passage tant que le
 * niveau reste haut (même rallumée à la main). Elle n'est jamais rallumée automatiquement : l'écoulement est
 * sans doute bouché, la rallumer referait monter l'eau ; on la rallume depuis sa prise une fois l'écoulement vérifié.
 * États (path « refuge_trop_plein ») : state_1 niveau trop haut (pompe coupée), state_2 normal, state_3 erreur GPIO,
 * state_4 erreur cron, state_5 niveau redescendu mais pompe encore coupée, state_98 / state_99.
 */
#[AsCommand('app:cron:refuge-trop-plein', 'Trop-plein du refuge : coupe la pompe du refuge si le refuge va déborder (lecture toutes les 5 s)')]
final class RefugeTropPleinCommand extends Command
{
    public const RELAY = 'pompe_refuge';

    public function __construct(private readonly CronTools $t, private readonly LevelSensors $sensors)
    {
        parent::__construct();
    }

    protected function execute(InputInterface $input, OutputInterface $output): int
    {
        try {
            if ($this->t->skipEquipment(E::REFUGE_TROP_PLEIN, E::CONTROLE_REFUGE_TROP_PLEIN, 'Trop-plein du refuge')) {
                return Command::SUCCESS;
            }
            $this->t->untilEndOfMinute(fn() => $this->tick(), 12, 4);
        } catch (\Throwable $e) {
            try {
                $e instanceof GpioException
                    ? $this->t->states->set(E::REFUGE_TROP_PLEIN, 'state_3', true, 'Trop-plein du refuge - ERREUR GPIO - ' . $e->getMessage())
                    : $this->t->states->set(E::REFUGE_TROP_PLEIN, 'state_4', true, 'Cron trop-plein du refuge - ERREUR - ' . $e->getMessage());
            } catch (\Throwable) {
            }
            $output->writeln('<error>' . $e->getMessage() . '</error>');

            return Command::FAILURE;
        }

        return Command::SUCCESS;
    }

    public function tick(): void
    {
        $this->t->activity->touch(E::CONTROLE_REFUGE_TROP_PLEIN);
        $values = $this->sensors->readStable(Levels::REFUGE_TROP_PLEIN_INPUTS, 1.0);
        if ($values === null) {
            return;
        }
        if (Levels::refugeTropPlein($values)) {
            $this->t->relay->off(self::RELAY); // couper d'abord, signaler ensuite
            $this->t->states->set(E::REFUGE_TROP_PLEIN, 'state_1', true, 'Trop-plein du refuge - ERREUR - niveau trop haut, pompe du refuge coupée');

            return;
        }
        if (!$this->t->states->isIn(E::REFUGE_TROP_PLEIN, ['state_1', 'state_5'])) {
            $this->t->states->set(E::REFUGE_TROP_PLEIN, 'state_2', false, 'Trop-plein du refuge - niveau normal');

            return;
        }
        // coupée par le trop-plein : on attend que la prise soit rallumée à la main
        $running = $this->t->relay->states()[self::RELAY] ?? false;
        $running
            ? $this->t->states->set(E::REFUGE_TROP_PLEIN, 'state_2', false, 'Trop-plein du refuge - niveau normal, pompe du refuge rallumée')
            : $this->t->states->set(E::REFUGE_TROP_PLEIN, 'state_5', true, 'Trop-plein du refuge - ERREUR - niveau redescendu, pompe du refuge toujours coupée : vérifier l\'écoulement puis la rallumer (prise n° 4)');
    }
}
