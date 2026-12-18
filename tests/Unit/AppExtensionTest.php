<?php

namespace App\Tests\Unit;

use App\Asset\MtimeVersionStrategy;
use App\Twig\AppExtension;
use PHPUnit\Framework\TestCase;

final class AppExtensionTest extends TestCase
{
    public function testMailHtmlKeepsFormattingAndStyle(): void
    {
        self::assertSame(
            '<p style="color: red; text-transform: uppercase">Espace disque</p>',
            AppExtension::mailHtml("<p style='color: red; text-transform: uppercase'>Espace disque</p>"),
        );
        self::assertSame('<ul><li><b>a</b><br></li></ul>', AppExtension::mailHtml('<ul><li><b>a</b><br/></li></ul>'));
    }

    public function testMailHtmlRemovesScriptsAndEventAttributes(): void
    {
        self::assertSame('<span>x</span>alert(1)', AppExtension::mailHtml('<span onmouseover="alert(1)">x</span><script>alert(1)</script>'));
        self::assertSame('<p>y</p>', AppExtension::mailHtml('<p style="background: url(javascript:alert(1))" onclick="x()">y</p>'));
        self::assertSame('<p style="a&quot;b">z</p>', AppExtension::mailHtml("<p style='a\"b'>z</p>"));
        self::assertSame('lien', AppExtension::mailHtml('<a href="javascript:alert(1)">lien</a>'));
    }

    public function testAssetVersionFollowsModificationDate(): void
    {
        $dir = sys_get_temp_dir() . '/aqua-asset-' . uniqid();
        mkdir($dir . '/public/build', 0777, true);
        file_put_contents($dir . '/public/build/a.css', 'a');
        touch($dir . '/public/build/a.css', 1700000000);
        $strategy = new MtimeVersionStrategy($dir);

        self::assertSame('build/a.css?v=' . base_convert('1700000000', 10, 36), $strategy->applyVersion('build/a.css'));
        self::assertSame('build/absent.css', $strategy->applyVersion('build/absent.css'));
        unlink($dir . '/public/build/a.css');
        rmdir($dir . '/public/build');
        rmdir($dir . '/public');
        rmdir($dir);
    }
}
