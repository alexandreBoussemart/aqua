<?php

namespace App\Service;

use App\Repository\ConfigRepository;
use App\Repository\MeasureRepository as M;

/** Graphiques des dernières 24 h (dashboard, monitoring) et de l'appoint d'eau osmosée. */
final class Charts
{
    public function __construct(private readonly M $measures, private readonly ConfigRepository $config, private readonly Evaporation $evaporation)
    {
    }

    /**
     * Appoint d'eau osmosée par jour sur 30 jours (évaporation) : litres, ou secondes de pompe si le débit est inconnu.
     * @return array<string, mixed>
     */
    public function evaporation(): array
    {
        $data = $this->evaporation->chart(new \DateTimeImmutable('yesterday')); // la journée en cours est incomplète
        $median = $data['median'];
        $max = max([1.0, ...array_column($data['rows'], 'value'), ($median ?? 0) * Evaporation::HIGH_FACTOR]);

        return ChartBuilder::build('graph_evaporation', 'Appoint', $data['unit'], $data['rows'], [
            'ideal' => $median,
            'max' => $median !== null && $median > 0 ? $median * Evaporation::HIGH_FACTOR : null,
        ], 0, $max * 1.1, true) + ['limitLabels' => ['ideal' => 'habituel', 'max' => 'anormal']];
    }

    /** @return array<string, mixed> */
    public function waterTemperature(): array
    {
        return ChartBuilder::build('graph_temperature_eau', 'Température eau', '°C', $this->last24h(M::WATER_TEMPERATURE), [
            'min' => $this->config->getFloat('temperature_min'),
            'ideal' => 25.0,
            'max' => $this->config->getFloat('temperature_max'),
        ], 21, 29);
    }

    /** @return array<string, mixed> */
    public function airTemperature(): array
    {
        return ChartBuilder::build('graph_temperature_air', 'Température air', '°C', $this->last24h(M::AIR_TEMPERATURE), [
            'min' => 15.0,
            'max' => 25.0,
        ], 12, 28);
    }

    /** @return array<string, mixed> */
    public function cpuTemperature(): array
    {
        return ChartBuilder::build('graph_temperature_rpi', 'Température raspberry', '°C', $this->last24h(M::CPU_TEMPERATURE), [
            'warn' => 40.0,
            'max' => 55.0,
        ], 25, 65);
    }

    /** @return list<array<string, mixed>> */
    private function last24h(string $table): array
    {
        return $this->measures->between($table, new \DateTimeImmutable('-1 day'), new \DateTimeImmutable());
    }
}
