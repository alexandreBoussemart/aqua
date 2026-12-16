<?php

namespace App\Mqtt;

use App\Domain\Equipment;
use App\Domain\HomeAssistantMqtt as Ha;
use App\Repository\ConfigRepository;
use App\Repository\LogRepository;
use App\Repository\MeasureRepository;
use App\Repository\MqttConfigRepository;
use App\Repository\StatusRepository;
use App\Service\Dosing;
use App\Service\Feeding;
use App\Service\FilterRoller;
use App\Service\Relay;
use App\Service\Urgency;

/**
 * Logique du pont MQTT, sans réseau (testable) : états à publier et exécution des commandes reçues de Home
 * Assistant. Chaque commande passe par les mêmes services que l'interface (prises, nourrisseurs, filtre, pompes
 * doseuses) et est notée dans le journal (« Home Assistant : … »).
 */
class MqttBridge
{
    public function __construct(
        private readonly Relay $relay,
        private readonly StatusRepository $statuses,
        private readonly LogRepository $logs,
        private readonly Feeding $feeding,
        private readonly FilterRoller $roller,
        private readonly Dosing $dosing,
        private readonly ConfigRepository $config,
        private readonly MqttConfigRepository $mqttConfig,
        private readonly Urgency $urgency,
        private readonly MeasureRepository $measures,
    ) {
    }

    /** @return list<string> filtres d'abonnement */
    public static function subscriptions(): array
    {
        return [Ha::BASE . '/switch/+/set', Ha::BASE . '/button/+/press', Ha::HA_STATUS];
    }

    /**
     * Exécute une commande reçue. Renvoie le message noté dans le journal, ou null si le message est ignoré
     * (topic inconnu, entité non exposée, charge utile invalide).
     */
    public function handle(string $topic, string $payload): ?string
    {
        $payload = strtoupper(trim($payload));
        if (preg_match('#^' . preg_quote(Ha::BASE, '#') . '/switch/([a-z0-9_]+)/set$#', $topic, $m)) {
            if (!in_array($m[1], Ha::SWITCHES, true) || !in_array($payload, ['ON', 'OFF'], true)) {
                return null;
            }

            return $this->log($this->switch($m[1], $payload === 'ON'));
        }
        if (preg_match('#^' . preg_quote(Ha::BASE, '#') . '/button/([a-z0-9_]+)/press$#', $topic, $m)) {
            if (!isset(Ha::BUTTONS[$m[1]]) || $payload !== 'PRESS') {
                return null;
            }

            return $this->log($this->press($m[1]));
        }

        return null;
    }

    private function log(string $message): string
    {
        $message = 'Home Assistant : ' . $message;
        $this->logs->log($message);

        return $message;
    }

    private function switch(string $name, bool $on): string
    {
        $label = Equipment::relayLabel($name);
        $switch = Equipment::RELAYS[$name]['switch'] ?? null;
        if ($switch !== null) {
            // écumeur : comme le bouton de l'accueil, on bascule l'interrupteur, le cron allume la prise
            $this->statuses->set($switch, $on);
            if (!$on) {
                $this->relay->tryOff($name);
            }

            return sprintf('%s %s.', $label, $on ? 'en marche' : 'arrêté');
        }
        try {
            $this->relay->switch($name, $on ? 'on' : 'off');
        } catch (\Throwable $e) {
            return sprintf('%s : commande impossible (%s).', $label, $e->getMessage());
        }

        $masculine = in_array($name, ['chauffage', 'refuge_eclairage'], true); // les autres : « prise / pompe … »

        return sprintf('%s %s.', $label, $on ? ($masculine ? 'allumé' : 'allumée') : ($masculine ? 'éteint' : 'éteinte'));
    }

    private function press(string $key): string
    {
        $name = Ha::BUTTONS[$key]['name'];
        try {
            switch ($key) {
                case 'nourrir_poissons':
                case 'nourrir_coraux':
                    $settings = $this->mqttConfig->settings();
                    $coral = $key === 'nourrir_coraux';
                    $portions = $coral ? $settings['feed_portions_coraux'] : $settings['feed_portions'];
                    $seconds = $this->feeding->feed($portions, 'manuel', null, $coral ? Feeding::CORAL : Feeding::FISH);

                    return sprintf('%s : %d portion%s (%s s).', $name, $portions, $portions > 1 ? 's' : '', Dosing::ml($seconds));
                case 'changer_filtre':
                    return sprintf('%s : papier avancé (%s s).', $name, FilterRoller::seconds($this->roller->advanceManually()));
                default:
                    $seconds = (float)$this->config->getBounded('duree_amorcage_pompes');
                    $this->dosing->primeAll($seconds);

                    return sprintf('%s : les 3 pompes doseuses ont tourné %s s.', $name, Dosing::ml($seconds));
            }
        } catch (\Throwable $e) {
            return sprintf('%s : impossible (%s).', $name, $e->getMessage());
        }
    }

    /**
     * États à publier : topic => charge utile.
     * @return array<string, string>
     */
    public function states(): array
    {
        $states = [];
        $sockets = [];
        foreach ($this->relay->sockets() as $socket) {
            $sockets[$socket['name']] = $socket['on'];
        }
        $relays = null;
        foreach (Ha::SWITCHES as $name) {
            $on = $sockets[$name] ?? ($relays ??= $this->relay->states() ?? [])[$name] ?? null;
            if ($on !== null) {
                $states[Ha::switchStateTopic($name)] = $on ? 'ON' : 'OFF';
            }
        }
        $temperatures = [];
        foreach (['temperature_eau' => MeasureRepository::WATER_TEMPERATURE, 'temperature_air' => MeasureRepository::AIR_TEMPERATURE] as $key => $table) {
            $last = $this->measures->last($table);
            if ($last !== null) {
                $temperatures[$key] = round((float)$last['value'], 1);
                $states[Ha::sensorTopic($key)] = number_format($temperatures[$key], 1, '.', '');
            }
        }
        $report = $this->urgency->status();
        $report['speech'] = Urgency::speech($report['errors'], $report['tasks'], $temperatures['temperature_eau'] ?? null);
        $states[Ha::sensorTopic('etat')] = match ($report['level']) {
            'error' => 'Erreur',
            'task' => 'Tâches à faire',
            default => 'OK',
        };
        $states[Ha::sensorTopic('erreurs')] = (string)count($report['errors']);
        $states[Ha::sensorTopic('taches')] = (string)count($report['tasks']);
        $states[Ha::PROBLEM_TOPIC] = $report['level'] === 'error' ? 'ON' : 'OFF';
        $states[Ha::ATTRIBUTES_TOPIC] = json_encode(
            ['erreurs' => $report['errors'], 'taches' => $report['tasks'], 'phrase' => $report['speech']],
            JSON_UNESCAPED_UNICODE | JSON_UNESCAPED_SLASHES | JSON_THROW_ON_ERROR,
        );

        return $states;
    }
}
