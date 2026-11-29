<?php

namespace App\Command\Cron;

use App\Domain\Equipment as E;
use App\Service\PiHealth;
use Symfony\Component\Console\Attribute\AsCommand;
use Symfony\Component\Console\Command\Command;
use Symfony\Component\Console\Input\InputInterface;
use Symfony\Component\Console\Output\OutputInterface;

/**
 * Chaque minute, lecture toutes les 2 s (une sous-tension peut ne durer qu'un instant, au démarrage d'une pompe) :
 * santé du Pi (Service/PiHealth). La dernière sous-tension vue est gardée dans var/state/sante-pi.json et l'alerte
 * reste levée RECENT_HOURS heures. État « sante_pi » : state_1 sous-tension, state_3 surchauffe, state_2 OK,
 * state_4 non disponible (pas un Raspberry Pi, sans erreur).
 */
#[AsCommand('app:cron:sante-pi', 'Alerte si le Raspberry Pi manque de tension (alimentation trop faible) ou chauffe trop')]
final class SantePiCommand extends Command
{
    public const RECENT_HOURS = 24;

    /** @var \Closure(): int */
    private \Closure $clock;
    /** dernière sous-tension (timestamp) quand aucun fichier n'est configuré (tests) */
    private ?int $lastUndervoltage = null;

    public function __construct(
        private readonly CronTools $t,
        private readonly PiHealth $health,
        #[\Symfony\Component\DependencyInjection\Attribute\Autowire('%kernel.project_dir%/var/state/sante-pi.json')]
        private readonly string $stateFile = '',
        ?\Closure $clock = null,
    ) {
        parent::__construct();
        $this->clock = $clock ?? time(...);
    }

    protected function execute(InputInterface $input, OutputInterface $output): int
    {
        try {
            $message = '';
            $this->t->untilEndOfMinute(function () use (&$message) {
                $message = $this->tick();
            }, 28, 2);
            $output->writeln($message);
        } catch (\Throwable $e) {
            $this->t->reportError('sante-pi', $e);

            return Command::FAILURE;
        }

        return Command::SUCCESS;
    }

    public function tick(): string
    {
        $h = $this->health->read();
        $now = ($this->clock)();
        if ($h['undervoltage']) {
            $this->setLast($now);
        }
        $last = $this->getLast();
        $recent = $last !== null && $now - $last < self::RECENT_HOURS * 3600;
        $cpu = $h['cpu'] === null ? '' : sprintf(', CPU %s °C', number_format($h['cpu'], 1, ',', ''));
        [$value, $error, $message] = match (true) {
            $h['undervoltage'] || $recent => ['state_1', true, 'Santé du Pi - ERREUR - sous-tension ' . ($h['undervoltage_now'] ? 'en ce moment' : 'détectée le ' . date('d/m/Y à H:i', (int)$last))
                . " : alimentation trop faible ou câble trop fin (plantages, carte SD abîmée), utiliser l'alimentation officielle 5,1 V 3 A" . $cpu],
            $h['overheating'] => ['state_3', true, 'Santé du Pi - ERREUR - surchauffe ' . ($h['overheating_now'] ? 'en ce moment' : 'depuis le démarrage')
                . ' (processeur bridé) : aérer le boîtier, radiateur ou ventilateur' . $cpu],
            !$h['available'] => ['state_4', false, 'Santé du Pi - non disponible (pas un Raspberry Pi)' . $cpu],
            default => ['state_2', false, 'Santé du Pi - OK (alimentation et température normales' . $cpu . ')'],
        };
        $this->t->states->set(E::SANTE_PI, $value, $error, $message);

        return $message;
    }

    /** Dernière sous-tension vue (timestamp), pour la page Monitoring. */
    public function lastUndervoltage(): ?int
    {
        return $this->getLast();
    }

    private function getLast(): ?int
    {
        if ($this->stateFile === '') {
            return $this->lastUndervoltage;
        }
        $data = is_file($this->stateFile) ? json_decode((string)@file_get_contents($this->stateFile), true) : null;

        return is_array($data) && isset($data['last_undervoltage']) ? (int)$data['last_undervoltage'] : null;
    }

    private function setLast(int $timestamp): void
    {
        if ($this->stateFile === '') {
            $this->lastUndervoltage = $timestamp;

            return;
        }
        if (!is_dir(dirname($this->stateFile))) {
            @mkdir(dirname($this->stateFile), 0775, true);
        }
        file_put_contents($this->stateFile, json_encode(['last_undervoltage' => $timestamp]));
    }
}
