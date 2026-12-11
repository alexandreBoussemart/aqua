<?php

namespace App\Repository;

use Doctrine\DBAL\Connection;

/** Table core_config_probe : sonde DS18B20 (numéro 28-…) affectée à l'eau et à l'air (page Configuration). */
final class TemperatureProbeRepository
{
    public const ROLES = ['eau' => 'Eau', 'air' => 'Air'];

    public function __construct(private readonly Connection $db)
    {
    }

    /** @return array<string, string> rôle (eau|air) => numéro de la sonde */
    public function assignments(): array
    {
        return array_map('strval', $this->db->fetchAllKeyValue('SELECT `role`, `serial` FROM `core_config_probe`'));
    }

    /**
     * Remplace toutes les affectations.
     * @param array<string, string> $assignments rôle => numéro
     */
    public function replace(array $assignments): void
    {
        $this->db->transactional(function (Connection $db) use ($assignments): void {
            $db->executeStatement('DELETE FROM `core_config_probe`');
            foreach ($assignments as $role => $serial) {
                $db->insert('core_config_probe', ['role' => $role, 'serial' => $serial, 'updated_at' => date('Y-m-d H:i:s')]);
            }
        });
    }
}
