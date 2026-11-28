<?php

namespace App\Service;

use App\Repository\StateRepository;

/**
 * « LED d'urgence » virtuelle de la barre du haut : équipements en erreur (états suivis par les alertes)
 * et tâches de la To Do list (capteurs + entretiens en retard).
 */
class Urgency
{
    public function __construct(private readonly StateRepository $states, private readonly Reminders $reminders)
    {
    }

    /**
     * @return array{level: string, errors: list<string>, tasks: list<string>} level : error (rouge), task (orange) ou ok (vert)
     */
    public function status(): array
    {
        $errors = array_map(static fn(array $e) => $e['message'], $this->states->activeErrors());
        $tasks = array_values($this->reminders->todo());

        return ['level' => $errors ? 'error' : ($tasks ? 'task' : 'ok'), 'errors' => $errors, 'tasks' => $tasks];
    }
}
