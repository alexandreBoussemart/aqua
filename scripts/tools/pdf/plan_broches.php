<?php
// Plan des 40 broches du Raspberry Pi 4 (page 3 de notices/fiche-de-soudure-gx12.pdf) : GpioWiring, Connectors, gpio.json.
// Lancé par scripts/tools/pdf/build.sh (make notices) dans le conteneur web : php plan_broches.php <racine> <sortie.html>
$root = $argv[1];
require $root . '/vendor/autoload.php';

use App\Domain\Connectors;
use App\Domain\Equipment;
use App\Domain\GpioWiring;

$config = json_decode((string)file_get_contents($root . '/config/gpio.json'), true, flags: JSON_THROW_ON_ERROR);
$h = fn(?string $s) => htmlspecialchars((string)$s);

// connecteur GX-12 de la façade où sort chaque entrée (nom gpio.json) ou broche physique (sondes, I²C…)
$gx = []; $gxShort = [];
foreach (Connectors::all($config) as $c) {
    foreach (Connectors::CONNECTORS[$c['key']]['pins'] as $i => [$kind, $name, $physical]) {
        $k = $name ?? ($physical !== null ? 'p' . $physical : null);
        if ($k !== null && !isset($gx[$k])) {
            $gx[$k] = sprintf('GX-12 n° %d « %s » broche %d', $c['number'], $c['label'], $i + 1);
            $gxShort[$k] = sprintf('GX-12 n° %d broche %d', $c['number'], $i + 1);
        }
    }
}

// connecteurs GX-12 par clé (numéro + libellé)
$byKey = [];
foreach (Connectors::all($config) as $c) {
    $byKey[$c['key']] = sprintf('n° %d', $c['number']);
}
// où va chaque broche
$dest = function (int $pin) use ($config, $gx, $gxShort, $byKey): string {
    $conn = GpioWiring::CONNECTIONS[$pin] ?? null;
    if ($conn === null) {
        return '';
    }
    if (isset(GpioWiring::SENSOR_GROUNDS[$pin])) {
        return 'GX-12 ' . implode(' et ', array_map(fn($k) => $byKey[$k], GpioWiring::SENSOR_GROUNDS[$pin]['connectors'])) . ' · fil direct';
    }
    if ($pin === GpioWiring::POWER_GROUND) {
        return 'rallonges (GX-12 n° 7 et 8), module 8 relais, alim 5 V';
    }
    $name = $conn['gpio'] ?? null;
    if ($name !== null && isset($config['inputs'][$name])) {
        return ($gxShort[$name] ?? '') . ' · masse broche ' . GpioWiring::sensorGround($name);
    }
    if ($name !== null && isset($config['relays'][$name])) {
        $n = $config['relays'][$name]['n'];
        return $n >= 8
            ? sprintf('module 8 relais · IN%d (K%d)', $n - 7, $n - 7)
            : sprintf('rallonge %d · IN du relais %d', $n <= 5 ? 1 : 2, $n);
    }
    return $gx[$name ?? ''] ?? $gx['p' . $pin] ?? '';
};

$colors = [
    GpioWiring::TYPE_POWER_3V3 => '#F59F00', GpioWiring::TYPE_POWER_5V => '#E03131', GpioWiring::TYPE_GROUND => '#212529',
    GpioWiring::TYPE_ONEWIRE => '#7048E8', GpioWiring::TYPE_SENSOR => '#2F9E44', GpioWiring::TYPE_RELAY => '#1C7ED6',
    GpioWiring::TYPE_I2C => '#0CA678', GpioWiring::TYPE_GPIO => '#ADB5BD',
];
$label = function (array $p): string {
    $c = $p['connection'];
    if ($c === null) {
        return $p['type'] === GpioWiring::TYPE_GPIO ? '<span class="free">libre</span>' : '';
    }
    $prio = GpioWiring::groundPriority($p['number']);
    if ($prio !== null) {
        return sprintf('<span class="prio">%d</span> %s', $prio, $c['label']);
    }
    if ($p['number'] === GpioWiring::POWER_GROUND) {
        return '<span class="prio pw">⚡</span> ' . $c['label'];
    }
    return $c['label'];
};

