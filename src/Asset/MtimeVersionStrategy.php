<?php

namespace App\Asset;

use Symfony\Component\Asset\VersionStrategy\VersionStrategyInterface;

/**
 * Version des fichiers de public/ = date de modification (asset('build/css/reef.min.css') → …?v=…) :
 * Apache peut les mettre en cache un an (myreefpi.conf), un fichier modifié change d'adresse au déploiement suivant.
 */
final class MtimeVersionStrategy implements VersionStrategyInterface
{
    /** @var array<string, string> */
    private array $versions = [];

    public function __construct(private readonly string $projectDir)
    {
    }

    public function getVersion(string $path): string
    {
        return $this->versions[$path] ??= (string)base_convert((string)(@filemtime($this->projectDir . '/public/' . ltrim($path, '/')) ?: 0), 10, 36);
    }

    public function applyVersion(string $path): string
    {
        $version = $this->getVersion($path);

        return $version === '0' ? $path : $path . (str_contains($path, '?') ? '&' : '?') . 'v=' . $version;
    }
}
