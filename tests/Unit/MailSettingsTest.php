<?php

namespace App\Tests\Unit;

use App\Mail\MailSettings;
use PHPUnit\Framework\TestCase;

final class MailSettingsTest extends TestCase
{
    private static function settings(string $encryption = 'tls', int $port = 587, string $user = 'moi@gmail.com', string $password = 'p@ss:w/d', string $to = 'a@x.fr'): MailSettings
    {
        return new MailSettings('smtp.gmail.com', $port, $encryption, $user, $password, 'aqua@gmail.com', 'Aquarium', $to);
    }

    public function testDsnByEncryption(): void
    {
        self::assertSame('smtp://moi%40gmail.com:p%40ss%3Aw%2Fd@smtp.gmail.com:587?require_tls=true', self::settings()->dsn());
        self::assertSame('smtps://moi%40gmail.com:p%40ss%3Aw%2Fd@smtp.gmail.com:465', self::settings('ssl', 465)->dsn());
        self::assertSame('smtp://smtp.gmail.com:25?auto_tls=false', self::settings('none', 25, '', '')->dsn());
    }

    public function testRecipients(): void
    {
        self::assertSame(['a@x.fr', 'b@y.fr'], self::settings(to: ' a@x.fr , b@y.fr; ')->recipients());
    }

    public function testErrors(): void
    {
        self::assertSame([], self::settings()->errors());
        self::assertCount(1, self::settings(to: 'a@x.fr, pas-une-adresse')->errors());
        self::assertCount(1, self::settings(to: '')->errors());
        self::assertCount(1, self::settings('xxx')->errors());
        self::assertCount(1, self::settings(port: 0)->errors());
        self::assertNotSame([], (new MailSettings('smtp.x.fr/../', 587, 'tls', '', '', 'a@x.fr', '', 'a@x.fr'))->errors());
    }

    public function testFromJsonKeepsOriginalDsn(): void
    {
        $local = MailSettings::fromJson('smtp://mailpit:1025?verify_peer=0', 'pi@aqua.test', '', 'local@aqua.test');
        self::assertSame(['mailpit', 1025, 'none'], [$local->host, $local->port, $local->encryption]);
        self::assertSame('smtp://mailpit:1025?verify_peer=0', $local->dsn());

        $gmail = MailSettings::fromJson('smtps://moi%40gmail.com:secret@smtp.gmail.com:465', 'moi@gmail.com', 'Aqua', 'a@x.fr');
        self::assertSame(['ssl', 465, 'moi@gmail.com', 'secret'], [$gmail->encryption, $gmail->port, $gmail->username, $gmail->password]);
        self::assertSame('tls', MailSettings::fromJson('smtp://u:p@smtp.gmail.com:587', 'a@x.fr', '', 'a@x.fr')->encryption);
    }
}
