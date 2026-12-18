<?php

namespace App\Service;

use App\Config\AppConfig;
use Symfony\Component\Process\Process;

/**
 * Sauvegarde (var/backup/dump_<base>_<date>.zip) : dump SQL de la base + fichiers de configuration absents de git
 * (config/ dans le zip : config.json, docker/pi/pi.env, et gpio.json pour le brochage du moment) ; les sauvegardes
 * de plus de KEEP_DAYS jours sont supprimées.
 */
final class Backup
{
    public const KEEP_DAYS = 30;
    /** chemins relatifs à la racine du projet, rangés dans config/ du zip (ceux qui n'existent pas sont ignorés) */
    public const CONFIG_FILES = ['docker/pi/pi.env', 'config/gpio.json'];

    public function __construct(
        private readonly AppConfig $config,
        private readonly string $varDir,
        private readonly string $projectDir = '',
        private readonly string $configFile = '',
    ) {
    }

    /** @return array<string, string> nom dans le zip => fichier, pour les fichiers de configuration présents */
    public function configFiles(): array
    {
        $files = [];
        if ($this->configFile !== '' && is_file($this->configFile)) {
            $files['config/config.json'] = $this->configFile;
        }
        foreach (self::CONFIG_FILES as $relative) {
            $path = $this->projectDir . '/' . $relative;
            if ($this->projectDir !== '' && is_file($path)) {
                $files['config/' . basename($relative)] = $path;
            }
        }

        return $files;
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
        foreach ($this->configFiles() as $name => $path) {
            $zip->addFile($path, $name);
        }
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
