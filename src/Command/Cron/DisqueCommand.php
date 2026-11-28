<?php

namespace App\Command\Cron;

use App\Domain\Equipment as E;
use Symfony\Component\Console\Attribute\AsCommand;
use Symfony\Component\Console\Command\Command;
use Symfony\Component\Console\Input\InputInterface;
use Symfony\Component\Console\Output\OutputInterface;

/**
 * Espace disque de la carte SD (partition de l'appli) : état « disque », erreur à partir de LIMIT % (une carte pleine bloque
 * la base, donc toute la surveillance). state_1 = presque plein (mail, iPhone, LED, To Do), state_2 = OK. Chaque heure.
 */
#[AsCommand('app:cron:disque', "Alerte si la carte SD du Pi est remplie à 85 % ou plus")]
final class DisqueCommand extends Command
{
    public const LIMIT = 85;

    /** @var \Closure(): array{0: float, 1: float} espace [total, libre] en octets */
    private \Closure $space;

    public function __construct(private readonly CronTools $t, string $projectDir, ?\Closure $space = null)
    {
        parent::__construct();
        $this->space = $space ?? static fn(): array => [(float)@disk_total_space($projectDir), (float)@disk_free_space($projectDir)];
    }

    protected function execute(InputInterface $input, OutputInterface $output): int
    {
        try {
            $output->writeln($this->tick());
        } catch (\Throwable $e) {
            $this->t->reportError('disque', $e);

            return Command::FAILURE;
        }

        return Command::SUCCESS;
    }

    /** @return string message enregistré */
    public function tick(): string
    {
        [$total, $free] = ($this->space)();
        if ($total <= 0) {
            throw new \RuntimeException('Espace disque illisible');
        }
        $percent = (int)round(100 * ($total - $free) / $total);
        $freeText = number_format($free / 1e9, 1, ',', ' ') . ' Go libres';
        if ($percent >= self::LIMIT) {
            $message = sprintf('Espace disque - ERREUR - carte SD remplie à %d %% (%s) : vider var/backup, les journaux Docker, les vieilles images (docker image prune)', $percent, $freeText);
            $this->t->states->set(E::DISQUE, 'state_1', true, $message);
        } else {
            $message = sprintf('Espace disque - OK (%d %%, %s)', $percent, $freeText);
            $this->t->states->set(E::DISQUE, 'state_2', false, $message);
        }

        return $message;
    }
}