ob_start();
?><!DOCTYPE html>
<html lang="fr"><head><meta charset="utf-8"><title>Raspberry Pi 4 : plan des broches</title>
<style>
@page { size: A4; margin: 10mm 9mm; }
* { box-sizing: border-box; }
body { font-family: -apple-system, "Helvetica Neue", Arial, sans-serif; font-size: 8.2pt; color: #111; margin: 0; }
h1 { font-size: 17pt; margin: 0 0 1mm; }
.sub { color: #555; margin: 0 0 2.5mm; }
.legend { display: flex; flex-wrap: wrap; gap: 1.2mm 4mm; margin: 0 0 2.5mm; padding: 0; list-style: none; }
.legend li { display: flex; align-items: center; gap: 1.5mm; }
.dot { display: inline-block; width: 4mm; height: 4mm; border-radius: 50%; border: 0.3mm solid #000; }
table { width: 100%; border-collapse: collapse; }
td { padding: 0.45mm 1.2mm; vertical-align: middle; border-bottom: 0.2mm solid #e5e5e5; height: 7.5mm; }
td.l { text-align: right; width: 40%; }
td.r { text-align: left; width: 40%; }
td.nm { width: 21mm; font-weight: 700; white-space: nowrap; }
td.nm.l2 { text-align: right; }
td.hdr { width: 19mm; background: #1f3b2c; text-align: center; padding: 0.3mm 1mm; white-space: nowrap; }
.pin { margin: 0 0.4mm; display: inline-flex; align-items: center; justify-content: center; width: 6.8mm; height: 6.8mm; border-radius: 50%; color: #fff; font-weight: 700; font-size: 8.5pt; border: 0.4mm solid #000; }
.pin.sq { border-radius: 1mm; }
.dst { color: #555; font-size: 7.4pt; }
.free { color: #999; font-style: italic; }
.prio { display: inline-flex; align-items: center; justify-content: center; min-width: 4.2mm; height: 4.2mm; border-radius: 1mm; background: #212529; color: #fff; font-size: 7pt; font-weight: 700; margin-right: 0.8mm; vertical-align: 0.2mm; }
.prio.pw { background: #E03131; }
div.gnd { display: flex; flex-wrap: wrap; gap: 0.8mm 4.5mm; margin: 0.8mm 0 0.3mm; } div.gnd > span { white-space: nowrap; }
.what { font-weight: 600; }
.orient { display: flex; gap: 5mm; align-items: center; margin: 0 0 2.5mm; }
.note { border: 0.4mm solid #E8590C; background: #FFF4E6; padding: 1.8mm 3mm; border-radius: 2mm; margin: 2.5mm 0 0; }
.note ul { margin: 0.5mm 0 0; padding-left: 5mm; } .note li { margin: 0.4mm 0; }
code { font-family: Menlo, monospace; font-size: 7.6pt; background: #f1f3f5; padding: 0 1mm; border-radius: 0.8mm; }
</style></head><body>
<h1>Raspberry Pi 4 : plan des broches (MyReefPi)</h1>
<p class="sub">Connecteur GPIO de 40 broches vu de dessus, carte posée les ports USB / Ethernet vers le bas de la page. Branchements d'après <code>config/gpio.json</code> (numéros GPIO en BCM).</p>
<div class="orient">
<svg width="50mm" height="24mm" viewBox="0 0 124 60" font-family="Helvetica" font-size="5">
  <rect x="1" y="1" width="122" height="58" rx="4" fill="#2b8a3e" stroke="#111"/>
  <rect x="14" y="4" width="64" height="10" fill="#111"/>
  <?php for ($i = 0; $i < 20; $i++): ?><circle cx="<?= 16.2 + $i * 3.15 ?>" cy="6.8" r="1" fill="#e9c46a"/><circle cx="<?= 16.2 + $i * 3.15 ?>" cy="11.2" r="1" fill="#e9c46a"/><?php endfor ?>
  <rect x="14.9" y="9.9" width="2.6" height="2.6" fill="none" stroke="#ff6f61" stroke-width="0.7"/>
  <text x="10" y="13" text-anchor="end" fill="#fff">1</text>
  <text x="81" y="8.5" fill="#fff">2 … 40</text>
  <rect x="98" y="20" width="25" height="12" fill="#adb5bd" stroke="#111"/><text x="110" y="27.5" text-anchor="middle">USB</text>
  <rect x="98" y="34" width="25" height="12" fill="#adb5bd" stroke="#111"/><text x="110" y="41.5" text-anchor="middle">USB</text>
  <rect x="98" y="47" width="25" height="11" fill="#adb5bd" stroke="#111"/><text x="110" y="54" text-anchor="middle">Ethernet</text>
  <text x="50" y="38" text-anchor="middle" fill="#fff" font-size="7">Pi 4</text>
</svg>
<div><b>Broche 1</b> : pastille carrée, au coin opposé aux ports USB / Ethernet (repère rouge).<br>
Rangée intérieure (côté carte) = broches impaires 1 à 39 ; rangée du bord = broches paires 2 à 40.<br>
Dans le tableau : impaires à gauche, paires à droite, comme sur le connecteur.</div>
</div>
<ul class="legend">
<?php foreach (GpioWiring::TYPE_LABELS as $t => $l): ?><li><span class="dot" style="background:<?= $colors[$t] ?>"></span><?= $h($l) ?></li><?php endforeach ?>
<li><span class="dot" style="background:<?= $colors[GpioWiring::TYPE_GPIO] ?>"></span>GPIO libre</li>
</ul>
<table>
<?php foreach (GpioWiring::rows() as $row): $L = $row['left']; $R = $row['right']; ?>
<tr>
  <td class="l"><div class="what"><?= $label($L) ?></div><div class="dst"><?= $h($dest($L['number'])) ?></div></td>
  <td class="nm l2"><?= $h($L['name']) ?></td>
  <td class="hdr"><span class="pin<?= $L['number'] === 1 ? ' sq' : '' ?>" style="background:<?= $colors[$L['type']] ?>"><?= $L['number'] ?></span>
      <span class="pin" style="background:<?= $colors[$R['type']] ?>"><?= $R['number'] ?></span></td>
  <td class="nm"><?= $h($R['name']) ?></td>
  <td class="r"><div class="what"><?= $label($R) ?></div><div class="dst"><?= $h($dest($R['number'])) ?></div></td>
</tr>
<?php endforeach ?>
</table>
<div class="note"><b>À savoir</b><ul>
<li><b>Jamais de 5 V sur une broche GPIO</b> (3,3 V maximum) ; les broches 2 et 4 (5 V) ne servent pas : modules relais alimentés par le convertisseur 5 V, masse commune avec le Pi (broche 39).</li>
<li><b>Masses (GND) : un fil direct par connecteur de capteur</b>, pas de bornier de masse commun (moins de parasites sur les entrées). 7 GND pour les capteurs, par priorité (<span class="prio">1</span> à <span class="prio">7</span> : si une broche manque, ce sont les derniers qui partagent), la 8e pour l'alimentation des relais :
<div class="gnd"><?php foreach (GpioWiring::SENSOR_GROUNDS as $pin => $g): ?><span><span class="prio"><?= GpioWiring::groundPriority($pin) ?></span> <?= $h($g['label']) ?> → <b><?= $pin ?></b></span><?php endforeach ?>
<span><span class="prio pw">⚡</span> Modules relais → <b><?= GpioWiring::POWER_GROUND ?></b></span></div></li>
<li>Capteurs de niveau : contact entre la broche du signal et sa masse (tirage interne au 3,3 V). Sondes DS18B20 : résistance de 4,7 kΩ entre 3,3 V (broche 1) et DATA (broche 7).</li>
<li><code>/boot/firmware/config.txt</code> : <?php foreach (GpioWiring::bootConfig($config['relays']) as $line): ?><code><?= $h($line) ?></code> <?php endforeach ?><code>force_eeprom_read=0</code> <code>enable_uart=0</code> <code>dtparam=spi=off</code> <code>dtoverlay=w1-gpio</code></li>
</ul></div>
</body></html>
<?php
file_put_contents($argv[2], ob_get_clean());
