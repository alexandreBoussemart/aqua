<?php

namespace App\Domain;

/**
 * Calendrier de la semaine de l'accueil, en agenda : une colonne par jour (nom et date), une petite barre jour / nuit
 * de 0 h à 24 h (plage d'éclairage de l'aquarium, repas en points, trait « maintenant » sur aujourd'hui) et la liste
 * des repas dans l'ordre : nourrisseurs des poissons et des coraux (créneaux à la même heure réunis en un repas), autres
 * ajouts du jour (Equipment::WEEKLY_FEEDING : bactéries) donnés au repas de EXTRAS_TIME. Entretien (Reminders::schedule : tests d'eau, changement d'eau, nettoyages)
 * le jour prévu ; en retard ⇒ reporté sur aujourd'hui (« en retard de N j ») jusqu'à ce qu'il soit fait ; ce qui est
 * fait n'est pas affiché. Tests d'eau du même jour regroupés. Aujourd'hui : événements
 * passés grisés, prochain événement mis en avant.
 */
final class WeekCalendar
{
    public const DAYS = ['Mon' => 'Lundi', 'Tue' => 'Mardi', 'Wed' => 'Mercredi', 'Thu' => 'Jeudi', 'Fri' => 'Vendredi', 'Sat' => 'Samedi', 'Sun' => 'Dimanche'];
    /** repères horaires de la frise */
    public const TICKS = [0, 6, 12, 18];
    public const FISH = 'poisson';
    /** rappel remplacé par les créneaux du nourrisseur des coraux quand il en a ce jour-là */
    public const CORAL = 'coraux';
    /** heure des autres nourritures du jour (coraux, bactéries), avec le dernier repas des poissons */
    public const EXTRAS_TIME = '19:30';

    /**
     * @param array<string, array<string, string>> $weekly rappels par jour (Equipment::WEEKLY_FEEDING)
     * @param list<array{id?: int, feeder?: int, time: string, portions: int, days: string, enabled: bool}> $schedules créneaux des nourrisseurs (feeder 1 = poissons, 2 = coraux)
     * @param list<array{feeder?: int, time: string, status: string}> $todayStatuses état des créneaux d'aujourd'hui (Feeding::today)
     * @param list<array{key: string, label: string, short: string, kind: string, last: ?string, due: string}> $maintenance échéances d'entretien
     * @return array{light: array{start: string, end: string, start_pct: float, end_pct: float}, ticks: list<array{label: string, pct: float}>,
     *     days: list<array{key: string, name: string, date: string, today: bool, now_pct: ?float,
     *         feedings: list<array{time: string, pct: float, portions: int, coral_portions: int, status: ?string, fish: bool, coral: bool, extras: array<string, string>}>,
     *         events: list<array{time: string, kind: string, day: bool, past: bool, next: bool, portions: int, coral_portions: int, status: ?string, fish: bool, coral: bool, extras: array<string, string>}>,
     *         tasks: array<string, string>,
     *         maintenance: list<array{kind: string, label: string, state: string, late: int}>}>}
     */
    public static function build(array $weekly, array $schedules, array $todayStatuses, string $lightStart, string $lightEnd, \DateTimeInterface $now, array $maintenance = []): array
    {
        $lightStart = self::validTime($lightStart, '10:00');
        $lightEnd = self::validTime($lightEnd, '22:00');
        $statusByKey = [];
        foreach ($todayStatuses as $t) {
            $statusByKey[($t['feeder'] ?? 1) . '|' . $t['time']] = $t['status'];
        }
        $todayKey = $now->format('D');
        $nowTime = $now->format('H:i');
        $monday = \DateTimeImmutable::createFromInterface($now)->modify('monday this week');
        $days = [];
        $n = 0;
        foreach (self::DAYS as $key => $name) {
            $n++;
            $today = $key === $todayKey;
            $feedings = [];
            foreach ($schedules as $s) {
                if (!$s['enabled'] || !str_contains($s['days'], (string)$n)) {
                    continue;
                }
                $feeder = $s['feeder'] ?? 1;
                $f = $feedings[$s['time']] ?? self::meal($s['time']);
                $status = $today ? ($statusByKey[$feeder . '|' . $s['time']] ?? null) : null;
                if ($feeder === 2) {
                    $f['coral'] = true;
                    $f['coral_portions'] += $s['portions'];
                    $f['status'] ??= $status;
                } else {
                    $f['fish'] = true;
                    $f['portions'] += $s['portions'];
                    $f['status'] = $status ?? $f['status']; // l'état du repas des poissons prime
                }
                $feedings[$s['time']] = $f;
            }
            $tasks = $weekly[$key] ?? [];
            // nourriture des poissons / des coraux : sur la frise, aux heures des nourrisseurs
            if (array_filter($feedings, fn(array $f) => $f['fish'])) {
                unset($tasks[self::FISH]);
            }
            if (array_filter($feedings, fn(array $f) => $f['coral'])) {
                unset($tasks[self::CORAL]);
            }
            // autres ajouts (bactéries, coraux sans nourrisseur ce jour-là) : sur la frise à EXTRAS_TIME
            $extras = array_diff_key($tasks, [self::FISH => true]);
            if ($extras) {
                $feedings[self::EXTRAS_TIME] ??= self::meal(self::EXTRAS_TIME);
                $feedings[self::EXTRAS_TIME]['extras'] = $extras;
                $tasks = array_intersect_key($tasks, [self::FISH => true]);
            }
            ksort($feedings);
            $feedings = array_values($feedings);

            // agenda : les repas dans l'ordre de la journée (l'éclairage est sur la barre jour / nuit)
            $events = [];
            foreach ($feedings as $f) {
                $events[] = ['time' => $f['time'], 'kind' => 'feed', 'portions' => $f['portions'], 'coral_portions' => $f['coral_portions'], 'status' => $f['status'], 'fish' => $f['fish'], 'coral' => $f['coral'], 'extras' => $f['extras']];
            }
            $nextFound = false;
            foreach ($events as &$e) {
                $e['day'] = self::isDay($e['time'], $lightStart, $lightEnd);
                $e['past'] = $today && $e['time'] < $nowTime;
                $e['next'] = $today && !$e['past'] && !$nextFound;
                $nextFound = $nextFound || $e['next'];
            }
            unset($e);
            $days[] = [
                'key' => $key,
                'name' => $name,
                'date' => $monday->modify('+' . ($n - 1) . ' days')->format('d/m'),
                'today' => $today,
                'now_pct' => $today ? self::pct($now->format('H:i')) : null,
                'feedings' => $feedings,
                'events' => $events,
                'tasks' => $tasks,
                'maintenance' => self::maintenance($maintenance, $monday->modify('+' . ($n - 1) . ' days')->format('Y-m-d'), $now->format('Y-m-d')),
            ];
        }

        return [
            'light' => ['start' => $lightStart, 'end' => $lightEnd, 'start_pct' => self::pct($lightStart), 'end_pct' => self::pct($lightEnd)],
            'ticks' => array_map(fn(int $h) => ['label' => $h . ' h', 'pct' => round($h / 24 * 100, 2)], self::TICKS),
            'days' => $days,
        ];
    }

