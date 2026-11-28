<?php

namespace App\Service;

use App\Domain\Equipment;
use App\Gpio\GpioClient;
use App\Gpio\GpioException;

/** Pilotage des relais via le service GPIO (l'état réel est celui que le service maintient). */
final class Relay
{
    public function __construct(private readonly GpioClient $gpio)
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
     * Commande manuelle (interface) : refusée pour un relais verrouillé.
     * @throws \DomainException
     * @throws GpioException
     */
    public function switchManually(string $relay, string $action): void
    {
        if (!empty(Equipment::RELAYS[$relay]['locked'])) {
            throw new \DomainException(sprintf('%s : prise verrouillée, non pilotable depuis l\'interface.', Equipment::relayLabel($relay)));
        }
        $this->switch($relay, $action);
    }

    /**
     * Prises dans l'ordre, avec leur état (null = inconnu, service GPIO injoignable).
     * @return list<array{name: string, label: string, icon: string, auto: ?string, locked: bool, on: ?bool}>
     */
    public function sockets(): array
    {
        $states = $this->states();
        $sockets = [];
        foreach (Equipment::RELAYS as $name => $relay) {
            $sockets[] = [
                'name' => $name,
                'label' => $relay['label'],
                'icon' => $relay['icon'],
                'auto' => $relay['auto'] ?? null,
                'locked' => !empty($relay['locked']),
                'on' => $states[$name] ?? null,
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
