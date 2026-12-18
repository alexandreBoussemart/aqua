<?php

namespace App\Command\Cron;

use App\Service\Backup;
use Symfony\Component\Console\Attribute\AsCommand;
use Symfony\Component\Console\Command\Command;
use Symfony\Component\Console\Input\InputInterface;
use Symfony\Component\Console\Output\OutputInterface;

#[AsCommand('app:cron:dump', 'Sauvegarde de la base et des fichiers de configuration (zip dans var/backup, 30 jours conservés) envoyée par mail')]
final class DumpCommand extends Command
{
    public function __construct(private readonly CronTools $t, private readonly Backup $backup)
    {
        parent::__construct();
    }

    protected function execute(InputInterface $input, OutputInterface $output): int
    {
        try {
            if ($this->t->allDisabled()) {
                return Command::SUCCESS;
            }
            $file = $this->backup->dump();
            $this->t->notifier->send('Backup BDD + configuration', 'Backup BDD + configuration (config.json, pi.env, gpio.json) en pièce jointe', false, $file);
            $output->writeln($file);
        } catch (\Throwable $e) {
            $this->t->reportError('dump', $e);

            return Command::FAILURE;
        }

        return Command::SUCCESS;
    }
}
