<?php

namespace App\Service;

use App\Domain\Equipment;
use App\Gpio\GpioClient;
use App\Repository\StatusRepository;
use App\Gpio\GpioException;

/** Pilotage des relais via le service GPIO (l'état réel est celui que le service maintient). */
final class Relay
{
    public function __construct(private readonly GpioClient $gpio, private readonly ?StatusRepository $status = null)
    {
    }

    public function on(string $relay): void
    {
        $this->switch($relay, 'on');
    }

    public function off(string $relay): void
    {
        $this->switch($relay, 'off');
    }

    /** Coupe sans lever d'exception (chemins d'erreur : on coupe d'abord, on signale ensuite). */
    public function tryOff(string $relay): bool
    {
        try {
            $this->off($relay);

            return true;
        } catch (\Throwable) {
            return false;
        }
    }

    /** @throws GpioException */
    public function switch(string $relay, string $action): void
    {
        if (!isset(Equipment::RELAYS[$relay]) || !in_array($action, ['on', 'off'], true)) {
            throw new \InvalidArgumentException(sprintf('Relais inconnu : %s/%s', $relay, $action));
        }
        $this->gpio->setRelay($relay, $action === 'on');
    }

    /**
     * Prises dans l'ordre, avec leur état (null = inconnu, service GPIO injoignable).
     * Prise commandée par un interrupteur (Equipment::RELAYS « switch », ex. écumeur) : on = interrupteur (« en marche »),
     * running = état réel du relais (le cron peut la couper : godet plein, pause).
     * text = état affiché (Allumée / Éteinte / Inconnu ; En marche / Arrêté pour une prise commandée par un interrupteur).
     * @return list<array{name: string, label: string, icon: string, auto: ?string, dc12v: bool, on: ?bool, switch: ?string, running: ?bool, text: string}>
     */
    public function sockets(): array
    {
        $states = $this->states();
        $sockets = [];
        foreach (Equipment::RELAYS as $name => $relay) {
            if (($relay['dashboard'] ?? true) === false) {
                continue; // pompes doseuses : pilotées depuis leur page
            }
            $running = $states[$name] ?? null;
            $switch = $relay['switch'] ?? null;
            $on = $switch !== null && $this->status ? $this->status->isEnabled($switch) : $running;
            $sockets[] = [
                'name' => $name,
                'label' => $relay['label'],
                'icon' => $relay['icon'],
                'auto' => $relay['auto'] ?? null,
                'dc12v' => !empty($relay['dc12v']),
                'on' => $on,
                'switch' => $switch,
                'running' => $running,
                'text' => match (true) {
                    $switch !== null => !$on ? 'Arrêté' : ($running === false ? 'En marche · prise coupée' : 'En marche'),
                    $on === null => 'Inconnu',
                    default => $on ? 'Allumée' : 'Éteinte',
                },
            ];
        }

        return $sockets;
    }

    /** @return array<string, bool>|null état de chaque relais, null si le service GPIO est injoignable */
    public function states(): ?array
    {
        try {
            return $this->gpio->relays();
        } catch (GpioException) {
            return null;
        }
    }
}
