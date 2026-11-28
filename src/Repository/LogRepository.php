<?php

namespace App\Repository;

use Doctrine\DBAL\Connection;

/** Tables log et log_mail. */
final class LogRepository
{
    public function __construct(private readonly Connection $db)
    {
    }

    public function log(string $message): void
    {
        $this->db->insert('log', ['message' => $message]);
    }

    public function logMail(string $subject, string $body): void
    {
        $this->db->insert('log_mail', ['sujet' => $subject, 'message' => $body]);
    }

    /** @return list<array<string, mixed>> */
    public function latest(int $limit = 50): array
    {
        return $this->db->fetchAllAssociative('SELECT * FROM `log` ORDER BY `id` DESC LIMIT ' . $limit);
    }

    /** @return list<array<string, mixed>> */
    public function latestMails(int $limit = 50): array
    {
        return $this->db->fetchAllAssociative('SELECT * FROM `log_mail` ORDER BY `id` DESC LIMIT ' . $limit);
    }

    /**
     * Messages du journal commençant par $prefix, du plus récent au plus ancien.
     * @return list<array{created_at: string, message: string}>
     */
    public function search(string $prefix, int $limit = 10): array
    {
        /** @var list<array{created_at: string, message: string}> $rows */
        $rows = $this->db->fetchAllAssociative(
            'SELECT `created_at`, `message` FROM `log` WHERE `message` LIKE ? ORDER BY `id` DESC LIMIT ' . max(1, $limit),
            [addcslashes($prefix, '%_\\') . '%']
        );

        return $rows;
    }

    public function countSince(string $prefix, \DateTimeInterface $since): int
    {
        return (int)$this->db->fetchOne(
            'SELECT count(*) FROM `log` WHERE `message` LIKE ? AND `created_at` >= ?',
            [addcslashes($prefix, '%_\\') . '%', $since->format('Y-m-d H:i:s')]
        );
    }

    public function countMailsSince(\DateTimeInterface $since): int
    {
        return (int)$this->db->fetchOne('SELECT count(*) FROM `log_mail` WHERE `created_at` > ?', [$since->format('Y-m-d H:i:s')]);
    }
}
