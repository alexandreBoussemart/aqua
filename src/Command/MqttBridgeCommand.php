<?php

namespace App\Command;

use App\Domain\HomeAssistantMqtt as Ha;
use App\Mqtt\MqttBridge;
use App\Repository\MqttConfigRepository;
use PhpMqtt\Client\ConnectionSettings;
use PhpMqtt\Client\MqttClient;
use Symfony\Component\Console\Attribute\AsCommand;
use Symfony\Component\Console\Command\Command;
use Symfony\Component\Console\Input\InputInterface;
use Symfony\Component\Console\Output\OutputInterface;

/**
 * Pont MQTT permanent vers Home Assistant (conteneur mqtt) : découverte automatique des entités, états toutes les
 * 30 s (et juste après une commande), commandes reçues exécutées par MqttBridge. Réglages relus toutes les 30 s
 * (Configuration › Notifications) : changés ⇒ reconnexion ; désactivé ⇒ en attente. État du pont : var/state/mqtt.json.
 */
#[AsCommand('app:mqtt:bridge', 'Pont MQTT vers Home Assistant : entités, états et commandes vocales (processus permanent)')]
final class MqttBridgeCommand extends Command
{
    public const HEARTBEAT_FILE = 'var/mqtt.heartbeat';
    public const STATE_FILE = 'var/state/mqtt.json';
    /** un repas (attente de l'eau calme + marche) peut bloquer la boucle quelques minutes au plus */
    private const WATCHDOG_SECONDS = 420;
    private const STATES_EVERY = 30;
    private const SETTINGS_EVERY = 30;

    private bool $stop = false;
    /** @var list<array{string, string}> commandes reçues, exécutées hors du rappel de la bibliothèque */
    private array $queue = [];

    public function __construct(
        private readonly MqttBridge $bridge,
        private readonly MqttConfigRepository $settings,
        private readonly string $projectDir,
    ) {
        parent::__construct();
    }

    protected function execute(InputInterface $input, OutputInterface $output): int
    {
        foreach ([SIGTERM, SIGINT] as $signal) {
            pcntl_signal($signal, fn() => $this->stop = true);
        }
        pcntl_signal(SIGALRM, SIG_DFL); // boucle figée ⇒ processus tué, Docker le relance
        pcntl_async_signals(true);
        $output->writeln('Pont MQTT démarré');
        while (!$this->stop) {
            $this->beat();
            $settings = $this->settings->settings();
            if (!$settings['enabled'] || $settings['host'] === '') {
                $this->writeState(false, $settings['enabled'] ? 'Adresse du broker non renseignée' : 'Désactivé');
                $this->sleep(15);
                continue;
            }
            try {
                $this->session($settings, $output);
            } catch (\Throwable $e) {
                $this->writeState(false, $e->getMessage());
                $output->writeln('<error>' . $e->getMessage() . '</error>');
                $this->sleep(20);
            }
        }
        $output->writeln('Pont MQTT arrêté');

        return Command::SUCCESS;
    }