    /** @return array{time: string, pct: float, portions: int, coral_portions: int, status: ?string, fish: bool, coral: bool, extras: array<string, string>} repas vide */
    private static function meal(string $time): array
    {
        return ['time' => $time, 'pct' => self::pct($time), 'portions' => 0, 'coral_portions' => 0, 'status' => null, 'fish' => false, 'coral' => false, 'extras' => []];
    }

    /** Position dans la journée (0 à 100) d'une heure « HH:MM ». */
    public static function pct(string $time): float
    {
        [$h, $m] = array_map('intval', explode(':', $time) + [1 => 0]);

        return round(($h * 60 + $m) / 1440 * 100, 2);
    }

    /**
     * Entretien d'un jour (seulement ce qui reste à faire) : prévu ce jour-là (aujourd'hui ou plus tard : « à faire »),
     * et aujourd'hui tout ce qui est en retard (« en retard », reporté de jour en jour). Tests d'eau regroupés.
     * @param list<array{key: string, label: string, short: string, kind: string, last: ?string, due: string}> $items
     * @return list<array{kind: string, label: string, state: string, late: int}>
     */
    private static function maintenance(array $items, string $date, string $today): array
    {
        $found = [];
        foreach ($items as $i) {
            $state = match (true) {
                $date === $today && $i['due'] < $today => 'retard',
                $date >= $today && $i['due'] === $date && !($i['last'] === $today) => 'a_faire',
                default => null,
            };
            if ($state !== null) {
                $late = $state === 'retard' ? (int)(new \DateTimeImmutable($i['due']))->diff(new \DateTimeImmutable($today))->days : 0;
                $found[] = $i + ['state' => $state, 'late' => $late];
            }
        }
        // tests d'eau de même état regroupés : « Tests d'eau : Ca, Mg, KH »
        $rows = [];
        foreach ($found as $i) {
            $k = $i['kind'] === 'test' ? 'test-' . $i['state'] : $i['key'];
            if (isset($rows[$k])) {
                $rows[$k]['names'][] = $i['short'];
                $rows[$k]['late'] = max($rows[$k]['late'], $i['late']);
            } else {
                $rows[$k] = ['kind' => $i['kind'], 'names' => [$i['short']], 'label' => $i['label'], 'state' => $i['state'], 'late' => $i['late']];
            }
        }
        $order = ['retard' => 0, 'a_faire' => 1];
        usort($rows, fn(array $a, array $b) => $order[$a['state']] <=> $order[$b['state']]);

        return array_map(fn(array $r) => [
            'kind' => $r['kind'],
            'label' => $r['kind'] === 'test' ? (count($r['names']) > 1 ? "Tests d'eau : " : "Test d'eau : ") . implode(', ', $r['names']) : $r['label'],
            'state' => $r['state'],
            'late' => $r['late'],
        ], $rows);
    }

    /** L'heure est dans la plage d'éclairage (qui peut passer minuit). */
    private static function isDay(string $time, string $start, string $end): bool
    {
        return $start <= $end ? $time >= $start && $time < $end : $time >= $start || $time < $end;
    }

    private static function validTime(string $time, string $default): string
    {
        return preg_match('/^([01]\d|2[0-3]):[0-5]\d$/', $time) ? $time : $default;
    }
}
