<?php

namespace App\Command\Cron;

use App\Domain\Equipment as E;
use App\Service\PiHealth;
use Symfony\Component\Console\Attribute\AsCommand;
use Symfony\Component\Console\Command\Command;
use Symfony\Component\Console\Input\InputInterface;
use Symfony\Component\Console\Output\OutputInterface;

/**
 * Toutes les 5 min : santé du Pi (Service/PiHealth). État « sante_pi » : state_1 sous-tension (depuis le démarrage :
 * le drapeau reste levé jusqu'au redémarrage), state_3 surchauffe, state_2 OK, state_4 drapeaux illisibles (pas un Pi).
 */
#[AsCommand('app:cron:sante-pi', 'Alerte si le Raspberry Pi manque de tension (alimentation trop faible) ou chauffe trop')]
final class SantePiCommand extends Command
{
    public function __construct(private readonly CronTools $t, private readonly PiHealth $health)
    {
        parent::__construct();
    }

    protected function execute(InputInterface $input, OutputInterface $output): int
    {
        try {
            $output->writeln($this->tick());
        } catch (\Throwable $e) {
            $this->t->reportError('sante-pi', $e);

            return Command::FAILURE;
        }

        return Command::SUCCESS;
    }

    public function tick(): string
    {
        $h = $this->health->read();
        $cpu = $h['cpu'] === null ? '' : sprintf(', CPU %s °C', number_format($h['cpu'], 1, ',', ''));
        [$value, $error, $message] = match (true) {
            $h['undervoltage'] => ['state_1', true, 'Santé du Pi - ERREUR - sous-tension ' . ($h['undervoltage_now'] ? 'en ce moment' : 'depuis le démarrage')
                . " : alimentation trop faible ou câble trop fin (plantages, carte SD abîmée), utiliser l'alimentation officielle 5,1 V 3 A" . $cpu],
            $h['overheating'] => ['state_3', true, 'Santé du Pi - ERREUR - surchauffe ' . ($h['overheating_now'] ? 'en ce moment' : 'depuis le démarrage')
                . ' (processeur bridé) : aérer le boîtier, radiateur ou ventilateur' . $cpu],
            !$h['available'] => ['state_4', false, 'Santé du Pi - non disponible (drapeaux du firmware illisibles : pas un Raspberry Pi)' . $cpu],
            default => ['state_2', false, 'Santé du Pi - OK (alimentation et température normales' . $cpu . ')'],
        };
        $this->t->states->set(E::SANTE_PI, $value, $error, $message);

        return $message;
    }
}