    /** @param array{enabled: bool, host: string, port: int, username: string, password: string, feed_portions: int, feed_portions_coraux: int} $settings */
    private function session(array $settings, OutputInterface $output): void
    {
        $client = new MqttClient($settings['host'], $settings['port'], 'myreefpi-' . substr(md5((string)gethostname()), 0, 8), MqttClient::MQTT_3_1_1);
        $connection = (new ConnectionSettings())
            ->setConnectTimeout(10)
            ->setSocketTimeout(5)
            ->setKeepAliveInterval(60)
            ->setLastWillTopic(Ha::AVAILABILITY)
            ->setLastWillMessage('offline')
            ->setLastWillQualityOfService(MqttClient::QOS_AT_LEAST_ONCE)
            ->setRetainLastWill(true);
        if ($settings['username'] !== '') {
            $connection = $connection->setUsername($settings['username'])->setPassword($settings['password']);
        }
        $client->connect($connection, true);
        $output->writeln(sprintf('Connecté à %s:%d', $settings['host'], $settings['port']));
        $this->announce($client);
        foreach (MqttBridge::subscriptions() as $filter) {
            $client->subscribe($filter, function (string $topic, string $message) {
                $this->queue[] = [$topic, $message];
            }, MqttClient::QOS_AT_LEAST_ONCE);
        }
        $this->writeState(true, null);
        $published = [];
        $lastStates = 0.0;
        $lastFull = microtime(true);
        $lastSettings = microtime(true);
        $hash = md5(serialize($settings));
        try {
            while (!$this->stop) {
                $this->beat();
                $client->loopOnce(microtime(true), true);
                $changed = false;
                while ($this->queue) {
                    [$topic, $message] = array_shift($this->queue);
                    if ($topic === Ha::HA_STATUS) {
                        if (trim($message) === 'online') {
                            $this->announce($client); // Home Assistant redémarré : découverte et états republiés
                            $published = [];
                        }
                        continue;
                    }
                    $result = $this->bridge->handle($topic, $message);
                    if ($result !== null) {
                        $output->writeln($result);
                        $this->writeState(true, null, $result);
                        $changed = true;
                    }
                }
                if ($changed || microtime(true) - $lastStates >= self::STATES_EVERY) {
                    $full = microtime(true) - $lastFull >= 300; // tout republier de temps en temps
                    if ($full) {
                        $lastFull = microtime(true);
                    }
                    foreach ($this->bridge->states() as $topic => $payload) {
                        // états retenus : Home Assistant les retrouve à son redémarrage
                        if ($full || ($published[$topic] ?? null) !== $payload) {
                            $client->publish($topic, $payload, MqttClient::QOS_AT_MOST_ONCE, true);
                            $published[$topic] = $payload;
                        }
                    }
                    $lastStates = microtime(true);
                }
                if (microtime(true) - $lastSettings >= self::SETTINGS_EVERY) {
                    $lastSettings = microtime(true);
                    if (md5(serialize($this->settings->settings())) !== $hash) {
                        $output->writeln('Réglages MQTT modifiés : reconnexion');
                        break;
                    }
                }
            }
            $client->publish(Ha::AVAILABILITY, 'offline', MqttClient::QOS_AT_LEAST_ONCE, true);
            $client->disconnect();
        } finally {
            $this->writeState(false, $this->stop ? 'Arrêté' : 'Reconnexion…');
        }
    }

    private function announce(MqttClient $client): void
    {
        foreach (Ha::legacyCleanup() as $topic => $empty) {
            $client->publish($topic, $empty, MqttClient::QOS_AT_LEAST_ONCE, true);
        }
        foreach (Ha::discovery('MyReefPi') as $topic => $config) {
            $client->publish($topic, $config, MqttClient::QOS_AT_LEAST_ONCE, true);
        }
        $client->publish(Ha::AVAILABILITY, 'online', MqttClient::QOS_AT_LEAST_ONCE, true);
    }

    private function beat(): void
    {
        pcntl_alarm(self::WATCHDOG_SECONDS);
        @touch($this->projectDir . '/' . self::HEARTBEAT_FILE);
    }

    private function sleep(int $seconds): void
    {
        for ($i = 0; $i < $seconds && !$this->stop; $i++) {
            $this->beat();
            sleep(1);
        }
    }

    private function writeState(bool $connected, ?string $error, ?string $lastCommand = null): void
    {
        $file = $this->projectDir . '/' . self::STATE_FILE;
        $previous = json_decode((string)@file_get_contents($file), true);
        $state = [
            'connected' => $connected,
            'error' => $error,
            'updated_at' => date('c'),
            'last_command' => $lastCommand ?? (is_array($previous) ? ($previous['last_command'] ?? null) : null),
            'last_command_at' => $lastCommand !== null ? date('c') : (is_array($previous) ? ($previous['last_command_at'] ?? null) : null),
        ];
        @mkdir(\dirname($file), 0775, true);
        @file_put_contents($file, json_encode($state, JSON_UNESCAPED_UNICODE | JSON_PRETTY_PRINT));
    }
}
