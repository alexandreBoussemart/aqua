<?php

namespace App\Tests\Unit;

use App\Domain\WeekCalendar;
use PHPUnit\Framework\TestCase;

/** Calendrier de la semaine (accueil) : plage d'éclairage, créneaux du nourrisseur, « Nourriture poisson ». */
final class WeekCalendarTest extends TestCase
{
    public function testLightFeedingsAndTasks(): void
    {
        $now = new \DateTimeImmutable('2026-12-14 12:00'); // lundi
        $weekly = ['Mon' => ['poisson' => 'Nourriture poisson', 'coraux' => 'Nourriture coraux'], 'Tue' => ['poisson' => 'Nourriture poisson']];
        $schedules = [
            ['time' => '11:00', 'portions' => 1, 'days' => '1234567', 'enabled' => true],
            ['time' => '19:30', 'portions' => 2, 'days' => '1', 'enabled' => true],
        ];
        $cal = WeekCalendar::build($weekly, $schedules, [], '10:00', '22:00', $now);
        self::assertEqualsWithDelta(10 / 24 * 100, $cal['light']['start_pct'], 0.01);
        self::assertEqualsWithDelta(22 / 24 * 100, $cal['light']['end_pct'], 0.01);
        $monday = $cal['days'][0];
        self::assertTrue($monday['today']);
        self::assertEqualsWithDelta(50.0, $monday['now_pct'], 0.01);
        self::assertSame(['11:00', '19:30'], array_column($monday['feedings'], 'time'));
        self::assertSame([], $monday['tasks'], 'poisson aux heures du nourrisseur, coraux à 19 h 30');
        self::assertSame(['coraux' => 'Nourriture coraux'], $monday['feedings'][1]['extras'], 'coraux avec le repas de 19 h 30');
        self::assertTrue($monday['feedings'][1]['fish']);
        self::assertSame(['11:00'], array_column($cal['days'][1]['feedings'], 'time'));

        self::assertSame('14/12', $monday['date']);
        self::assertSame('20/12', $cal['days'][6]['date']);
        // agenda : les repas ; à midi, 11 h passé, 19 h 30 = prochain
        self::assertSame(['11:00', '19:30'], array_column($monday['events'], 'time'));
        self::assertSame([true, false], array_column($monday['events'], 'past'));
        self::assertSame([false, true], array_column($monday['events'], 'next'));
        self::assertSame([false], array_column($cal['days'][1]['events'], 'past'), 'mardi : rien de passé');

        // pas de repas des poissons à 19 h 30 : coraux seuls à 19 h 30
        $cal = WeekCalendar::build($weekly, [$schedules[0]], [], '10:00', '22:00', $now);
        self::assertSame(['11:00', '19:30'], array_column($cal['days'][0]['feedings'], 'time'));
        self::assertFalse($cal['days'][0]['feedings'][1]['fish']);
    }

    public function testCoralFeederReplacesTheReminder(): void
    {
        $now = new \DateTimeImmutable('2026-12-14 20:00'); // lundi soir
        $weekly = ['Mon' => ['poisson' => 'Nourriture poisson', 'coraux' => 'Nourriture coraux', 'bacterie' => 'Bactérie']];
        $schedules = [
            ['feeder' => 1, 'time' => '11:00', 'portions' => 1, 'days' => '1234567', 'enabled' => true],
            ['feeder' => 1, 'time' => '19:30', 'portions' => 1, 'days' => '1234567', 'enabled' => true],
            ['feeder' => 2, 'time' => '19:30', 'portions' => 2, 'days' => '14', 'enabled' => true],
            ['feeder' => 2, 'time' => '21:00', 'portions' => 1, 'days' => '1', 'enabled' => true],
        ];
        $statuses = [['feeder' => 1, 'time' => '19:30', 'status' => 'fait'], ['feeder' => 2, 'time' => '21:00', 'status' => 'a_venir']];
        $monday = WeekCalendar::build($weekly, $schedules, $statuses, '10:00', '22:00', $now)['days'][0];
        self::assertSame(['11:00', '19:30', '21:00'], array_column($monday['feedings'], 'time'), 'poissons et coraux de 19 h 30 réunis');
        $meal = $monday['feedings'][1];
        self::assertSame([true, true, 1, 2], [$meal['fish'], $meal['coral'], $meal['portions'], $meal['coral_portions']]);
        self::assertSame(['bacterie' => 'Bactérie'], $meal['extras'], 'le rappel « coraux » est remplacé par le nourrisseur');
        self::assertSame('fait', $meal['status'], 'état du repas des poissons');
        self::assertSame([false, true, 'a_venir'], [$monday['feedings'][2]['fish'], $monday['feedings'][2]['coral'], $monday['feedings'][2]['status']], 'repas des coraux seul');
        self::assertSame([], $monday['tasks']);
        $tuesday = WeekCalendar::build($weekly, $schedules, [], '10:00', '22:00', $now)['days'][1];
        self::assertSame([false, false], array_column($tuesday['feedings'], 'coral'), 'mardi : pas de coraux');
    }

    public function testMaintenanceDueLateAndDone(): void
    {
        $now = new \DateTimeImmutable('2026-12-16 09:00'); // mercredi
        $m = fn(string $key, string $kind, string $short, ?string $last, string $due) => ['key' => $key, 'label' => $kind === 'test' ? "Test $short" : $short, 'short' => $short, 'kind' => $kind, 'last' => $last, 'due' => $due];
        $items = [
            $m('ca', 'test', 'Ca', '2026-12-04', '2026-12-14'),          // dû lundi, pas fait : en retard, sur aujourd'hui
            $m('kh', 'test', 'Kh', '2026-12-04', '2026-12-14'),
            $m('changement_eau', 'eau', "Changement d'eau", '2026-12-15', '2026-12-29'), // fait mardi
            $m('refuge', 'nettoyage', 'Nettoyage refuge', '2026-11-01', '2026-12-18'),   // prévu vendredi
        ];
        $days = WeekCalendar::build([], [], [], '10:00', '22:00', $now, $items)['days'];
        self::assertSame([], $days[0]['maintenance'], 'lundi : le test en retard est reporté, plus affiché lundi');
        self::assertSame([], $days[1]['maintenance'], 'mardi : changement d\'eau fait, rien à afficher');
        self::assertSame([['kind' => 'test', 'label' => "Tests d'eau : Ca, Kh", 'state' => 'retard', 'late' => 2]], $days[2]['maintenance']);
        self::assertSame([['kind' => 'nettoyage', 'label' => 'Nettoyage refuge', 'state' => 'a_faire', 'late' => 0]], $days[4]['maintenance']);
        self::assertSame([], $days[6]['maintenance']);
    }
}
