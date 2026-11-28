<?php

namespace App\Command\Cron;

use App\Domain\Equipment as E;
use App\Gpio\GpioClient;
use App\Service\Urgency;
use Symfony\Component\Console\Attribute\AsCommand;
use Symfony\Component\Console\Command\Command;
use Symfony\Component\Console\Input\InputInterface;
use Symfony\Component\Console\Output\OutputInterface;

/** LED d'urgence : allumée tant qu'un équipement est en erreur ou que la To Do list n'est pas vide (réévaluée toutes les 10 s). */
#[AsCommand('app:cron:led-urgence', "LED d'urgence : allumée si une erreur est active ou si la To Do list n'est pas vide")]
final class LedUrgenceCommand extends Command
{
    public function __construct(private readonly CronTools $t, private readonly GpioClient $gpio, private readonly Urgency $urgency)
    {
        parent::__construct();
    }

    protected function execute(InputInterface $input, OutputInterface $output): int
    {
        try {
            $this->t->untilEndOfMinute(fn() => $this->tick(), 10, 10);
        } catch (\Throwable $e) {
            $output->writeln('<error>' . $e->getMessage() . '</error>');

            return Command::FAILURE;
        }

        return Command::SUCCESS;
    }

    /** Un passage : allume ou éteint la LED si nécessaire (journalisé à chaque changement). */
    public function tick(): void
    {
        $reasons = $this->t->allDisabled() || !$this->t->status->isEnabled(E::LED_URGENCE) ? [] : $this->urgency->reasons();
        $lit = $reasons !== [];
        if (($this->gpio->relays()[E::LED_URGENCE] ?? null) === $lit) {
            return;
        }
        $this->gpio->setRelay(E::LED_URGENCE, $lit);
        $this->t->logs->log($lit
            ? sprintf("LED d'urgence allumée : %s%s", $reasons[0], count($reasons) > 1 ? sprintf(' (+%d)', count($reasons) - 1) : '')
            : "LED d'urgence éteinte");
    }
}
