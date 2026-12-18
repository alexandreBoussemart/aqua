<?php
// Notice de montage du boîtier MyReefPi v2 (impression-3d/boitier-myreefpi-v2/notices/notice-de-montage.pdf).
// Brochage tiré du code (Connectors, GpioWiring, config/gpio.json), vues 3D rendues par OpenSCAD (scenes-v2.scad).
// Lancé par scripts/tools/pdf/build.sh (make notices) dans le conteneur web : php notice_boitier_v2.php <racine> <sortie.html>
$root = $argv[1];
require $root . '/vendor/autoload.php';

use App\Domain\Connectors;
use App\Domain\Equipment;
use App\Domain\GpioWiring;

$config = json_decode((string)file_get_contents($root . '/config/gpio.json'), true, flags: JSON_THROW_ON_ERROR);
$connectors = Connectors::all($config);
$byKey = array_column($connectors, null, 'key');
$h = fn($s) => htmlspecialchars((string)$s, ENT_QUOTES);

// broches des connecteurs où sort chaque relais 12 V (+ 12 V commuté, borne NO)
$sortie = [];
foreach ($connectors as $c) {
    foreach ($c['pins'] as $p) {
        if ($p['kind'] === Connectors::SW12) {
            $sortie[$p['gpio']][] = [$c, $p['n']];
        }
    }
}
$relais12 = [];
foreach ($config['relays'] as $name => $r) {
    if (($r['circuit'] ?? '') !== '12v') {
        continue;
    }
    $out = $sortie[$name];
    $relais12[] = [
        'n' => $r['n'], 'k' => $r['n'] - 7, 'label' => Equipment::relayLabel($name), 'bcm' => $r['pin'],
        'phys' => GpioWiring::physicalPin($r['pin']), 'watchdog' => $r['watchdog'] ?? null,
        'cx' => $out[0][0], 'broches' => array_column($out, 1),
    ];
}
usort($relais12, fn($a, $b) => $a['n'] <=> $b['n']);
$rallonges = [];
foreach ($config['relays'] as $name => $r) {
    if (($r['circuit'] ?? '') !== '12v') {
        $rallonges[] = ['n' => $r['n'], 'label' => Equipment::relayLabel($name), 'bcm' => $r['pin'], 'phys' => GpioWiring::physicalPin($r['pin'])];
    }
}
usort($rallonges, fn($a, $b) => $a['n'] <=> $b['n']);
$capteurs = [];
foreach ($config['inputs'] as $name => $bcm) {
    $capteurs[] = ['name' => $name, 'bcm' => $bcm, 'phys' => GpioWiring::physicalPin($bcm), 'gnd' => GpioWiring::sensorGround($name),
        'label' => App\Domain\Levels::SENSORS[$name]['label'] ?? $name];
}
usort($capteurs, fn($a, $b) => $a['phys'] <=> $b['phys']);

// façade v2 lue dans boitier-v2.scad (rangees : noms courts et nombre de broches ; 3 rangées, entraxe 22 × 22)
$scad = (string)file_get_contents($root . '/impression-3d/boitier-myreefpi-v2/boitier-v2.scad');
preg_match('~^rangees = \[\n(.*?)\n\];~ms', $scad, $m);
$facade = [];
$num = 0;
foreach (explode("\n", $m[1]) as $i => $ligne) {
    preg_match_all('~\["([^"]+)", (\d)\]~u', $ligne, $cx, PREG_SET_ORDER);
    foreach ($cx as $j => [, $nom, $broches]) {
        $num++;
        $c = $connectors[$num - 1] ?? null;
        $facade[] = ['x' => $j, 'y' => $i, 'n' => $num, 'label' => $nom, 'powered' => $c['powered'] ?? true, 'count' => (int)$broches];
    }
}
if ($num !== 17) {
    throw new RuntimeException("façade v2 : $num connecteurs lus dans boitier-v2.scad");
}

function etape(int $n, string $titre): string
{
    return sprintf('<h2 class="step"><span class="sn">%d</span>%s</h2>', $n, $titre);
}

