<?php

namespace App\Repository;

use App\Service\Feeding;
use Doctrine\DBAL\Connection;

/**
 * Table core_config_mqtt (une ligne, id = 1) : connexion au broker MQTT de Home Assistant (Mosquitto) et portions
 * distribuées par les boutons « Nourrir » (commandes vocales).
 * @phpstan-type MqttSettings array{enabled: bool, host: string, port: int, username: string, password: string, feed_portions: int, feed_portions_coraux: int}
 */
class MqttConfigRepository
{
    public function __construct(private readonly Connection $db)
    {
    }

    /** @return MqttSettings */
    public function settings(): array
    {
        try {
            $row = $this->db->fetchAssociative('SELECT * FROM `core_config_mqtt` WHERE `id` = 1') ?: [];
        } catch (\Throwable) {
            $row = []; // table pas encore créée (migration) : pont désactivé
        }
        $port = (int)($row['port'] ?? 1883);

        return [
            'enabled' => !empty($row['enabled']),
            'host' => trim((string)($row['host'] ?? '')),
            'port' => $port >= 1 && $port <= 65535 ? $port : 1883,
            'username' => (string)($row['username'] ?? ''),
            'password' => (string)($row['password'] ?? ''),
            'feed_portions' => self::portions($row['feed_portions'] ?? 1),
            'feed_portions_coraux' => self::portions($row['feed_portions_coraux'] ?? 1),
        ];
    }

    /** @param MqttSettings $settings */
    public function save(array $settings): void
    {
        $values = $settings + ['updated_at' => date('Y-m-d H:i:s')];
        $values['enabled'] = (int)$values['enabled'];
        if ($this->db->update('core_config_mqtt', $values, ['id' => 1]) === 0 && !$this->db->fetchOne('SELECT 1 FROM `core_config_mqtt` WHERE `id` = 1')) {
            $this->db->insert('core_config_mqtt', ['id' => 1] + $values);
        }
    }

    public static function portions(mixed $value): int
    {
        return max(1, min(Feeding::MAX_PORTIONS, (int)$value));
    }
}
