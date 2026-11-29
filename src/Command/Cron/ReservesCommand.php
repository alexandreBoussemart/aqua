<?php

namespace App\Command\Cron;

use App\Domain\Equipment as E;
use App\Service\Reserves;
use Symfony\Component\Console\Attribute\AsCommand;
use Symfony\Component\Console\Command\Command;
use Symfony\Component\Console\Input\InputInterface;
use Symfony\Component\Console\Output\OutputInterface;

/**
 * Chaque heure (à :12) : bidons des pompes doseuses et rouleau du filtre bientôt vides (Service/Reserves).
 * États « bidons » et « rouleau » : state_1 = bientôt vide (mail, iPhone, To Do), state_2 = OK ou non suivi.
 */
#[AsCommand('app:cron:reserves', 'Alerte si un bidon des pompes doseuses ou le rouleau du filtre est bientôt vide')]
final class ReservesCommand extends Command
{
    public function __construct(private readonly CronTools $t, private readonly Reserves $reserves)
    {
        parent::__construct();
    }

    protected function execute(InputInterface $input, OutputInterface $output): int
    {
        try {
            foreach ($this->tick(new \DateTimeImmutable()) as $message) {
                $output->writeln($message);
            }
        } catch (\Throwable $e) {
            $this->t->reportError('reserves', $e);

            return Command::FAILURE;
        }

        return Command::SUCCESS;
    }

    /** @return list<string> messages des deux états */
    public function tick(\DateTimeImmutable $now): array
    {
        $low = [];
        $tracked = 0;
        foreach ($this->reserves->bottles($now) as $b) {
            $tracked += (int)$b['tracked'];
            if ($b['low']) {
                $low[] = sprintf('%s : %s ml restants%s', $b['name'], number_format((float)$b['remaining'], 0, ',', ' '),
                    $b['days'] !== null ? ' (environ ' . Reserves::days($b['days']) . ')' : '');
            }
        }
        if ($low !== []) {
            $bottles = 'Bidons des pompes doseuses - ERREUR - bientôt vide : ' . implode(' ; ', $low);
            $this->t->states->set(E::BIDONS, 'state_1', true, $bottles);
        } else {
            $bottles = 'Bidons des pompes doseuses - OK' . ($tracked === 0 ? ' (niveau non suivi)' : '');
            $this->t->states->set(E::BIDONS, 'state_2', false, $bottles);
        }

        $r = $this->reserves->roll($now);
        if ($r['low']) {
            $roll = sprintf('Rouleau du filtre - ERREUR - bientôt fini : environ %s m de papier (%d avances)%s', number_format((float)$r['remaining_m'], 1, ',', ''),
                (int)$r['remaining_advances'], $r['days'] !== null ? ', ' . Reserves::days($r['days']) : '');
            $this->t->states->set(E::ROULEAU, 'state_1', true, $roll);
        } else {
            $roll = 'Rouleau du filtre - OK' . ($r['remaining_m'] === null ? ' (non suivi)' : sprintf(' (%s m restants)', number_format($r['remaining_m'], 1, ',', '')));
            $this->t->states->set(E::ROULEAU, 'state_2', false, $roll);
        }

        return [$bottles, $roll];
    }
}
