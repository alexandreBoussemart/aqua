<?php
// Fiche de soudure des connecteurs GX-12 (pages 1-2 de notices/fiche-de-soudure-gx12.pdf), à partir de App\Domain\Connectors.
// Lancé par scripts/tools/pdf/build.sh (make notices) dans le conteneur web : php fiche_soudure.php <racine> <sortie.html>
$root = $argv[1];
require $root . '/vendor/autoload.php';

use App\Domain\Connectors;

$config = json_decode((string)file_get_contents($root . '/config/gpio.json'), true, flags: JSON_THROW_ON_ERROR);
$connectors = Connectors::all($config);
$lookalikes = Connectors::lookalikes($connectors);

// relais : connecteur et broche où sort chaque relais
$where = []; $broches = [];
foreach ($connectors as $c) foreach (Connectors::CONNECTORS[$c['key']]['pins'] as $i => $def) {
    if (in_array($def[0], [Connectors::SW12, Connectors::RELAY], true)) $broches[$def[1]] = [$c, [...($broches[$def[1]][1] ?? []), $i + 1]];
}
// un relais peut sortir sur plusieurs broches d'un même connecteur (refuge : éclairage + ventilateur)
foreach ($broches as $name => [$c, $n]) $where[$name] = sprintf('<span class="num s">%d</span> %s · %s %s', $c['number'], htmlspecialchars($c['label']),
    count($n) > 1 ? 'broches' : 'broche', count($n) > 1 ? implode(', ', array_slice($n, 0, -1)) . ' et ' . end($n) : $n[0]);
$box = []; $ext = [];
$canal = []; foreach (range(8, 15) as $i => $n) $canal[$n] = sprintf('IN%d · relais K%d', $i + 1, $i + 1);
foreach ($config['relays'] as $name => $r) {
    $row = ['n' => $r['n'], 'label' => App\Domain\Equipment::relayLabel($name), 'bcm' => $r['pin'], 'phys' => App\Domain\GpioWiring::physicalPin($r['pin']),
        'cx' => $where[$name], 'watchdog' => $r['watchdog'] ?? null, 'contact' => $r['contact']];
    if (($r['circuit'] ?? '') === '12v') { $row['module'] = $canal[$r['n']]; $box[] = $row; }
    else { $row['module'] = 'rallonge ' . ($r['n'] <= 5 ? 1 : 2) . ' · prise ' . $r['n']; $ext[] = $row; }
}
usort($box, fn($a, $b) => $a['n'] <=> $b['n']); usort($ext, fn($a, $b) => $a['n'] <=> $b['n']);
$h = fn($s) => htmlspecialchars((string)$s, ENT_QUOTES);

// face GX-12 ; $mirror : vue arrière (côté soudures) de l'embase = miroir gauche-droite de sa vue de face
function face(array $c, bool $mirror, string $title): string
{
    $s = '<figure class="face"><svg viewBox="-50 -50 100 100">';
    $s .= '<circle r="46" class="ring"/><circle r="38" class="ins"/>';
    $s .= '<rect x="-5" y="-45" width="10" height="9" rx="2" class="key"/>';
    foreach ($c['pins'] as $i => $p) {
        $pos = $c['face'][$i];
        $x = $mirror ? -$pos['x'] : $pos['x'];
        $y = $pos['y'];
        $s .= sprintf('<circle cx="%s" cy="%s" r="8.5" fill="%s" stroke="#000" stroke-width="0.8"/>', $x, $y, $p['color']);
        $s .= sprintf('<text x="%s" y="%s" text-anchor="middle">%d</text>', $x, $y + 4, $p['n']);
    }
    return $s . '</svg><figcaption>' . $title . '</figcaption></figure>';
}

