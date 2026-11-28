<?php

namespace App\Mail;

use Symfony\Component\Mailer\Transport\Dsn;

/** Réglages d'envoi des mails (serveur SMTP, expéditeur, destinataires). */
final class MailSettings
{
    public const ENCRYPTIONS = [
        'tls' => 'STARTTLS (port 587)',
        'ssl' => 'SSL/TLS (port 465)',
        'none' => 'Aucun (serveur local)',
    ];

    public function __construct(
        public readonly string $host,
        public readonly int $port,
        public readonly string $encryption,
        public readonly string $username,
        public readonly string $password,
        public readonly string $fromEmail,
        public readonly string $fromName,
        public readonly string $toEmail,
        private readonly ?string $sourceDsn = null,
    ) {
    }

    /** DSN Symfony Mailer (celui de config.json tel quel pour des réglages qui en viennent). */
    public function dsn(): string
    {
        if ($this->sourceDsn !== null) {
            return $this->sourceDsn;
        }
        $auth = $this->username !== '' ? rawurlencode($this->username) . ($this->password !== '' ? ':' . rawurlencode($this->password) : '') . '@' : '';
        $options = match ($this->encryption) {
            'none' => '?auto_tls=false',
            'tls' => '?require_tls=true',
            default => '',
        };

        return sprintf('%s://%s%s:%d%s', $this->encryption === 'ssl' ? 'smtps' : 'smtp', $auth, $this->host, $this->port, $options);
    }

    /** @return list<string> destinataires (séparés par des virgules ou points-virgules) */
    public function recipients(): array
    {
        return array_values(array_filter(array_map('trim', preg_split('/[,;]/', $this->toEmail) ?: [])));
    }

    /** @return list<string> erreurs de saisie */
    public function errors(): array
    {
        $errors = [];
        if ($this->host === '' || !preg_match('/^[a-z0-9.-]+$/i', $this->host)) {
            $errors[] = 'Serveur SMTP invalide.';
        }
        if ($this->port < 1 || $this->port > 65535) {
            $errors[] = 'Port invalide (1 à 65535).';
        }
        if (!isset(self::ENCRYPTIONS[$this->encryption])) {
            $errors[] = 'Chiffrement invalide.';
        }
        if (!filter_var($this->fromEmail, FILTER_VALIDATE_EMAIL)) {
            $errors[] = 'Adresse de l\'expéditeur invalide.';
        }
        $recipients = $this->recipients();
        if ($recipients === []) {
            $errors[] = 'Au moins un destinataire est nécessaire.';
        }
        foreach ($recipients as $recipient) {
            if (!filter_var($recipient, FILTER_VALIDATE_EMAIL)) {
                $errors[] = sprintf('Destinataire invalide : %s', $recipient);
            }
        }

        return $errors;
    }

    /** Réglages lus dans config.json (mailer_dsn ou bloc gmail), utilisés tant que l'interface n'en définit pas. */
    public static function fromJson(string $dsn, string $fromEmail, string $fromName, string $toEmail): self
    {
        $parsed = Dsn::fromString($dsn);
        $encryption = match (true) {
            $parsed->getScheme() === 'smtps' => 'ssl',
            $parsed->getOption('auto_tls') !== null && !filter_var($parsed->getOption('auto_tls'), FILTER_VALIDATE_BOOL) => 'none',
            $parsed->getPort() === null || $parsed->getPort() === 587 => 'tls',
            default => 'none', // ex. Mailpit en local (port 1025)
        };

        return new self(
            $parsed->getHost(),
            $parsed->getPort() ?? ($encryption === 'ssl' ? 465 : 587),
            $encryption,
            (string)$parsed->getUser(),
            (string)$parsed->getPassword(),
            $fromEmail,
            $fromName,
            $toEmail,
            $dsn,
        );
    }
}
