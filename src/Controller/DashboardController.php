<?php

namespace App\Controller;

use App\Domain\Equipment as E;
use App\Mail\AlertMailer;
use App\Repository\MeasureRepository;
use App\Repository\StateRepository;
use App\Repository\StatusRepository;
use App\Repository\TimerRepository;
use App\Service\Charts;
use App\Service\Dates;
use App\Service\Feeding;
use App\Service\Relay;
use App\Service\Reminders;
use Symfony\Bundle\FrameworkBundle\Controller\AbstractController;
use Symfony\Component\HttpFoundation\Response;
use Symfony\Component\Routing\Attribute\Route;

final class DashboardController extends AbstractController
{
    /** états bailling en erreur pour chacun des 3 capteurs */
    private const BAILLING_ERRORS = [
        1 => ['state_1', 'state_2', 'state_3', 'state_5', 'state_9', 'state_10'],
        2 => ['state_2', 'state_4', 'state_5', 'state_6', 'state_9', 'state_10'],
        3 => ['state_3', 'state_4', 'state_5', 'state_7', 'state_9', 'state_10'],
    ];

    /** équipements arrêtables depuis les Actions rapides => rappel affiché sur la tuile quand ils sont arrêtés */
    private const STOP_SWITCHES = [
        E::OSMOLATEUR => '« Activer l\'osmolateur » désactivé',
        E::ECUMEUR => 'arrêté depuis sa prise (n° 6)',
    ];

    private const ICONS = [
        E::OSMOLATEUR => 'fa-tint',
        E::ECUMEUR => 'fa-filter',
        E::TEMPERATURE => 'fa-thermometer-half',
        E::CUVE_OSMOSE => 'fa-database',
        E::FILTRE_ROULEAU => 'fa-film',
        E::FUITE => 'fa-umbrella',
        E::REFUGE_TROP_PLEIN => 'fa-leaf',
        E::DOSAGE => 'fa-eyedropper',
        E::NOURRISSAGE => 'fa-cutlery',
    ];

    #[Route('/', name: 'dashboard', methods: ['GET'])]
    public function index(
        Reminders $reminders,
        StatusRepository $status,
        TimerRepository $timers,
        StateRepository $states,
        MeasureRepository $measures,
        AlertMailer $alerts,
        Charts $charts,
        Relay $relay,
        Feeding $feeding,
        \App\Repository\FeedingRepository $feedingRepository,
        \App\Service\Pauses $pauses,
    ): Response {
        $equipments = [];
        foreach ($states->findByPaths([E::OSMOLATEUR, E::ECUMEUR, E::TEMPERATURE, E::CUVE_OSMOSE, E::FILTRE_ROULEAU, E::FUITE, E::REFUGE_TROP_PLEIN, E::DOSAGE, E::NOURRISSAGE]) as $state) {
            // arrêt volontaire (interrupteur d'activation coupé) : état exclu des alertes, affiché « arrêté » et non en erreur
            $stopped = $state['error'] && $state['exclude_check'] && isset(self::STOP_SWITCHES[$state['path']]);
            // pause minutée (bouton Pause écumeur / osmolateur ou changement d'eau) : affichée en orange tant qu'elle court ;
            // pause levée ou échue mais état pas encore relu par le cron (≤ 1 min) : « REPRISE », plus en orange
            $until = $state['value'] === 'state_97' && isset(E::PAUSABLE[$state['path']]) ? $timers->get($state['path']) : null;
            $paused = $state['value'] === 'state_97' && ($until !== null || !isset(E::PAUSABLE[$state['path']]));
            $resuming = $state['value'] === 'state_97' && !$paused;
            $equipments[] = $state + [
                'icon' => self::ICONS[$state['path']] ?? 'fa-power-off',
                'stopped' => $stopped,
                'paused' => $paused,
                'resuming' => $resuming,
                'detail' => match (true) {
                    $stopped => self::STOP_SWITCHES[$state['path']],
                    $paused => $until ? "jusqu'à " . $until->format('H:i') : '',
                    $resuming => 'pause terminée, relecture du capteur',
                    $state['path'] === E::TEMPERATURE && !$state['error'] => $alerts->lastValue(MeasureRepository::WATER_TEMPERATURE, ' °C'),
                    default => self::lastPart($state['message']),
                },
            ];
        }

        $bailling = $states->find(E::BAILLING);
        $baillingTiles = [];
        foreach (self::BAILLING_ERRORS as $n => $errorStates) {
            $baillingTiles[] = [
                'label' => 'Niveau bailling ' . $n,
                'error' => $bailling && in_array($bailling['value'], $errorStates, true),
                'detail' => $bailling && $bailling['value'] === 'state_99' ? self::lastPart($bailling['message']) : '',
                'date' => $bailling['created_at'] ?? null,
            ];
        }

        $timersByType = [];
        $waterChange = [];   // bulle du bouton « Changement d'eau » : ce qu'il met en pause et combien de temps
        $now = new \DateTimeImmutable();
        foreach (E::PAUSABLE as $type => $label) {
            $timersByType[$type] = $timers->get($type);
            $waterChange[] = ['label' => $label, 'effect' => E::PAUSE_EFFECTS[$type], 'minutes' => $pauses->minutes($type, $now)];
        }

        $lastChange = $measures->last(MeasureRepository::WATER_CHANGES);

        return $this->render('dashboard/index.html.twig', [
            'overdue' => $reminders->todo(),
            'sockets' => $relay->sockets(),
            'feeding_today' => $feeding->today(new \DateTimeImmutable()),
            'feeding_skipped' => $feeding->isSkippedOn(new \DateTimeImmutable()),
            'feeding_auto' => $status->isEnabled(E::NOURRISSAGE),
            'feeding_pause' => $feedingRepository->pause(),
            'quick_statuses' => $status->findByNames(['on_off_osmolateur']),
            'timers' => $timersByType,
            'water_change_pauses' => $waterChange,
            'progress' => $reminders->progress(),
            'feeding' => E::WEEKLY_FEEDING,
            'today' => date('D'),
            'controles' => $states->controles(),
            'equipments' => $equipments,
            'bailling' => $baillingTiles,
            'charts' => [
                'water' => $charts->waterTemperature(),
                'air' => $charts->airTemperature(),
                'evaporation' => $charts->evaporation(),
            ],
            'last_change' => $lastChange ? $lastChange['value'] . ' litres ' . Dates::ago($lastChange['created_at']) : '',
        ]);
    }

    private static function lastPart(?string $message): string
    {
        $parts = explode('-', (string)$message);

        return trim((string)end($parts));
    }
}
