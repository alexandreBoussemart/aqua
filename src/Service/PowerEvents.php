<?php

namespace App\Service;

/**
 * Baisses de tension du Pi, comptées par le cron app:cron:sante-pi (lecture toutes les 2 s) dans var/state/sante-pi.json :
 * une baisse = passage de « tension normale » à « sous-tension en ce moment ». Sert à l'encart en direct de la page
 * Monitoring (dernière heure, depuis le démarrage, dernière baisse). Fonctions pures, testées.
 *
 * Données : last_undervoltage (timestamp), now (sous-tension au dernier passage), events (timestamps de la dernière
 * heure), boot (heure de démarrage du Pi), boot_count (baisses depuis ce démarrage), samples (lectures des 5 dernières
 * minutes : [timestamp, 0|1]), minutes (dernière heure : début de minute => 1 si au moins une sous-tension).
 * Fichier réécrit toutes les 2 s : il reste petit (≈ 150 lectures + 60 minutes) pour épargner la carte SD.
 */
final class PowerEvents
{
    public const WINDOW = 3600;
    /** frise en direct : 5 minutes, une case par seconde */
    public const RECENT = 300;
    /** une lecture du cron vaut pour les SAMPLE secondes qui suivent */
    public const SAMPLE = 2;

    /**
     * @param array<string, mixed> $data
     * @return array<string, mixed>
     */
    public static function record(array $data, bool $undervoltageNow, int $now, ?int $boot): array
    {
        // nouveau démarrage du Pi (plus d'une minute d'écart : l'uptime n'est pas exact à la seconde) ⇒ compteur remis à zéro
        if ($boot !== null && abs((int)($data['boot'] ?? 0) - $boot) > 60) {
            $data['boot'] = $boot;
            $data['boot_count'] = 0;
        }
        $events = array_values(array_filter(
            is_array($data['events'] ?? null) ? $data['events'] : [],
            static fn($t): bool => is_int($t) && $now - $t < self::WINDOW
        ));
        if ($undervoltageNow) {
            $data['last_undervoltage'] = $now;
            if (empty($data['now'])) {
                $events[] = $now;
                $data['boot_count'] = (int)($data['boot_count'] ?? 0) + 1;
            }
        }
        $data['now'] = $undervoltageNow;
        $data['events'] = $events;
        $samples = array_values(array_filter(
            is_array($data['samples'] ?? null) ? $data['samples'] : [],
            static fn($x): bool => is_array($x) && is_int($x[0] ?? null) && $now - $x[0] < self::RECENT
        ));
        $samples[] = [$now, $undervoltageNow ? 1 : 0];
        $data['samples'] = $samples;
        $minutes = [];
        foreach (is_array($data['minutes'] ?? null) ? $data['minutes'] : [] as $minute => $low) {
            if ($now - (int)$minute < self::WINDOW) {
                $minutes[(string)$minute] = (int)$low;
            }
        }
        $minute = (string)($now - $now % 60);
        $minutes[$minute] = max(array_key_exists($minute, $minutes) ? $minutes[$minute] : 0, $undervoltageNow ? 1 : 0);
        $data['minutes'] = $minutes;

        return $data;
    }

    /**
     * @param array<string, mixed> $data
     * @return array{last: ?int, hour: int, boot: int}
     */
    public static function stats(array $data, int $now): array
    {
        $events = is_array($data['events'] ?? null) ? $data['events'] : [];

        return [
            'last' => isset($data['last_undervoltage']) ? (int)$data['last_undervoltage'] : null,
            'hour' => count(array_filter($events, static fn($t): bool => is_int($t) && $now - $t < self::WINDOW)),
            'boot' => (int)($data['boot_count'] ?? 0),
        ];
    }

    /**
     * Frises de la page Monitoring : recent = 300 cases d'une seconde jusqu'à $now (1 sous-tension, 0 normal, null pas de
     * lecture), hour = 60 cases d'une minute jusqu'à la minute en cours.
     *
     * @param array<string, mixed> $data
     * @return array{recent: list<?int>, hour: list<?int>}
     */
    public static function history(array $data, int $now): array
    {
        $recent = array_fill(0, self::RECENT, null);
        $start = $now - self::RECENT + 1;
        foreach (is_array($data['samples'] ?? null) ? $data['samples'] : [] as $x) {
            if (!is_array($x) || !is_int($x[0] ?? null)) {
                continue;
            }
            for ($t = $x[0]; $t < $x[0] + self::SAMPLE; $t++) {
                $i = $t - $start;
                if ($i >= 0 && $i < self::RECENT) {
                    $recent[$i] = max($recent[$i] ?? 0, (int)$x[1]);
                }
            }
        }
        $minutes = is_array($data['minutes'] ?? null) ? $data['minutes'] : [];
        $current = $now - $now % 60;
        $hour = [];
        for ($m = $current - 59 * 60; $m <= $current; $m += 60) {
            $hour[] = isset($minutes[(string)$m]) ? (int)$minutes[(string)$m] : null;
        }

        return ['recent' => array_values($recent), 'hour' => $hour];
    }

    /** Heure de démarrage du Pi (timestamp) d'après /proc/uptime, null si illisible. */
    public static function bootTime(int $now): ?int
    {
        $uptime = @file_get_contents('/proc/uptime');

        return $uptime === false ? null : $now - (int)(float)$uptime;
    }

    /** @return array<string, mixed> */
    public static function load(string $file): array
    {
        $data = $file !== '' && is_file($file) ? json_decode((string)@file_get_contents($file), true) : null;

        return is_array($data) ? $data : [];
    }
}
