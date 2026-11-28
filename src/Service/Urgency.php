<?php

namespace App\Service;

use App\Repository\StateRepository;

/**
 * Raisons d'allumer la LED d'urgence : équipements en erreur (états suivis par les mails d'alerte)
 * et tâches de la To Do list (capteurs + entretiens en retard).
 */
class Urgency
{
    public function __construct(private readonly StateRepository $states, private readonly Reminders $reminders)
    {
    }

    /** @return list<string> messages, vide si tout va bien */
    public function reasons(): array
    {
        return [...$this->states->activeErrorMessages(), ...array_values($this->reminders->todo())];
    }
}