ob_start();
?><!DOCTYPE html>
<html lang="fr"><head><meta charset="utf-8"><title>Boîtier MyReefPi v2 : notice de montage</title>
<style>
@page { size: A4; margin: 11mm 11mm 12mm; }
* { box-sizing: border-box; }
body { font-family: -apple-system, "Helvetica Neue", Arial, sans-serif; font-size: 9.2pt; color: #1b1b1b; margin: 0; line-height: 1.38; }
h1 { font-size: 21pt; color: #0B5C80; margin: 0 0 1mm; }
.sub { color: #555; margin: 0 0 3mm; }
h2 { font-size: 13pt; color: #0B5C80; margin: 5mm 0 2mm; padding-bottom: 1mm; border-bottom: 0.4mm solid #48CAE4; }
h2.step { display: flex; align-items: center; gap: 2.5mm; border: 0; margin: 4mm 0 1.5mm; break-after: avoid; }
.sn { display: inline-flex; align-items: center; justify-content: center; width: 8mm; height: 8mm; border-radius: 50%; background: #0B5C80; color: #fff; font-size: 12pt; }
h3 { font-size: 10pt; margin: 2.5mm 0 1mm; }
.hero { display: block; margin: 0 auto 2mm; width: 120mm; }
.cols { display: grid; grid-template-columns: 1fr 1fr; gap: 5mm; }
.split { display: grid; grid-template-columns: 70mm 1fr; gap: 5mm; align-items: start; break-inside: avoid; }
.split img { width: 100%; border: 0.3mm solid #ddd; border-radius: 2mm; background: #f6f6f6; }
table { width: 100%; border-collapse: collapse; font-size: 8.4pt; break-inside: avoid; }
td b { white-space: nowrap; }
th { text-align: left; color: #0B5C80; background: #EEF6FA; border-bottom: 0.4mm solid #48CAE4; padding: 1mm 1.5mm; font-size: 8pt; }
td { border-bottom: 0.2mm solid #e2e2e2; padding: 0.9mm 1.5mm; vertical-align: top; }
td.ck { width: 5mm; } .box { display: inline-block; width: 3.4mm; height: 3.4mm; border: 0.3mm solid #333; vertical-align: -0.6mm; }
ul, ol { margin: 1mm 0; padding-left: 5mm; } li { margin: 0.7mm 0; }
.warn { border-left: 1.2mm solid #E8590C; background: #FFF4E6; padding: 2mm 3mm; border-radius: 0 2mm 2mm 0; margin: 2mm 0; break-inside: avoid; }
.info { border-left: 1.2mm solid #0096C7; background: #EEF6FA; padding: 2mm 3mm; border-radius: 0 2mm 2mm 0; margin: 2mm 0; break-inside: avoid; }
.num { display: inline-flex; align-items: center; justify-content: center; min-width: 5.5mm; height: 5.5mm; padding: 0 1mm; border-radius: 1.2mm; background: #111; color: #fff; font-weight: 700; font-size: 8pt; }
.prio { display: inline-flex; align-items: center; justify-content: center; min-width: 4.4mm; height: 4.4mm; border-radius: 1mm; background: #212529; color: #fff; font-size: 7.4pt; font-weight: 700; }
.mut { color: #666; font-size: 7.8pt; }
.page { break-before: page; }
code { font-family: Menlo, monospace; font-size: 7.8pt; background: #f1f3f5; padding: 0 1mm; border-radius: 0.8mm; }
svg.facade { display: block; margin: 1mm auto 2mm; width: 186mm; }
svg.facade text { font-family: -apple-system, "Helvetica Neue", Arial, sans-serif; }
</style></head><body>

<h1>Boîtier MyReefPi v2 : notice de montage</h1>
<p class="sub">Version compacte · 150 × 80 × 102 mm couvercle compris · 17 connecteurs GX-12 en façade, Raspberry Pi 4, module 8 relais 12 V, convertisseur 12 V → 5 V, ventilateur · posé sur une étagère, connecteurs vers l'avant, ouverture par l'arrière</p>
<img class="hero" src="img/v2-ensemble.png" alt="Boîtier monté vu de l'arrière, sans le couvercle">

<h2>Ce qu'il faut</h2>
<div class="cols">
<div>
<h3>Pièces imprimées (PETG conseillé, sans support)</h3>
<table>
<tr><th></th><th>Fichier (<code>stl/</code>)</th><th>Sens d'impression</th></tr>
<tr><td class="ck"><span class="box"></span></td><td><b>1. Boitier v2</b> (noir)</td><td>façade sur le plateau</td></tr>
<tr><td class="ck"><span class="box"></span></td><td><b>2. Platine Pi</b> (rouge)</td><td>plots vers le haut</td></tr>
<tr><td class="ck"><span class="box"></span></td><td><b>3. Couvercle ventilateur</b> (rouge)</td><td>face extérieure en haut</td></tr>
<tr><td class="ck"><span class="box"></span></td><td><b>4. Gabarit perçage demi-plaque</b> (rouge)</td><td>pions vers le haut</td></tr>
</table>
<h3>Visserie (vis de 2 mm autotaraudeuses)</h3>
<table>
<tr><th></th><th>Qté</th><th>Vis</th><th>Pour</th></tr>
<tr><td class="ck"><span class="box"></span></td><td>4</td><td>M2 × 6</td><td>module relais</td></tr>
<tr><td class="ck"><span class="box"></span></td><td>4</td><td>M2 × 6</td><td>platine</td></tr>
<tr><td class="ck"><span class="box"></span></td><td>4</td><td>M2 × 6</td><td>Raspberry Pi</td></tr>
<tr><td class="ck"><span class="box"></span></td><td>4</td><td>M2 × 6</td><td>demi-plaque</td></tr>
<tr><td class="ck"><span class="box"></span></td><td>2</td><td>M2 × 8 + rondelles</td><td>convertisseur</td></tr>
<tr><td class="ck"><span class="box"></span></td><td>4</td><td>M2 × 10 tête fraisée</td><td>couvercle</td></tr>
<tr><td class="ck"><span class="box"></span></td><td>4</td><td>fournies</td><td>ventilateur</td></tr>
</table>
</div>
<div>
<h3>Matériel</h3>
<table>
<tr><td class="ck"><span class="box"></span></td><td>Raspberry Pi 4 + carte microSD</td></tr>
<tr><td class="ck"><span class="box"></span></td><td>Module 8 relais 12 V <b>HW-281</b> (relais FL-3FF-S-Z, optocoupleurs)</td></tr>
<tr><td class="ck"><span class="box"></span></td><td>Convertisseur 12 V → 5 V 5 A (2 pattes Ø 4 à 51 mm)</td></tr>
<tr><td class="ck"><span class="box"></span></td><td>Ventilateur 40 × 40 × 10 mm 12 V</td></tr>
<tr><td class="ck"><span class="box"></span></td><td><b>15 paires GX-12 4 broches + 2 paires GX-12 7 broches</b> (rallonges n° 7 et 8), embase mâle côté boîtier</td></tr>
<tr><td class="ck"><span class="box"></span></td><td>1 paire <b>GX-16 2 broches</b> (entrée 12 V)</td></tr>
<tr><td class="ck"><span class="box"></span></td><td>Demi-plaque à souder 2 × 6 cm (plaque 4 × 6 coupée en long)</td></tr>
<tr><td class="ck"><span class="box"></span></td><td>Fils Dupont femelles (une quarantaine), câble USB-C à fils <b>coudé</b></td></tr>
<tr><td class="ck"><span class="box"></span></td><td>Résistance 4,7 kΩ (bus 1-Wire des sondes)</td></tr>
<tr><td class="ck"><span class="box"></span></td><td>Fil souple 0,5 mm² (12 V) et 0,25 mm² (signaux), gaine thermo</td></tr>
</table>
<p class="mut">Outils : fer à souder, tournevis cruciforme fin, clé ou pince pour les écrous des GX-12, foret Ø 2,5 (demi-plaque), multimètre.</p>
<div class="info">Le brochage détaillé de chaque connecteur (fil par fil) est sur la <b>fiche de soudure</b> (<code>boitier-myreefpi/notices/fiche-de-soudure-gx12.pdf</code>, pages 1 et 3) : les numéros 1 à 16 sont les mêmes en v1 et en v2.</div>
</div>
</div>

<div class="page"></div>
<?= etape(1, 'Embases GX-12 et GX-16') ?>
<p>Façade vue de l'avant : seuls les numéros sont gravés (au-dessus des trous). Cercle rouge = connecteur sous tension (12 V, 5 V ou 3,3 V), gris = contact sec.</p>
<svg class="facade" viewBox="-4 -4 170 74">
<?php foreach ($facade as $f): $x = 12 + $f['x'] * 26; $y = 10 + $f['y'] * 24; ?>
  <circle cx="<?= $x ?>" cy="<?= $y ?>" r="6.2" fill="#e9ecef" stroke="<?= $f['powered'] ? '#E03131' : '#868e96' ?>" stroke-width="<?= $f['powered'] ? 1 : 0.6 ?>"/>
  <circle cx="<?= $x ?>" cy="<?= $y ?>" r="3.4" fill="#343a40"/>
  <text x="<?= $x ?>" y="<?= $y + 1.4 ?>" text-anchor="middle" font-size="3.8" font-weight="700" fill="#fff"><?= $f['n'] ?></text>
  <text x="<?= $x ?>" y="<?= $y + 10.5 ?>" text-anchor="middle" font-size="2.9" font-weight="700" fill="#222"><?= $h($f['label']) ?></text>
  <text x="<?= $x ?>" y="<?= $y + 13.6 ?>" text-anchor="middle" font-size="2.3" fill="#666"><?= $f['count'] ?> broches</text>
<?php endforeach ?>
  <rect x="<?= 12 + 5 * 26 - 8 ?>" y="<?= 10 + 24 - 8 ?>" width="16" height="16" rx="2" fill="none" stroke="#adb5bd" stroke-width="0.4" stroke-dasharray="1.2 1"/>
  <text x="<?= 12 + 5 * 26 ?>" y="<?= 10 + 24 + 1 ?>" text-anchor="middle" font-size="2.4" fill="#868e96">libre</text>
  <rect x="155" y="18" width="5" height="32" fill="#f1f3f5" stroke="#E03131" stroke-width="0.5"/>
  <text x="157.5" y="34" font-size="2.6" fill="#E03131" font-weight="700" transform="rotate(90 157.5 34)" text-anchor="middle" dominant-baseline="middle">flanc droit : GX-16 IN 12 V</text>
</svg>
<ol>
<li><b>Visser les 17 embases GX-12</b> depuis l'avant, <b>ergot en haut</b>, écrou serré à la main puis d'un quart de tour à la clé. Le n° 17 « Sondes I²C » se pose maintenant, il ne sera câblé qu'avec les futures sondes pH / ORP (SDA broche 3, SCL broche 5, 3,3 V broche 17, GND broche 9 du Pi).</li>
<li><b>Embase GX-16</b> sur le flanc droit (« IN 12 V ») : broche 1 = − 12 V, broche 2 = + 12 V.</li>
<li><b>Souder les fils</b> à l'arrière des embases (fiche de soudure), 15 à 20 cm de long, repérés par le numéro du connecteur, gaine thermo sur chaque soudure. Les soudures occupent 28 mm derrière la façade : rien d'autre ne doit y descendre.</li>
</ol>

<?= etape(2, 'Module 8 relais') ?>
<div class="split">
<img src="img/v2-relais.png" alt="Module relais vissé sur ses 4 colonnes">
<div>
<ol>
<li><b>Retirer le cavalier</b> VCC – JD-VCC du module.</li>
<li>Le visser sur ses <b>4 colonnes</b> (4 × M2 × 6), relais et borniers vers l'arrière, broches IN sur la gauche.</li>
<li><b>Borniers</b> : ponter les COM des 8 relais et les relier au <b>+ 12 V</b> ; chaque <b>NO</b> part vers son connecteur (tableau). Les fils passent par les bandes libres du haut et du bas.</li>
<li>Barrette <b>JD-VCC</b> : JD-VCC au + 12 V, GND au − 12 V (alimentation des bobines).</li>
</ol>
<div class="warn"><b>Module actif à l'état bas</b> : IN relié à la masse = relais collé. L'appli et le <code>config.txt</code> du Pi sont réglés pour (<code>active_low</code>, ligne <code>gpio=…=op,dh</code>) : ne relier IN1-IN8 au Pi qu'avec le Pi à jour.</div>
</div>
</div>
<table>
<tr><th>Relais</th><th>Appareil</th><th>Entrée du module ← GPIO (broche du Pi)</th><th>NO → connecteur</th></tr>
<?php foreach ($relais12 as $r): ?>
<tr><td><b><?= $r['n'] ?></b> · K<?= $r['k'] ?></td><td><?= $h($r['label']) ?><?= $r['watchdog'] ? ' <span class="mut">(sécurité ' . $r['watchdog'] . ' s)</span>' : '' ?></td>
<td>IN<?= $r['k'] ?> ← GPIO <?= $r['bcm'] ?> · <b>broche <?= $r['phys'] ?></b></td>
<td><span class="num"><?= $r['cx']['number'] ?></span> <?= $h($r['cx']['label']) ?> · broche<?= count($r['broches']) > 1 ? 's' : '' ?> <?= implode(' et ', $r['broches']) ?></td></tr>
<?php endforeach ?>
</table>

<?= etape(3, 'Platine, hors du boîtier') ?>
<div class="split">
<img src="img/v2-platine.png" alt="Platine avec le Pi, le convertisseur et la demi-plaque">
<div>
<ol>
<li><b>Demi-plaque</b> : couper une plaque 4 × 6 cm en long, percer les 2 trous manquants avec le <b>gabarit</b> (pions dans les trous d'origine, foret Ø 2,5), puis la visser sur ses 4 colonnes (4 × M2 × 6).</li>
<li><b>Convertisseur</b> debout, pattes sur ses 2 plots (2 × M2 × 8 + rondelles).</li>
<li><b>Raspberry Pi</b> sur ses 4 plots (4 × M2 × 6) : prises USB vers le flanc gauche, connecteur GPIO en haut, USB-C en bas.</li>
<li><b>Demi-plaque = répartition</b> : une piste + 12 V (entrée GX-16, COM des relais, JD-VCC, convertisseur, ventilateur, + 12 V du détecteur de fuite), une piste − 12 V, une piste + 5 V (sortie du convertisseur → VCC des rallonges n° 7 et 8). Pas de masse des capteurs ici : elles vont directement au Pi (étape 4).</li>
<li><b>USB-C coudé</b> : du + 5 V / − du convertisseur vers le Pi.</li>
</ol>
</div>
</div>

<?= etape(4, 'Platine en place et fils du Pi') ?>
<div class="split">
<img src="img/v2-ensemble.png" alt="Platine en place">
<div>
<ol>
<li>Poser la platine sur ses <b>4 appuis</b> (4 × M2 × 6) en passant les fils par les bandes du haut et du bas.</li>
<li>Brancher les <b>fils Dupont</b> sur le connecteur GPIO du Pi d'après les tableaux (plan complet : page 3 de la fiche de soudure).</li>
<li><b>Sondes DS18B20</b> : 3,3 V broche 1, DATA broche 7, résistance de 4,7 kΩ entre les deux (une seule pour les 2 sondes).</li>
<li><b>Module relais</b> : VCC au <b>3,3 V</b> (broche 1 ou 17), GND broche 39, IN1-IN8 (tableau de l'étape 2).</li>
</ol>
<div class="warn"><b>Jamais de 5 V ni de 12 V sur une broche GPIO</b> (3,3 V maximum).</div>
</div>
</div>
<div class="cols">
<div>
<h3>Masses : un fil direct par connecteur de capteur</h3>
<p class="mut">Pas de bornier de masse commun : moins de parasites sur les entrées. Par ordre de priorité.</p>
<table>
<tr><th>Prio.</th><th>Capteur (connecteur)</th><th>GND du Pi</th></tr>
<?php foreach (GpioWiring::SENSOR_GROUNDS as $pin => $g): ?>
<tr><td><span class="prio"><?= GpioWiring::groundPriority($pin) ?></span></td><td><?= $h($g['label']) ?> <span class="mut">(<?= implode(', ', array_map(fn($k) => 'n° ' . $byKey[$k]['number'], $g['connectors'])) ?>)</span></td><td><b>broche <?= $pin ?></b></td></tr>
<?php endforeach ?>
<tr><td><span class="prio" style="background:#E03131">⚡</span></td><td>Modules relais (rallonges n° 7, 8 et module 8 relais)</td><td><b>broche <?= GpioWiring::POWER_GROUND ?></b></td></tr>
</table>
</div>
<div>
<h3>Signaux des capteurs</h3>
<table>
<tr><th>Capteur</th><th>GPIO</th><th>Broche</th><th>Masse</th></tr>
<?php foreach ($capteurs as $c): ?>
<tr><td><?= $h($c['label']) ?></td><td><?= $c['bcm'] ?></td><td><b><?= $c['phys'] ?></b></td><td><?= $c['gnd'] ?></td></tr>
<?php endforeach ?>
</table>
<h3>Rallonges (prises 1 à 7)</h3>
<table>
<tr><th>Prise</th><th>Appareil</th><th>GPIO</th><th>Broche</th></tr>
<?php foreach ($rallonges as $r): ?>
<tr><td><?= $r['n'] ?></td><td><?= $h($r['label']) ?></td><td><?= $r['bcm'] ?></td><td><b><?= $r['phys'] ?></b></td></tr>
<?php endforeach ?>
</table>
</div>
</div>

<?= etape(5, 'Couvercle et ventilateur') ?>
<div class="split">
<img src="img/v2-couvercle.png" alt="Couvercle vissé avec le ventilateur">
<div>
<ol>
<li>Visser le <b>ventilateur</b> sur le couvercle (vis fournies), <b>en extraction</b> : l'air sort vers l'arrière (flèche du boîtier du ventilateur vers l'extérieur).</li>
<li>Ses 2 fils sur la demi-plaque : rouge au + 12 V, noir au − 12 V.</li>
<li>Visser le couvercle aux 4 coins (4 × M2 × 10 tête fraisée).</li>
<li>Poser le boîtier sur son étagère, connecteurs vers l'avant, en laissant <b>2 à 3 cm derrière</b> pour l'air.</li>
</ol>
<div class="info">Pour atteindre les borniers des relais : dévisser la platine (4 vis) et la sortir, les fils restent branchés.</div>
</div>
</div>

<h2>Avant la première mise sous tension</h2>
<table>
<tr><td class="ck"><span class="box"></span></td><td>Au multimètre, alimentation débranchée : pas de court-circuit entre + 12 V et − 12 V, ni entre + 5 V et − 12 V.</td></tr>
<tr><td class="ck"><span class="box"></span></td><td>Chaque connecteur : broches conformes à la fiche de soudure (continuité de la broche du GX-12 à la broche du Pi ou du relais).</td></tr>
<tr><td class="ck"><span class="box"></span></td><td>Aucune broche GPIO reliée au 5 V ou au 12 V ; VCC du module relais sur le 3,3 V.</td></tr>
<tr><td class="ck"><span class="box"></span></td><td>Cavalier JD-VCC retiré ; JD-VCC au + 12 V.</td></tr>
<tr><td class="ck"><span class="box"></span></td><td>Première mise sous tension <b>sans les IN du module relais</b> : 12 V et 5 V présents, le Pi démarre ; puis IN1-IN8 branchés, Pi allumé : tous les relais au repos.</td></tr>
<tr><td class="ck"><span class="box"></span></td><td>Dans l'appli : Système › Test relais (chaque appareil 12 V), Système › Capteurs (soulever chaque flotteur), températures des 2 sondes, puis les calibrages (pompes doseuses, nourrisseurs, filtre).</td></tr>
</table>
</body></html>
<?php
file_put_contents($argv[2], ob_get_clean());
