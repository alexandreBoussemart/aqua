<?php

namespace App\Repository;

use App\Mail\MailSettings;
use Doctrine\DBAL\Connection;

/** Table core_config_mail (une ligne, id = 1) : SMTP réglé depuis la page Configuration. */
final class MailConfigRepository
{
    public function __construct(private readonly Connection $db)
    {
    }

    /** Réglages enregistrés, null si le serveur SMTP n'est pas renseigné (config.json est alors utilisé). */
    public function find(): ?MailSettings
    {
        $row = $this->db->fetchAssociative('SELECT * FROM `core_config_mail` WHERE `id` = 1');
        if ($row === false || trim((string)$row['host']) === '') {
            return null;
        }

        return new MailSettings(
            (string)$row['host'],
            (int)$row['port'],
            (string)$row['encryption'],
            (string)$row['username'],
            (string)$row['password'],
            (string)$row['from_email'],
            (string)$row['from_name'],
            (string)$row['to_email'],
        );
    }

    public function save(MailSettings $settings): void
    {
        $values = [
            'host' => $settings->host,
            'port' => $settings->port,
            'encryption' => $settings->encryption,
            'username' => $settings->username,
            'password' => $settings->password,
            'from_email' => $settings->fromEmail,
            'from_name' => $settings->fromName,
            'to_email' => $settings->toEmail,
            'updated_at' => date('Y-m-d H:i:s'),
        ];
        if ($this->db->update('core_config_mail', $values, ['id' => 1]) === 0 && $this->db->fetchOne('SELECT COUNT(*) FROM `core_config_mail` WHERE `id` = 1') == 0) {
            $this->db->insert('core_config_mail', ['id' => 1] + $values);
        }
    }
}
