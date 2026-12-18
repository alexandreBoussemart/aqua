<?php

namespace App\Service;

/**
 * Baisses de tension du Pi, comptées par le cron app:cron:sante-pi (lecture toutes les 2 s) dans var/state/sante-pi.json :
 * une baisse = passage de « tension normale » à « sous-tension en ce moment ». Sert à l'encart en direct de la page
 * Monitoring (dernière heure, depuis le démarrage, dernière baisse). Fonctions pures, testées.
 *
 * Données : last_undervoltage (timestamp), now (sous-tension au dernier passage), events (timestamps de la dernière
 * heure), boot (heure de démarrage du Pi), boot_count (baisses depuis ce démarrage).
 */
final class PowerEvents
{
    public const WINDOW = 3600;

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
