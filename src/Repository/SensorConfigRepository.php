<?php

namespace App\Repository;

use Doctrine\DBAL\Connection;

/** Table core_config_sensor : sens de chaque capteur de niveau (page Capteurs). */
final class SensorConfigRepository
{
    public function __construct(private readonly Connection $db)
    {
    }

    /** @return array<string, bool> capteur => sens inversé */
    public function inversions(): array
    {
        return array_map(static fn($v) => (bool)$v, $this->db->fetchAllKeyValue('SELECT `name`, `inverted` FROM `core_config_sensor`'));
    }

    public function setInverted(string $name, bool $inverted): void
    {
        $values = ['inverted' => (int)$inverted, 'updated_at' => date('Y-m-d H:i:s')];
        if ($this->db->update('core_config_sensor', $values, ['name' => $name]) === 0 && !$this->db->fetchOne('SELECT 1 FROM `core_config_sensor` WHERE `name` = ?', [$name])) {
            $this->db->insert('core_config_sensor', ['name' => $name] + $values);
        }
    }
}
