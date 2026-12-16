<?php

namespace App\Controller;

use App\Domain\Equipment as E;
use App\Domain\GpioWiring;
use App\Gpio\GpioException;
use App\Repository\FeedingRepository;
use App\Repository\LogRepository;
use App\Repository\StateRepository;
use App\Repository\StatusRepository;
use App\Service\Feeding;
use Symfony\Bundle\FrameworkBundle\Controller\AbstractController;
use Symfony\Component\DependencyInjection\Attribute\Autowire;
use Symfony\Component\HttpFoundation\Request;
use Symfony\Component\HttpFoundation\Response;
use Symfony\Component\Routing\Attribute\Route;

/**
 * Page Nourrissage : les deux nourrisseurs (poissons, coraux) côte à côte, même interface (programmation, câblage,
 * historique), mode nourrissage commun ; désactivation des créneaux du jour depuis l'accueil.
 */
#[Route('/nourrissage')]
final class NourrissageController extends AbstractController
{
    private const MAX_SCHEDULES = 24;

    public function __construct(private readonly FeedingRepository $repository, private readonly Feeding $feeding, private readonly LogRepository $logs)
    {
    }

    #[Route('', name: 'nourrissage', methods: ['GET'])]
    public function index(StatusRepository $status, StateRepository $states, #[Autowire('%kernel.project_dir%')] string $projectDir): Response
    {
        $relays = json_decode((string)file_get_contents($projectDir . '/config/gpio.json'), true, flags: JSON_THROW_ON_ERROR)['relays'];
        $now = new \DateTimeImmutable();
        $feeders = [];
        foreach (Feeding::FEEDERS as $n => $feeder) {
            $relay = $relays[$feeder['relay']];
            $feeders[] = $feeder + [
                'n' => $n,
                'schedules' => $this->repository->schedules($n),
                'portion_seconds' => $this->repository->portionSeconds($n),
                'wiring' => ['n' => $relay['n'], 'bcm' => $relay['pin'], 'pin' => GpioWiring::physicalPin($relay['pin']), 'watchdog' => $relay['watchdog'] ?? null],
            ];
        }

        return $this->render('nourrissage/index.html.twig', [
            'feeders' => $feeders,
            'feeder_names' => array_map(fn(array $f) => $f['label'], Feeding::FEEDERS),
            'pause_minutes' => $this->repository->pauseMinutes(),
            'calm_seconds' => $this->repository->calmSeconds(),
            'pause' => $this->repository->pause(),
            'auto' => $status->isEnabled(E::NOURRISSAGE),
            'state' => $states->find(E::NOURRISSAGE),
            'today' => $this->feeding->today($now),
            'skipped_today' => $this->feeding->isSkippedOn($now),
            'history' => $this->repository->history(60),
            'days' => [1 => 'L', 2 => 'M', 3 => 'M', 4 => 'J', 5 => 'V', 6 => 'S', 7 => 'D'],
            'limits' => ['portions' => Feeding::MAX_PORTIONS, 'seconds' => Feeding::MAX_SECONDS, 'catch_up' => Feeding::CATCH_UP_MINUTES],
        ]);
    }

    #[Route('/auto', name: 'nourrissage_auto', methods: ['POST'])]
    public function auto(Request $request, StatusRepository $status): Response
    {
        $enabled = $request->request->has('auto');
        $status->set(E::NOURRISSAGE, $enabled);
        $this->notify($enabled ? 'Nourrissage automatique activé.' : 'Nourrissage automatique désactivé.');

        return $this->redirectToRoute('nourrissage');
    }

    /** Mode nourrissage (commun aux deux nourrisseurs) : coupure du brassage et attente avant le repas. */
    #[Route('/mode', name: 'nourrissage_settings', methods: ['POST'])]
    public function settings(Request $request): Response
    {
        $pauseMinutes = $request->request->getInt('pause_minutes', -1);
        $calmSeconds = $request->request->getInt('calm_seconds', -1);
        $errors = [];
        if ($pauseMinutes < 0 || $pauseMinutes > 30) {
            $errors[] = 'Coupure du brassage : de 0 (désactivée) à 30 minutes.';
        }
        if ($calmSeconds < 0 || $calmSeconds > Feeding::MAX_CALM_SECONDS) {
            $errors[] = sprintf('Attente avant le repas : de 0 à %d secondes.', Feeding::MAX_CALM_SECONDS);
        }
        if ($errors) {
            array_map(fn(string $e) => $this->addFlash('error', 'Nourrissage : ' . $e), $errors);

            return $this->redirectToRoute('nourrissage');
        }
        $this->repository->setPauseMinutes($pauseMinutes);
        $this->repository->setCalmSeconds($calmSeconds);
        $this->notify(sprintf('Mode nourrissage : brassage coupé %d min, %d s d\'attente avant le repas.', $pauseMinutes, $calmSeconds));

        return $this->redirectToRoute('nourrissage');
    }

    /** Durée d'une portion et créneaux d'un nourrisseur (la liste remplace la précédente). */
    #[Route('/programmation', name: 'nourrissage_schedule', methods: ['POST'])]
    public function schedule(Request $request): Response
    {
        $feeder = $this->feeder($request);
        $name = Feeding::FEEDERS[$feeder]['name'];
        $portion = (float)str_replace(',', '.', (string)$request->request->get('portion_seconds'));
        $errors = [];
        if ($portion < 0.5 || $portion > 30) {
            $errors[] = 'Durée d\'une portion : de 0,5 à 30 secondes.';
        }
        $schedules = [];
        foreach (array_slice((array)$request->request->all('schedules'), 0, self::MAX_SCHEDULES) as $i => $row) {
            if (!is_array($row) || (($row['time'] ?? '') === '')) {
                continue;
            }
            $time = (string)$row['time'];
            $portions = (int)($row['portions'] ?? 0);
            $days = implode('', array_intersect(['1', '2', '3', '4', '5', '6', '7'], array_map('strval', (array)($row['days'] ?? []))));
            if (!preg_match('/^([01]\d|2[0-3]):[0-5]\d$/', $time) || $portions < 1 || $portions > Feeding::MAX_PORTIONS || $days === '') {
                $errors[] = sprintf('Créneau %d : heure (HH:MM), 1 à %d portions et au moins un jour.', (int)$i + 1, Feeding::MAX_PORTIONS);
                continue;
            }
            $schedules[] = ['time' => $time, 'portions' => $portions, 'days' => $days, 'enabled' => !empty($row['enabled'])];
        }
        if ($errors) {
            array_map(fn(string $e) => $this->addFlash('error', $name . ' : ' . $e), $errors);

            return $this->redirectToRoute('nourrissage');
        }
        usort($schedules, fn(array $a, array $b) => strcmp($a['time'], $b['time']));
        $this->repository->setPortionSeconds(round($portion, 1), $feeder);
        $this->repository->replaceSchedules($schedules, $feeder);
        $this->notify(sprintf('%s : %d créneau(x) enregistré(s), portion de %s s.', $name, count($schedules), str_replace('.', ',', (string)round($portion, 1))));

        return $this->redirectToRoute('nourrissage');
    }

    /** Nourrir maintenant (« portions ») ou tester une portion. */
    #[Route('/distribuer', name: 'nourrissage_feed', methods: ['POST'])]
    public function feed(Request $request): Response
    {
        $feeder = $this->feeder($request);
        $kind = $request->request->get('kind') === 'test' ? 'test' : 'manuel';
        $portions = $kind === 'test' ? 1 : $request->request->getInt('portions');
        try {
            $seconds = $this->feeding->feed($portions, $kind, null, $feeder);
            $this->notify(sprintf('%s, %s : %d portion%s distribuée%s (%s s).', Feeding::FEEDERS[$feeder]['name'], $kind === 'test' ? 'test' : 'nourrissage manuel', $portions, $portions > 1 ? 's' : '', $portions > 1 ? 's' : '', str_replace('.', ',', (string)$seconds)));
        } catch (\InvalidArgumentException | GpioException $e) {
            $this->addFlash('error', 'Nourrissage : ' . $e->getMessage());
        }

        return $this->redirect($request->headers->get('referer') ?: $this->generateUrl('nourrissage'));
    }

    /** Mode nourrissage : rallumer tout de suite les pompes de brassage coupées pendant le repas. */
    #[Route('/brassage', name: 'nourrissage_resume', methods: ['POST'])]
    public function resume(Request $request): Response
    {
        try {
            $this->feeding->resumeCirculation(new \DateTimeImmutable(), true);
            $this->notify('Nourrissage : pompes de brassage rallumées.');
        } catch (GpioException $e) {
            $this->addFlash('error', 'Nourrissage : ' . $e->getMessage());
        }

        return $this->redirect($request->headers->get('referer') ?: $this->generateUrl('dashboard'));
    }

    /** Accueil : désactiver (ou réactiver) les créneaux restants de la journée. */
    #[Route('/aujourdhui', name: 'nourrissage_today', methods: ['POST'])]
    public function today(Request $request): Response
    {
        $skip = $request->request->get('action') === 'off';
        $this->repository->setSkipDate($skip ? date('Y-m-d') : null);
        $this->notify($skip ? 'Nourrisseurs automatiques (poissons et coraux) désactivés pour aujourd\'hui (reprise automatique demain).' : 'Nourrisseurs automatiques réactivés pour aujourd\'hui.');

        return $this->redirectToRoute('dashboard', ['_fragment' => 'nourrissage-du-jour']);
    }

    /** Nourrisseur du formulaire (champ « feeder », poissons par défaut). */
    private function feeder(Request $request): int
    {
        $feeder = $request->request->getInt('feeder', Feeding::FISH);

        return isset(Feeding::FEEDERS[$feeder]) ? $feeder : Feeding::FISH;
    }

    private function notify(string $message): void
    {
        $this->addFlash('success', $message);
        $this->logs->log($message);
    }
}
