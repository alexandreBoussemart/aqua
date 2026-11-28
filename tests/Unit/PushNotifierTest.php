<?php

namespace App\Tests\Unit;

use App\Domain\AlertLevels;
use App\Mail\PushNotifier;
use App\Repository\LogRepository;
use App\Repository\PushConfigRepository;
use Doctrine\DBAL\Connection;
use Doctrine\DBAL\DriverManager;
use PHPUnit\Framework\TestCase;

/** Notifications iPhone (ntfy) : seuil de criticité, priorités, retour à la normale, erreurs. */
final class PushNotifierTest extends TestCase
{
    private Connection $db;
    private PushConfigRepository $config;
    /** @var list<array{url: string, headers: array<string, string>, payload: array<string, mixed>}> */
    private array $sent = [];
    private int $status = 200;

    protected function setUp(): void
    {
        $this->db = DriverManager::getConnection(['driver' => 'pdo_sqlite', 'memory' => true]);
        $this->db->executeStatement("CREATE TABLE core_config_push (id INTEGER PRIMARY KEY, enabled INT NOT NULL DEFAULT 0, server TEXT NOT NULL DEFAULT 'https://ntfy.sh', topic TEXT NOT NULL DEFAULT '', token TEXT NOT NULL DEFAULT '', min_level TEXT NOT NULL DEFAULT 'info', updated_at TEXT)");
        $this->db->executeStatement('CREATE TABLE core_config_alert_level (source TEXT PRIMARY KEY, level TEXT NOT NULL, updated_at TEXT)');
        $this->db->executeStatement('CREATE TABLE log (id INTEGER PRIMARY KEY, message TEXT, created_at TEXT DEFAULT CURRENT_TIMESTAMP)');
        $this->config = new PushConfigRepository($this->db);
        $this->config->save(['enabled' => true, 'server' => 'https://ntfy.exemple/', 'topic' => 'aqua-secret', 'token' => '', 'min_level' => 'importante']);
    }

    private function notifier(): PushNotifier
    {
        return new PushNotifier($this->config, new LogRepository($this->db), function (string $url, array $headers, string $body) {
            $this->sent[] = ['url' => $url, 'headers' => $headers, 'payload' => json_decode($body, true)];

            return [$this->status, $this->status === 200 ? '{}' : '{"error":"refusé"}'];
        });
    }

    public function testCriticalAlertIsUrgent(): void
    {
        self::assertTrue($this->notifier()->notify('osmolateur', 'Osmolateur', 'Osmolateur - ERREUR - niveau trop haut'));
        $sent = $this->sent[0];
        self::assertSame('https://ntfy.exemple', $sent['url']);
        self::assertSame(['topic' => 'aqua-secret', 'title' => 'Osmolateur', 'message' => 'Osmolateur - ERREUR - niveau trop haut', 'priority' => 5, 'tags' => ['rotating_light', 'aquarium']], $sent['payload']);
        self::assertArrayNotHasKey('Authorization', $sent['headers']);
    }

    public function testThresholdFiltersLowerLevels(): void
    {
        $notifier = $this->notifier();
        self::assertFalse($notifier->notify('rappels', 'Rappel', 'changement d\'eau'), 'info < importante');
        self::assertFalse($notifier->notify('rapport', 'Rapport', 'OK'), 'rapport (info par défaut) < importante');
        self::assertTrue($notifier->notify('cuve_osmose', 'Cuve', 'niveau bas'));
        self::assertSame(4, $this->sent[0]['payload']['priority']);
        self::assertCount(1, $this->sent);
    }

    public function testConfiguredLevelOverridesDefault(): void
    {
        $this->config->setLevel('rappels', 'critique');
        $this->config->setLevel('osmolateur', 'aucune');
        self::assertTrue($this->notifier()->notify('rappels', 'Rappel', 'x'));
        self::assertFalse($this->notifier()->notify('osmolateur', 'Osmolateur', 'x'));
        self::assertSame(5, $this->sent[0]['payload']['priority']);
    }

    public function testDefaultsSendEverythingFromInfo(): void
    {
        $this->db->executeStatement('DELETE FROM core_config_push');
        $this->db->executeStatement("INSERT INTO core_config_push (id, enabled, topic) VALUES (1, 1, 'aqua-secret')");
        self::assertSame('info', $this->config->settings()['min_level'], 'seuil par défaut : info');
        self::assertTrue($this->notifier()->notify('rapport', 'Rapport de 8 h', 'Tout est OK'));
        self::assertSame(3, $this->sent[0]['payload']['priority'], 'rapport de 8 h : info par défaut');
        $this->config->setLevel('rapport', 'aucune');
        self::assertFalse($this->notifier()->notify('rapport', 'Rapport de 8 h', 'Tout est OK'), 'aucune : jamais');
    }

    public function testRecoveryIsLowPriority(): void
    {
        $this->notifier()->notify('temperature', 'Température', 'Temperature - OK', true);
        self::assertSame([AlertLevels::RECOVERY_PRIORITY, ['white_check_mark', 'aquarium']], [$this->sent[0]['payload']['priority'], $this->sent[0]['payload']['tags']]);
    }

    public function testDisabledOrWithoutTopicSendsNothing(): void
    {
        $this->config->save(['enabled' => false, 'server' => 'https://ntfy.sh', 'topic' => 'aqua-secret', 'token' => '', 'min_level' => 'info']);
        self::assertFalse($this->notifier()->notify('osmolateur', 'O', 'x'));
        $this->config->save(['enabled' => true, 'server' => 'https://ntfy.sh', 'topic' => '', 'token' => '', 'min_level' => 'info']);
        self::assertFalse($this->notifier()->notify('osmolateur', 'O', 'x'));
        self::assertSame([], $this->sent);
    }

    public function testTokenAndServerErrorAreHandled(): void
    {
        $this->config->save(['enabled' => true, 'server' => 'https://ntfy.sh', 'topic' => 'aqua-secret', 'token' => 'tk_abc', 'min_level' => 'info']);
        $this->status = 403;
        self::assertFalse($this->notifier()->notify('osmolateur', 'O', 'x'), 'erreur : pas d\'exception');
        self::assertSame('Bearer tk_abc', $this->sent[0]['headers']['Authorization']);
        self::assertStringContainsString('Notification iPhone - ERREUR - ntfy a répondu 403', (string)$this->db->fetchOne('SELECT message FROM log'));
    }

    public function testSourceForPath(): void
    {
        self::assertSame('controles', AlertLevels::sourceForPath('controle_osmolateur'));
        self::assertSame('cuve_osmose', AlertLevels::sourceForPath('cuve_osmose'));
        self::assertSame('systeme', AlertLevels::sourceForPath('inconnu'));
    }

    public function testEveryEquipmentStateHasASource(): void
    {
        foreach (['osmolateur', 'ecumeur', 'bailling', 'temperature', 'cuve_osmose', 'filtre_rouleau', 'chauffage'] as $path) {
            self::assertArrayHasKey(AlertLevels::sourceForPath($path), AlertLevels::SOURCES);
            self::assertSame($path, AlertLevels::sourceForPath($path), "$path : source dédiée");
        }
    }
}
