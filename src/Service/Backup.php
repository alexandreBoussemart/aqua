<?php

namespace App\Service;

use App\Config\AppConfig;
use Symfony\Component\Process\Process;

/** Dump SQL compressé de la base (var/backup/dump_<base>_<date>.zip) ; les sauvegardes de plus de KEEP_DAYS jours sont supprimées. */
final class Backup
{
    public const KEEP_DAYS = 30;

    public function __construct(private readonly AppConfig $config, private readonly string $varDir)
    {
    }

    public function dump(): string
    {
        $db = $this->config->database();
        $dir = $this->varDir . '/backup';
        if (!is_dir($dir)) {
            mkdir($dir, 0775, true);
        }
        $base = sprintf('%s/dump_%s_%s', $dir, $db['database'], date('Ymd-H\hi'));

        $binary = (new Process(['sh', '-c', 'command -v mariadb-dump || command -v mysqldump']))->mustRun()->getOutput();
        $process = new Process(
            [trim($binary), '--host=' . $db['host'], '--user=' . $db['user'], '--single-transaction', '--routines', '--result-file=' . $base . '.sql', '--databases', $db['database']],
            null,
            ['MYSQL_PWD' => $db['passwd']]
        );
        $process->setTimeout(600)->mustRun();

        $zip = new \ZipArchive();
        if ($zip->open($base . '.zip', \ZipArchive::CREATE | \ZipArchive::OVERWRITE) !== true) {
            throw new \RuntimeException('Impossible de créer ' . $base . '.zip');
        }
        $zip->addFile($base . '.sql', basename($base . '.sql'));
        $zip->close();
        unlink($base . '.sql');
        $this->prune($dir);

        return $base . '.zip';
    }

    /** Supprime les sauvegardes plus anciennes que KEEP_DAYS jours (la carte SD du Pi ne se remplit pas). @return int nombre supprimé */
    public function prune(string $dir, ?int $now = null): int
    {
        $limit = ($now ?? time()) - self::KEEP_DAYS * 86400;
        $removed = 0;
        foreach (glob($dir . '/dump_*.zip') ?: [] as $file) {
            if (filemtime($file) < $limit && unlink($file)) {
                $removed++;
            }
        }

        return $removed;
    }
}
