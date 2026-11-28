<?php

namespace App\Repository;

use Doctrine\DBAL\Connection;

/** Table osmo_fill : durée de chaque remplissage de l'osmolateur (suivi de l'évaporation). */
final class OsmoFillRepository
{
    public function __construct(private readonly Connection $db)
    {
    }

    public function add(float $seconds, \DateTimeInterface $at): void
    {
        $this->db->insert('osmo_fill', ['created_at' => $at->format('Y-m-d H:i:s'), 'seconds' => round($seconds, 1)]);
    }

    /**
     * Temps de pompe par jour, jours sans remplissage compris (0).
     * @return array<string, float> Y-m-d => secondes, du plus ancien au plus récent
     */
    public function daily(\DateTimeImmutable $from, \DateTimeImmutable $to): array
    {
        $rows = $this->db->fetchAllKeyValue(
            'SELECT DATE(`created_at`) AS d, SUM(`seconds`) FROM `osmo_fill` WHERE `created_at` >= ? AND `created_at` < ? GROUP BY DATE(`created_at`)',
            [$from->format('Y-m-d 00:00:00'), $to->modify('+1 day')->format('Y-m-d 00:00:00')]
        );
        $days = [];
        for ($d = $from; $d <= $to; $d = $d->modify('+1 day')) {
            $days[$d->format('Y-m-d')] = (float)($rows[$d->format('Y-m-d')] ?? 0);
        }

        return $days;
    }

    /** Premier remplissage enregistré (null : aucun). */
    public function first(): ?\DateTimeImmutable
    {
        $value = $this->db->fetchOne('SELECT MIN(`created_at`) FROM `osmo_fill`');

        return $value ? new \DateTimeImmutable((string)$value) : null;
    }

    public function purgeOlderThan(\DateTimeInterface $limit): int
    {
        return (int)$this->db->executeStatement('DELETE FROM `osmo_fill` WHERE `created_at` < ?', [$limit->format('Y-m-d H:i:s')]);
    }
}
