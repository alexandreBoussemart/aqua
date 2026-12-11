<?php

namespace App\Service;

/**
 * Marche « tenue » par la page (calibrage Start / Stop des pompes doseuses) : Start allume le relais, la page le
 * confirme chaque seconde (le watchdog de 3 s du service GPIO coupe le relais si la page se ferme), Stop le coupe et
 * rend la durée de marche mesurée côté serveur. État dans var/state/marche-<relais>.json.
 */
class HeldRun
{
    /** confirmation manquée au-delà : marche perdue (le watchdog a coupé le relais) */
    public const LOST_SECONDS = 2.5;
    /** watchdog des relais concernés (config/gpio.json) */
    private const WATCHDOG_SECONDS = 3.0;

    public function __construct(private readonly Relay $relay, private readonly string $varDir)
    {
    }

    /** @throws \App\Gpio\GpioException */
    public function start(string $relay, float $maxSeconds, ?float $now = null): void
    {
        $now ??= microtime(true);
        $this->write($relay, ['started' => $now, 'last' => $now, 'max' => $maxSeconds]);
        try {
            $this->relay->on($relay);
        } catch (\Throwable $e) {
            @unlink($this->file($relay));
            throw $e;
        }
    }

    /**
     * Confirmation de la page : relais maintenu jusqu'à la durée maximale, puis arrêté.
     * @return array{running: bool, seconds: float, error: ?string}
     */
    public function keep(string $relay, ?float $now = null): array
    {
        $now ??= microtime(true);
        $run = $this->read($relay);
        if ($run === null) {
            return ['running' => false, 'seconds' => 0.0, 'error' => 'Aucune marche en cours.'];
        }
        if ($now - $run['started'] >= $run['max'] || $now - $run['last'] >= self::LOST_SECONDS) {
            return ['running' => false] + $this->stop($relay, $now);
        }
        $this->relay->on($relay);
        $this->write($relay, ['last' => $now] + $run);

        return ['running' => true, 'seconds' => round($now - $run['started'], 1), 'error' => null];
    }

    /**
     * Stop : relais coupé, durée rendue (au dixième). Durée maximale atteinte ⇒ arrêt à la durée maximale (erreur :
     * mesure à refaire) ; confirmation perdue ⇒ coupé par le watchdog à une heure inconnue (erreur).
     * @return array{seconds: float, error: ?string}
     */
    public function stop(string $relay, ?float $now = null): array
    {
        $now ??= microtime(true);
        $this->relay->tryOff($relay);
        $run = $this->read($relay);
        @unlink($this->file($relay));
        if ($run === null) {
            return ['seconds' => 0.0, 'error' => 'Aucune marche en cours.'];
        }
        $lost = $now - $run['last'] >= self::LOST_SECONDS;
        $end = min($lost ? $run['last'] + self::WATCHDOG_SECONDS : $now, $run['started'] + $run['max'], $now);
        $seconds = round(max(0.0, $end - $run['started']), 1);
        $error = match (true) {
            $lost => 'Marche interrompue (page fermée ou connexion perdue) : la pompe a été coupée par sécurité, recommencer.',
            $now - $run['started'] >= $run['max'] => sprintf('Durée maximale atteinte (%d s) : la pompe a été arrêtée, recommencer.', $run['max']),
            default => null,
        };

        return ['seconds' => $seconds, 'error' => $error];
    }

    /** Marche en cours (confirmée récemment) sur ce relais. */
    public function running(string $relay, ?float $now = null): bool
    {
        $run = $this->read($relay);

        return $run !== null && ($now ?? microtime(true)) - $run['last'] < self::LOST_SECONDS;
    }

    /** @return array{started: float, last: float, max: float}|null */
    private function read(string $relay): ?array
    {
        $data = is_file($this->file($relay)) ? json_decode((string)@file_get_contents($this->file($relay)), true) : null;

        return is_array($data) && isset($data['started'], $data['last'], $data['max'])
            ? ['started' => (float)$data['started'], 'last' => (float)$data['last'], 'max' => (float)$data['max']]
            : null;
    }

    /** @param array{started: float, last: float, max: float} $data */
    private function write(string $relay, array $data): void
    {
        if (!is_dir(dirname($this->file($relay)))) {
            @mkdir(dirname($this->file($relay)), 0775, true);
        }
        file_put_contents($this->file($relay), json_encode($data));
    }

    private function file(string $relay): string
    {
        return $this->varDir . '/state/marche-' . preg_replace('/[^a-z0-9_]/', '', $relay) . '.json';
    }
}
