<?php

namespace App\Controller;

use App\Domain\Equipment as E;
use App\Domain\GpioWiring;
use App\Domain\Levels;
use App\Gpio\GpioClient;
use App\Gpio\GpioException;
use App\Repository\ConfigRepository;
use App\Repository\LogRepository;
use App\Repository\SensorConfigRepository;
use App\Repository\StateRepository;
use App\Repository\StatusRepository;
use App\Service\FilterRoller;
use Symfony\Bundle\FrameworkBundle\Controller\AbstractController;
use Symfony\Component\DependencyInjection\Attribute\Autowire;
use Symfony\Component\HttpFoundation\Request;
use Symfony\Component\HttpFoundation\Response;
use Symfony\Component\Routing\Attribute\Route;

/** Page Filtre à rouleau : état, modèle 3D, réglages, schéma de branchement et historique des avances. */
#[Route('/filtre-rouleau')]
final class FiltreRouleauController extends AbstractController
{
    private const SENSOR = 'filtre_rouleau';

    #[Route('', name: 'filtre_rouleau', methods: ['GET'])]
    public function index(
        GpioClient $gpio,
        FilterRoller $roller,
        StateRepository $states,
        StatusRepository $status,
        SensorConfigRepository $sensorConfig,
        #[Autowire('%kernel.project_dir%')] string $projectDir,
    ): Response {
        $config = json_decode((string)file_get_contents($projectDir . '/config/gpio.json'), true, flags: JSON_THROW_ON_ERROR);
        $inverted = !empty($sensorConfig->inversions()[self::SENSOR]);
        $sensor = Levels::SENSORS[self::SENSOR];
        try {
            $raw = (int)$gpio->read([self::SENSOR])[self::SENSOR];
            $motorOn = $gpio->relays()[FilterRoller::MOTOR] ?? null;
        } catch (GpioException) {
            $raw = $motorOn = null;
        }
        $alertRaw = $inverted ? 1 - $sensor['alert_raw'] : $sensor['alert_raw'];
        [$min, $max] = ConfigRepository::BOUNDS[FilterRoller::DURATION];
        $sensorBcm = $config['inputs'][self::SENSOR];
        $motorRelay = $config['relays'][FilterRoller::MOTOR];

        return $this->render('filtre_rouleau/index.html.twig', [
            'state' => $states->find(E::FILTRE_ROULEAU),
            'level_high' => $raw === null ? null : $raw === $alertRaw,
            'raw' => $raw,
            'motor_on' => $motorOn,
            'enabled' => $status->isEnabled(E::FILTRE_ROULEAU),
            'duration' => $roller->duration(),
            'bounds' => [$min, $max],
            'inverted' => $inverted,
            'sens' => [
                // sens par défaut (Levels::SENSORS) : contact fermé = niveau trop haut
                'normal' => 'Contact fermé = niveau trop haut (par défaut)',
                'inverse' => 'Contact ouvert = niveau trop haut (inversé)',
            ],
            'count_day' => $roller->countSince(new \DateTimeImmutable('-24 hours')),
            'count_week' => $roller->countSince(new \DateTimeImmutable('-7 days')),
            'history' => $roller->history(12),
            'wiring' => [
                'sensor_bcm' => $sensorBcm,
                'sensor_pin' => GpioWiring::physicalPin($sensorBcm),
                'motor_n' => $motorRelay['n'],
                'motor_bcm' => $motorRelay['pin'],
                'motor_pin' => GpioWiring::physicalPin($motorRelay['pin']),
                'watchdog' => $motorRelay['watchdog'] ?? null,
            ],
            'max_advances' => \App\Command\Cron\FiltreRouleauCommand::MAX_ADVANCES,
            'settle_seconds' => \App\Command\Cron\FiltreRouleauCommand::SETTLE_SECONDS,
        ]);
    }

    #[Route('/reglages', name: 'filtre_rouleau_save', methods: ['POST'])]
    public function save(Request $request, ConfigRepository $config, StatusRepository $status, SensorConfigRepository $sensorConfig, LogRepository $logs): Response
    {
        [$min, $max] = ConfigRepository::BOUNDS[FilterRoller::DURATION];
        $duration = trim((string)$request->request->get('duree'));
        if (!preg_match('/^\d+$/', $duration) || (int)$duration < $min || (int)$duration > $max) {
            $this->addFlash('error', sprintf("Durée d'avance : nombre entier de %d à %d secondes (« %s »).", $min, $max, $duration));

            return $this->redirectToRoute('filtre_rouleau');
        }
        $config->set(FilterRoller::DURATION, $duration);
        $status->set(E::FILTRE_ROULEAU, $request->request->has('auto'));
        $inverted = $request->request->get('sens') === 'inverse';
        if ($request->request->has('sens') && $inverted !== !empty($sensorConfig->inversions()[self::SENSOR])) {
            $sensorConfig->setInverted(self::SENSOR, $inverted);
            $logs->log(sprintf('Capteur %s : sens %s', self::SENSOR, $inverted ? 'inversé' : 'par défaut'));
        }
        $this->addFlash('success', 'Réglages du filtre à rouleau enregistrés.');

        return $this->redirectToRoute('filtre_rouleau');
    }

    #[Route('/avance', name: 'filtre_rouleau_advance', methods: ['POST'])]
    public function advance(FilterRoller $roller): Response
    {
        try {
            $this->addFlash('success', sprintf('Papier avancé (%d s).', $roller->advanceManually()));
        } catch (GpioException $e) {
            $this->addFlash('error', 'Avance impossible : ' . $e->getMessage());
        }

        return $this->redirectToRoute('filtre_rouleau');
    }
}
