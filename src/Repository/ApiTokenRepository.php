<?php

namespace App\Repository;

use Doctrine\DBAL\Connection;

/** Jeton secret de l'accès en lecture seule à l'état de l'aquarium (Home Assistant) : table core_config_api, une ligne. */
class ApiTokenRepository
{
    public function __construct(private readonly Connection $db)
    {
    }

    /** Jeton actuel, créé au premier appel. */
    public function token(): string
    {
        $token = (string)$this->db->fetchOne('SELECT `token` FROM `core_config_api` WHERE `id` = 1');

        return $token !== '' ? $token : $this->regenerate();
    }

    public function regenerate(): string
    {
        $token = bin2hex(random_bytes(24));
        $values = ['token' => $token, 'created_at' => date('Y-m-d H:i:s')];
        if ($this->db->update('core_config_api', $values, ['id' => 1]) === 0 && !$this->db->fetchOne('SELECT 1 FROM `core_config_api` WHERE `id` = 1')) {
            $this->db->insert('core_config_api', ['id' => 1] + $values);
        }

        return $token;
    }

    public function isValid(string $candidate): bool
    {
        $token = (string)$this->db->fetchOne('SELECT `token` FROM `core_config_api` WHERE `id` = 1');

        return $token !== '' && $candidate !== '' && hash_equals($token, $candidate);
    }
}
