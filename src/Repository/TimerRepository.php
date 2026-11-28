<?php

namespace App\Repository;

use Doctrine\DBAL\Connection;

/** Table timer : mise en pause temporaire d'un équipement. */
final class TimerRepository
{
    public function __construct(private readonly Connection $db)
    {
    }

    /** @param list<string>|null $relays prises coupées par la pause (null : pause sans prise, ex. écumeur) */
    public function pauseUntil(string $type, \DateTimeInterface $until, ?array $relays = null): void
    {
        $this->db->executeStatement('DELETE FROM `timer` WHERE `type` = ?', [$type]);
        $this->db->insert('timer', ['type' => $type, 'off_until' => $until->format('Y-m-d H:i:s'), 'relays' => $relays === null ? null : implode(',', $relays)]);
    }

    /** @return list<string> prises coupées par la pause en cours de ce type */
    public function relays(string $type): array
    {
        $value = $this->db->fetchOne('SELECT `relays` FROM `timer` WHERE `type` = ?', [$type]);

        return $value ? explode(',', (string)$value) : [];
    }

    /** @return list<string> types dont la pause est échue */
    public function expired(\DateTimeInterface $now): array
    {
        return array_map('strval', $this->db->fetchFirstColumn('SELECT `type` FROM `timer` WHERE `off_until` <= ?', [$now->format('Y-m-d H:i:s')]));
    }

    public function get(string $type): ?\DateTimeImmutable
    {
        $value = $this->db->fetchOne('SELECT `off_until` FROM `timer` WHERE `type` = ?', [$type]);

        return $value ? new \DateTimeImmutable($value) : null;
    }

    public function has(string $type): bool
    {
        return $this->get($type) !== null;
    }

    public function remove(string $type): void
    {
        $this->db->executeStatement('DELETE FROM `timer` WHERE `type` = ?', [$type]);
    }
}