$kinds = Connectors::KINDS;
ob_start();
?><!DOCTYPE html>
<html lang="fr"><head><meta charset="utf-8"><title>Connecteurs GX-12 : fiche de soudure</title>
<style>
@page { size: A4; margin: 11mm 10mm; }
* { box-sizing: border-box; }
body { font-family: -apple-system, "Helvetica Neue", Arial, sans-serif; font-size: 9pt; color: #111; margin: 0; }
h1 { font-size: 17pt; margin: 0 0 1mm; }
.sub { color: #555; margin: 0 0 3mm; }
.legend { display: flex; flex-wrap: wrap; gap: 1.5mm 4mm; margin: 0 0 3mm; padding: 0; list-style: none; }
.legend li { display: flex; align-items: center; gap: 1.5mm; }
.dot { display: inline-block; width: 4mm; height: 4mm; border-radius: 50%; border: 0.3mm solid #000; vertical-align: middle; }
.note { border: 0.4mm solid #E8590C; background: #FFF4E6; padding: 2mm 3mm; border-radius: 2mm; margin: 0 0 3mm; }
.note ul { margin: 1mm 0 0; padding-left: 5mm; }
.note li { margin: 0.6mm 0; }
.grid { display: grid; grid-template-columns: 1fr 1fr; gap: 3mm; }
.card { border: 0.35mm solid #999; border-radius: 2mm; padding: 2.5mm; break-inside: avoid; }
.card.pw { border-color: #E03131; border-width: 0.6mm; }
.head { display: flex; align-items: baseline; gap: 2mm; margin-bottom: 1mm; }
.num { display: inline-flex; align-items: center; justify-content: center; min-width: 8mm; height: 8mm; border-radius: 1.5mm; background: #111; color: #fff; font-weight: 700; font-size: 13pt; }
.title { font-weight: 700; font-size: 11pt; }
.badges { margin-left: auto; white-space: nowrap; }
.badge { display: inline-block; font-size: 7pt; padding: 0.4mm 1.5mm; border-radius: 1mm; background: #eee; margin-left: 1mm; }
.badge.pw { background: #E03131; color: #fff; }
.detail { color: #555; font-size: 7.5pt; margin: 0 0 1.5mm; }
.faces { display: flex; gap: 2mm; justify-content: center; margin-bottom: 1.5mm; }
.face { margin: 0; text-align: center; width: 31mm; }
.face svg { width: 26mm; height: 26mm; }
.face figcaption { font-size: 6.8pt; color: #333; line-height: 1.2; }
.ring { fill: #cfd4da; stroke: #555; stroke-width: 1; }
.ins { fill: #2b2b2b; }
.key { fill: #cfd4da; stroke: #555; stroke-width: 0.8; }
svg text { font-size: 10px; font-weight: 700; fill: #fff; paint-order: stroke; stroke: #000; stroke-width: 1.6px; }
table { width: 100%; border-collapse: collapse; font-size: 7.6pt; }
th { text-align: left; font-size: 6.8pt; color: #555; border-bottom: 0.3mm solid #999; padding: 0.6mm 1mm; }
td { border-bottom: 0.2mm solid #ddd; padding: 0.7mm 1mm; vertical-align: top; }
td.n { width: 6mm; }
td.n .dot { width: 4.6mm; height: 4.6mm; color: #fff; font-weight: 700; font-size: 7pt; text-align: center; line-height: 4mm; text-shadow: 0 0 1px #000, 0 0 1px #000; }
td.ok { width: 5mm; } .box { display: inline-block; width: 3.2mm; height: 3.2mm; border: 0.3mm solid #333; }
.page { break-before: page; }
.overview h2 { font-size: 14pt; margin: 0 0 1mm; }
.ov { display: grid; grid-template-columns: repeat(4, 1fr); gap: 2.5mm; margin-top: 3mm; }
.cell { border: 0.35mm solid #999; border-radius: 2mm; padding: 1.8mm; break-inside: avoid; }
.cell.pw { border-color: #E03131; border-width: 0.6mm; }
.cell .hd { display: flex; align-items: center; gap: 1.5mm; min-height: 9mm; }
.cell .num { min-width: 7mm; height: 7mm; font-size: 11pt; }
.cell .nm { font-weight: 700; font-size: 8pt; line-height: 1.15; }
.cell svg { display: block; width: 16mm; height: 16mm; margin: 0.3mm auto; }
.cell ol { list-style: none; padding: 0; margin: 0; font-size: 6.4pt; line-height: 1.25; }
.cell ol li { display: flex; gap: 1mm; align-items: flex-start; }
.cell ol .dot { width: 3mm; height: 3mm; flex: none; margin-top: 0.2mm; }
.cell .tag { font-size: 6.3pt; color: #555; text-align: center; }
.cell .gp { color: #0B5C80; } .nw { white-space: nowrap; }
.cell .gnd { font-size: 6.5pt; text-align: center; margin: 0.4mm 0 0.6mm; }
.prio { display: inline-flex; align-items: center; justify-content: center; min-width: 3.6mm; height: 3.6mm; border-radius: 0.8mm; background: #212529; color: #fff; font-size: 6.3pt; font-weight: 700; }
.groups li { margin: 0.6mm 0; }
.relais h2 { font-size: 14pt; margin: 0 0 1mm; }
.relais h3 { font-size: 10.5pt; margin: 2mm 0 1mm; }
table.rl { font-size: 8pt; }
table.rl td { padding: 0.7mm 1mm; vertical-align: middle; }
.num.s { min-width: 6mm; height: 6mm; font-size: 9pt; vertical-align: middle; }
td.rn { width: 9mm; }
.mut { color: #666; font-size: 7pt; }
tr.free td { color: #888; }
</style></head><body>

<div class="overview">
<h2>Les 16 connecteurs, disposés comme sur la façade du boîtier</h2>
<p class="sub">Vue de face (embases mâles, ergot en haut) · n° gravés à gauche des trous · cadre rouge = sous tension · GPIO en BCM, br. = broche du Pi · <span class="prio">1</span>…<span class="prio">7</span> = priorité : GND du capteur en fil direct sur cette broche du Pi</p>
<div class="ov">
<?php foreach ($connectors as $c): ?>
    <div class="cell<?= $c['powered'] ? ' pw' : '' ?>">
        <div class="hd"><span class="num"><?= $c['number'] ?></span><span class="nm"><?= $h($c['label']) ?></span></div>
        <?= preg_replace('~^<figure class="face">|<figcaption>.*$~s', '', face($c, false, '')) ?>
        <div class="tag"><?= $c['count'] ?> broches · <?= $c['powered'] ? 'sous tension' : 'contact sec' ?></div>
        <?php foreach ($c['pins'] as $p): if ($p['kind'] === Connectors::GND && ($prio = App\Domain\GpioWiring::groundPriority($p['pin'])) !== null): ?>
        <div class="gnd"><span class="prio"><?= $prio ?></span> GND direct · <strong>broche <?= $p['pin'] ?></strong> du Pi</div>
        <?php break; endif; endforeach ?>
        <ol>
        <?php foreach ($c['pins'] as $p): ?>
            <li><span class="dot" style="background: <?= $p['color'] ?>"></span><span><strong><?= $p['n'] ?></strong> <?= $h($p['role']) ?><?= $p['kind'] === Connectors::GND ? ' · broche ' . $p['pin'] : '' ?><?= in_array($p['kind'], [Connectors::INPUT, Connectors::ONEWIRE, Connectors::RELAY, Connectors::I2C], true) && $p['bcm'] !== null ? ' · <span class="nw">' . ($p['kind'] === Connectors::ONEWIRE ? '' : '<b class="gp">GPIO ' . $p['bcm'] . '</b> · ') . 'br. ' . $p['pin'] . '</span>' : '' ?></span></li>
        <?php endforeach ?>
        </ol>
    </div>
<?php endforeach ?>
</div>
<ul class="legend" style="margin-top:3mm">
<?php foreach ($kinds as $k): ?>
    <li><span class="dot" style="background: <?= $k[1] ?>"></span><?= $h($k[0]) ?></li>
<?php endforeach ?>
</ul>
</div>

<div class="page relais">
<h2>Les relais : module, GPIO et connecteur</h2>
<p class="sub">15 relais · n° = celui de l'appli (page Relais, config/gpio.json) · broche = n° physique sur le Pi (1 à 40), à reporter sur la carte en T</p>

<h3>Dans le boîtier : module 8 relais HW-281 (relais 8 à 15, appareils 12 V)</h3>
<table class="rl">
<thead><tr><th>Relais</th><th>Appareil</th><th>Entrée · relais du module</th><th>Entrée IN ← GPIO (broche)</th><th>Bornes du relais</th><th>Connecteur GX-12</th><th>✓</th></tr></thead>
<tbody>
<?php foreach ($box as $r): ?>
<tr><td class="rn"><span class="num s"><?= $r['n'] ?></span></td><td><strong><?= $h($r['label']) ?></strong><?= $r['watchdog'] ? '<br><span class="mut">coupé au bout de ' . $r['watchdog'] . ' s max.</span>' : '' ?></td>
<td><?= $r['module'] ?></td><td>GPIO <?= $r['bcm'] ?> · <strong>broche <?= $r['phys'] ?></strong></td>
<td>COM ← + 12 V · <strong>NO</strong> → GX-12</td><td><?= $r['cx'] ?></td><td class="ok"><span class="box"></span></td></tr>
<?php endforeach ?>
</tbody></table>
<div class="note"><strong>Câblage du module 8 relais</strong> (« 8 Relay Module » HW-281, relais FL-3FF-S-Z <strong>12 V</strong>, optocoupleurs)
<ul>
<li>Barrette <strong>GND IN1 … IN8 VCC</strong> (côté Pi) : <strong>GND</strong> → GND du Pi (broche 39) ; <strong>VCC</strong> → <strong>3,3 V du Pi</strong> (broche 1 ou 17 : alimente seulement les LED des optocoupleurs) ; IN1 à IN8 → GPIO du tableau.</li>
<li>Barrette <strong>GND VCC JD-VCC</strong> : <strong>retirer le cavalier</strong> VCC–JD-VCC ; <strong>JD-VCC</strong> → <strong>+ 12 V</strong> (bobines des relais 12 V), <strong>GND</strong> → − 12 V.</li>
<li>Le <strong>+ 12 V</strong> arrive sur le <strong>COM</strong> de chaque relais ; la borne <strong>NO</strong> va à la broche « + » du connecteur ; le <strong>− 12 V</strong> va directement à la broche 1 du connecteur (pas par le relais). Borne NC inutilisée.</li>
<li>Borniers K1 à K8 vers le flanc gauche du boîtier, <strong>K1 côté façade</strong> ; chaque bornier : NO · COM · NC.</li>
<li>Pompes doseuses : les 3 relais vont au même connecteur n° 4 (broches 2, 3, 4), le − 12 V commun en broche 1.</li>
<li><strong>⚠ Ce module est actif à l'état bas</strong> (IN relié au GND = relais collé) : l'appli est réglée en conséquence (<code>active_low: true</code> pour les relais 8 à 15). <strong>Ne relier IN1-IN8 au Pi qu'une fois le code déployé et les 2 lignes <code>gpio=</code> de config.txt à jour</strong> (page Câblage : relais 1-7 en <code>op,dl</code>, relais 8-15 en <code>op,dh</code>), sinon les 8 relais 12 V collent au démarrage. Contrôle : IN débranché ⇒ relais au repos ; IN au GND ⇒ relais collé.</li>
</ul></div>

<div class="note" style="border-color:#E03131;background:#FFF5F5"><strong>Entrée 12 V au dos du boîtier : GX-16 2 broches</strong>
<ul><li><strong>Broche 1 = − 12 V</strong>, <strong>broche 2 = + 12 V</strong> (comme les connecteurs 12 V de la façade) ; embase mâle sur le boîtier, <strong>fiche femelle côté alimentation</strong>.</li>
<li>Fils de 1 mm² au moins (≈ 10 A) ; seule embase 2 broches du boîtier : la fiche du 12 V n'entre dans aucun connecteur de la façade.</li></ul></div>

<h3>Dans les rallonges : modules 1 relais (relais 1 à 7, prises 230 V)</h3>
<table class="rl">
<thead><tr><th>Relais</th><th>Appareil</th><th>Rallonge · prise</th><th>Entrée IN ← GPIO (broche)</th><th>Borne</th><th>Connecteur GX-12</th><th>✓</th></tr></thead>
<tbody>
<?php foreach ($ext as $r): ?>
<tr><td class="rn"><span class="num s"><?= $r['n'] ?></span></td><td><strong><?= $h($r['label']) ?></strong></td>
<td><?= $r['module'] ?></td><td>GPIO <?= $r['bcm'] ?> · <strong>broche <?= $r['phys'] ?></strong></td>
<td><?= $r['contact'] ?> (prise alimentée au repos)</td><td><?= $r['cx'] ?></td><td class="ok"><span class="box"></span></td></tr>
<?php endforeach ?>
</tbody></table>
<p class="sub" style="margin-top:2mm">Dans les rallonges, VCC et GND des modules arrivent par le même connecteur (+ 5 V du convertisseur, GND du Pi broche 39). Le 230 V reste dans la rallonge, jamais dans le boîtier.</p>
</div>
</body></html>
<?php
file_put_contents($argv[2], ob_get_clean());
