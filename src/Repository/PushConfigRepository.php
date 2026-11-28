<?php

namespace App\Repository;

use App\Domain\AlertLevels;
use Doctrine\DBAL\Connection;

/**
 * Tables core_config_push (une ligne, id = 1 : réglages ntfy) et core_config_alert_level (criticité par source).
 * @phpstan-type PushSettings array{enabled: bool, server: string, topic: string, token: string, min_level: string}
 */
class PushConfigRepository
{
    public function __construct(private readonly Connection $db)
    {
    }

    /** @return PushSettings */
    public function settings(): array
    {
        $row = $this->db->fetchAssociative('SELECT * FROM `core_config_push` WHERE `id` = 1') ?: [];

        return [
            'enabled' => !empty($row['enabled']),
            'server' => (string)($row['server'] ?? 'https://ntfy.sh') ?: 'https://ntfy.sh',
            'topic' => (string)($row['topic'] ?? ''),
            'token' => (string)($row['token'] ?? ''),
            'min_level' => isset(AlertLevels::LEVELS[$row['min_level'] ?? '']) ? (string)$row['min_level'] : 'info',
        ];
    }

    /** @param PushSettings $settings */
    public function save(array $settings): void
    {
        $values = $settings + ['updated_at' => date('Y-m-d H:i:s')];
        $values['enabled'] = (int)$values['enabled'];
        if ($this->db->update('core_config_push', $values, ['id' => 1]) === 0 && !$this->db->fetchOne('SELECT 1 FROM `core_config_push` WHERE `id` = 1')) {
            $this->db->insert('core_config_push', ['id' => 1] + $values);
        }
    }

    /** @return array<string, string> source => niveau (réglé, sinon par défaut) */
    public function levels(): array
    {
        $saved = $this->db->fetchAllKeyValue('SELECT `source`, `level` FROM `core_config_alert_level`');
        $levels = [];
        foreach (AlertLevels::SOURCES as $source => $info) {
            $level = (string)($saved[$source] ?? '');
            $levels[$source] = isset(AlertLevels::LEVELS[$level]) ? $level : $info['default'];
        }

        return $levels;
    }

    public function setLevel(string $source, string $level): void
    {
        $values = ['level' => $level, 'updated_at' => date('Y-m-d H:i:s')];
        if ($this->db->update('core_config_alert_level', $values, ['source' => $source]) === 0 && !$this->db->fetchOne('SELECT 1 FROM `core_config_alert_level` WHERE `source` = ?', [$source])) {
            $this->db->insert('core_config_alert_level', ['source' => $source] + $values);
        }
    }
}
