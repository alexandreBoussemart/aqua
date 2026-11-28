<?php

namespace App\Service;

use App\Repository\MeasureRepository;
use App\Repository\StateRepository;

/**
 * État de l'aquarium : équipements en erreur (états suivis par les alertes) et tâches de la To Do list.
 * LED d'urgence virtuelle de la barre du haut, et phrase lue par Home Assistant / Google Home (« état aquarium »).
 */
class Urgency
{
    /** tâches lues au plus (les suivantes sont résumées « et N autres ») */
    private const SPOKEN_TASKS = 5;

    public function __construct(
        private readonly StateRepository $states,
        private readonly Reminders $reminders,
        private readonly MeasureRepository $measures,
    ) {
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

    /**
     * État complet pour Home Assistant : niveau, listes, température de l'eau et phrase à lire.
     * @return array<string, mixed>
     */
    public function report(): array
    {
        $status = $this->status();
        $last = $this->measures->last(MeasureRepository::WATER_TEMPERATURE);
        $temperature = $last ? round((float)$last['value'], 1) : null;

        return $status + [
            'temperature' => $temperature,
            'speech' => self::speech($status['errors'], $status['tasks'], $temperature),
            'updated_at' => date('c'),
        ];
    }

    /**
     * Phrase à lire à voix haute.
     * @param list<string> $errors
     * @param list<string> $tasks
     */
    public static function speech(array $errors, array $tasks, ?float $temperature): string
    {
        $parts = [];
        if ($temperature !== null) {
            $parts[] = sprintf('Eau à %s degrés.', str_replace('.', ',', (string)$temperature));
        }
        if (!$errors && !$tasks) {
            $parts[] = 'Tout va bien, rien à faire.';

            return implode(' ', $parts);
        }
        if ($errors) {
            $parts[] = sprintf('Attention, %d problème%s : %s.', count($errors), count($errors) > 1 ? 's' : '', implode(' ; ', array_map(self::spoken(...), $errors)));
        } else {
            $parts[] = 'Aucun problème.';
        }
        if ($tasks) {
            $spoken = array_map(self::spoken(...), array_slice($tasks, 0, self::SPOKEN_TASKS));
            $more = count($tasks) - count($spoken);
            $parts[] = sprintf(
                '%d chose%s à faire : %s%s.',
                count($tasks),
                count($tasks) > 1 ? 's' : '',
                implode(' ; ', $spoken),
                $more > 0 ? sprintf(', et %d autre%s', $more, $more > 1 ? 's' : '') : ''
            );
        } else {
            $parts[] = 'Rien à faire.';
        }

        return implode(' ', $parts);
    }

    /**
     * « Cuve eau osmosée - ERREUR - niveau bas, cuve à remplir » → « cuve eau osmosée : niveau bas, cuve à remplir » ;
     * une erreur GPIO est résumée (le détail technique est illisible à l'oral).
     */
    private static function spoken(string $message): string
    {
        if (preg_match('/^(.*?)\s+-\s+ERREUR GPIO\s+-/u', $message, $m)) {
            $message = $m[1] . ' - ERREUR - erreur de communication avec les capteurs';
        }
        $text = (string)preg_replace('/\s+-\s+ERREUR\s+-\s+/u', ' : ', $message);
        $text = trim(str_replace(' - ', ', ', $text), " !.\t");

        return mb_strtolower(mb_substr($text, 0, 1)) . mb_substr($text, 1);
    }
}
