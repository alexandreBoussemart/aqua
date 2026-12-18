<?php

namespace App\Tests\Unit;

use App\Service\PowerEvents;
use PHPUnit\Framework\TestCase;

/** Baisses de tension comptées pour l'encart en direct de la page Monitoring. */
final class PowerEventsTest extends TestCase
{
    public function testAnEventIsCountedOncePerDropAndForgottenAfterAnHour(): void
    {
        $t = 1_800_000_000;
        $boot = $t - 600;
        $d = [];
        foreach ([false, true, true, false, true, false] as $i => $low) {   // 2 baisses (la 1re dure 2 passages)
            $d = PowerEvents::record($d, $low, $t + 2 * $i, $boot);
        }
        self::assertSame(['last' => $t + 8, 'hour' => 2, 'boot' => 2], PowerEvents::stats($d, $t + 10));
        self::assertSame(['last' => $t + 8, 'hour' => 0, 'boot' => 2], PowerEvents::stats($d, $t + 8 + 3600), 'fenêtre d\'une heure');

        $d = PowerEvents::record($d, false, $t + 4000, $t + 3900);         // le Pi a redémarré
        self::assertSame(['last' => $t + 8, 'hour' => 0, 'boot' => 0], PowerEvents::stats($d, $t + 4000));
        self::assertSame([], $d['events'], 'événements de plus d\'une heure purgés');
    }

    public function testOldFileWithOnlyTheLastDropIsRead(): void
    {
        self::assertSame(['last' => 1_797_631_943, 'hour' => 0, 'boot' => 0], PowerEvents::stats(['last_undervoltage' => 1_797_631_943], 1_797_640_000));
        $d = PowerEvents::record(['last_undervoltage' => 1_797_631_943], true, 1_797_640_000, 1_797_639_000);
        self::assertSame(1, $d['boot_count']);
    }

    public function testHistoryFillsTheStripsFromTheCronReadings(): void
    {
        $t = 1_800_000_040;                     // 40 s après le début d'une minute
        $d = [];
        foreach ([false, true, false] as $i => $low) {
            $d = PowerEvents::record($d, $low, $t - 6 + 2 * $i, null);   // lectures à t-6, t-4, t-2
        }
        $h = PowerEvents::history($d, $t);
        self::assertCount(300, $h['recent']);
        self::assertSame([0, 0, 1, 1, 0, 0, null], array_slice($h['recent'], -7), '2 cases par lecture, la seconde en cours sans lecture');
        self::assertNull($h['recent'][0]);
        self::assertCount(60, $h['hour']);
        self::assertSame(1, $h['hour'][59], 'minute en cours : une sous-tension');
        self::assertNull($h['hour'][58]);

        $d = PowerEvents::record($d, false, $t + 400, null);      // 5 min plus tard : anciennes lectures oubliées
        self::assertCount(1, $d['samples']);
        self::assertSame(1, PowerEvents::history($d, $t + 400)['hour'][59 - 7], 'la minute de la baisse reste dans l\'heure');
    }
}
