<?php

namespace App\Repository;

use Doctrine\DBAL\Connection;

/**
 * Nourrissage : feeding_settings (une ligne : durée d'une portion de chaque nourrisseur, jour désactivé depuis l'accueil,
 * mode nourrissage), feeding_schedule (créneaux) et feeding_log (historique) ; colonne feeder : 1 = poissons, 2 = coraux.
 * @phpstan-type FeedingSchedule array{id: int, feeder: int, time: string, portions: int, days: string, enabled: bool}
 */
class FeedingRepository
{
    public function __construct(private readonly Connection $db)
    {
    }

    /** Durée d'une portion (s) du nourrisseur $feeder (1 = poissons, 2 = coraux). */
    public function portionSeconds(int $feeder = 1): float
    {
        $column = self::portionColumn($feeder);

        return (float)($this->db->fetchOne("SELECT `$column` FROM `feeding_settings` WHERE `id` = 1") ?: ($feeder === 2 ? 1.0 : 3.0));
    }

    public function setPortionSeconds(float $seconds, int $feeder = 1): void
    {
        $this->db->update('feeding_settings', [self::portionColumn($feeder) => $seconds], ['id' => 1]);
    }

    private static function portionColumn(int $feeder): string
    {
        return $feeder === 2 ? 'portion_seconds_coraux' : 'portion_seconds';
    }

    /** Mode nourrissage : durée de coupure du brassage (minutes, 0 = désactivé). */
    public function pauseMinutes(): int
    {
        return (int)$this->db->fetchOne('SELECT `pause_minutes` FROM `feeding_settings` WHERE `id` = 1');
    }

    /** Secondes d'attente entre la coupure du brassage et la distribution (eau calme), 0 = aucune. */
    public function calmSeconds(): int
    {
        return (int)$this->db->fetchOne('SELECT `calm_seconds` FROM `feeding_settings` WHERE `id` = 1');
    }

    public function setCalmSeconds(int $seconds): void
    {
        $this->db->update('feeding_settings', ['calm_seconds' => $seconds], ['id' => 1]);
    }

    public function setPauseMinutes(int $minutes): void
    {
        $this->db->update('feeding_settings', ['pause_minutes' => $minutes], ['id' => 1]);
    }

    /** @return array{until: ?string, relays: list<string>} pause du brassage en cours (relais à rallumer) */
    public function pause(): array
    {
        $row = $this->db->fetchAssociative('SELECT `pause_until`, `paused_relays` FROM `feeding_settings` WHERE `id` = 1') ?: [];

        return [
            'until' => $row['pause_until'] ?? null ? (string)$row['pause_until'] : null,
            'relays' => array_values(array_filter(explode(',', (string)($row['paused_relays'] ?? '')))),
        ];
    }

    /** @param list<string> $relays */
    public function setPause(?string $until, array $relays): void
    {
        $this->db->update('feeding_settings', ['pause_until' => $until, 'paused_relays' => $relays ? implode(',', $relays) : null], ['id' => 1]);
    }

    /** Jour dont les créneaux restants sont désactivés (Y-m-d), null sinon. */
    public function skipDate(): ?string
    {
        $date = $this->db->fetchOne('SELECT `skip_date` FROM `feeding_settings` WHERE `id` = 1');

        return $date ? substr((string)$date, 0, 10) : null;
    }

    public function setSkipDate(?string $date): void
    {
        $this->db->update('feeding_settings', ['skip_date' => $date], ['id' => 1]);
    }

    /** @return list<FeedingSchedule> créneaux par heure (poissons avant coraux à la même heure), d'un seul nourrisseur si $feeder */
    public function schedules(?int $feeder = null): array
    {
        $rows = $feeder === null
            ? $this->db->fetchAllAssociative('SELECT * FROM `feeding_schedule` ORDER BY `time`, `feeder`')
            : $this->db->fetchAllAssociative('SELECT * FROM `feeding_schedule` WHERE `feeder` = ? ORDER BY `time`', [$feeder]);

        return array_map(static fn(array $r) => [
            'id' => (int)$r['id'],
            'feeder' => (int)$r['feeder'],
            'time' => (string)$r['time'],
            'portions' => (int)$r['portions'],
            'days' => (string)$r['days'],
            'enabled' => (bool)$r['enabled'],
        ], $rows);
    }

    /**
     * Remplace les créneaux d'un nourrisseur (ceux de l'autre ne changent pas).
     * @param list<array{time: string, portions: int, days: string, enabled: bool}> $schedules
     */
    public function replaceSchedules(array $schedules, int $feeder = 1): void
    {
        $this->db->transactional(function (Connection $db) use ($schedules, $feeder) {
            $db->executeStatement('DELETE FROM `feeding_schedule` WHERE `feeder` = ?', [$feeder]);
            foreach ($schedules as $s) {
                $db->insert('feeding_schedule', ['feeder' => $feeder, 'time' => $s['time'], 'portions' => $s['portions'], 'days' => $s['days'], 'enabled' => (int)$s['enabled']]);
            }
        });
    }

    public function log(string $kind, int $portions, float $seconds, bool $ok, string $message = '', ?int $scheduleId = null, int $feeder = 1): void
    {
        $this->db->insert('feeding_log', [
            'schedule_id' => $scheduleId,
            'feeder' => $feeder,
            'created_at' => date('Y-m-d H:i:s'),
            'kind' => $kind,
            'portions' => $portions,
            'seconds' => round($seconds, 1),
            'ok' => (int)$ok,
            'message' => mb_substr($message, 0, 255),
        ]);
    }

    /**
     * Ce qui s'est passé pour chaque créneau ce jour-là.
     * @return array<int, string> créneau => auto (distribué), saute ou erreur
     */
    public function handledOn(\DateTimeInterface $day): array
    {
        return array_map('strval', $this->db->fetchAllKeyValue(
            "SELECT `schedule_id`, CASE WHEN `ok` = 1 THEN `kind` ELSE 'erreur' END FROM `feeding_log` WHERE `schedule_id` IS NOT NULL AND `created_at` >= ? AND `created_at` <= ?",
            [$day->format('Y-m-d 00:00:00'), $day->format('Y-m-d 23:59:59')]
        ));
    }

    /** @return list<array<string, mixed>> dernières opérations */
    public function history(int $limit = 40): array
    {
        return $this->db->fetchAllAssociative('SELECT * FROM `feeding_log` ORDER BY `id` DESC LIMIT ' . max(1, $limit));
    }
}
