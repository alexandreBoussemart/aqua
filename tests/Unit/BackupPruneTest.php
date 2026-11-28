<?php

namespace App\Tests\Unit;

use App\Config\AppConfig;
use App\Service\Backup;
use PHPUnit\Framework\TestCase;

final class BackupPruneTest extends TestCase
{
    public function testOnlyBackupsOlderThan30DaysAreRemoved(): void
    {
        $dir = sys_get_temp_dir() . '/aqua-backup-' . bin2hex(random_bytes(4));
        mkdir($dir);
        $now = time();
        foreach (['old' => 31, 'recent' => 29] as $name => $days) {
            touch("$dir/dump_aqua_$name.zip", $now - $days * 86400);
        }
        touch("$dir/autre.zip", $now - 90 * 86400);

        $backup = new Backup(new AppConfig($dir . '/absent.json'), $dir);
        self::assertSame(1, $backup->prune($dir, $now));
        self::assertFileDoesNotExist("$dir/dump_aqua_old.zip");
        self::assertFileExists("$dir/dump_aqua_recent.zip");
        self::assertFileExists("$dir/autre.zip", 'seuls les dump_*.zip sont concernés');
        exec('rm -rf ' . escapeshellarg($dir));
    }
}
