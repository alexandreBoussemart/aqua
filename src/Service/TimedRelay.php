<?php

namespace App\Service;

/**
 * Fait tourner un appareil (relais avec watchdog côté service GPIO) pendant une durée donnée : commande « on »
 * renouvelée toutes les 0,5 s, relais coupé quoi qu'il arrive. Filtre à rouleau, pompes doseuses.
 */
class TimedRelay
{
    /** @var \Closure(float): void */
    private readonly \Closure $sleep;

    public function __construct(private readonly Relay $relay, ?\Closure $sleep = null)
    {
        $this->sleep = $sleep ?? static fn(float $seconds) => usleep((int)($seconds * 1_000_000));
    }

    /** @throws \App\Gpio\GpioException */
    public function run(string $relay, float $seconds): void
    {
        try {
            for ($elapsed = 0.0; $elapsed < $seconds; $elapsed += 0.5) {
                $this->relay->on($relay);
                ($this->sleep)(min(0.5, $seconds - $elapsed));
            }
        } finally {
            $this->relay->tryOff($relay);
        }
    }
}
