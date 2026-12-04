# Impression 3D : boîtiers et plaque de montage

Tout ce qu'il faut imprimer pour l'installation, sur un plateau de **180 × 180 mm** :

- **Boîtier des connecteurs** : façade aux **16 connecteurs aviation GX-12** en 4 rangées de 4 (nom au-dessus de chaque trou, nombre de
  broches en dessous, **numéro 1 à 16** à gauche, à reporter sur le câble : le même que sur la page Câblage › Connecteurs), couvercle vissé gravé « Reef-pi / Alex » avec le poisson-clown de l'appli, support de la **carte
  d'extension GPIO en T** (nappe 40 fils venant du Pi). Même liste et même brochage que la page **Câblage › Connecteurs**.
- **Boîtier du Raspberry Pi 4** (inspiré d'un boîtier Pi 4 à ventilateur 40 mm de l'utilisateur, adapté au montage debout) : base
  à fentes d'aération dans le fond + couvercle bas, **ventilateur 40 mm 12 V vissé dehors** sur le dessus, bout USB /
  Ethernet ouvert, fente de la nappe GPIO, framboise gravée dans un coin du dessus.
- **Plaque de montage** d'une seule pièce (178 × 178 mm) : boîtier des connecteurs, boîtier du Pi **debout** sur une
  équerre, **convertisseur 12 V → 5 V 5 A** (Greluma) et **support du connecteur d'alimentation 12 V**.

Toutes les pièces du **boîtier Reef Pi** (boîtier des connecteurs, boîtier du Pi, plaque) sont dans `boitier-reef-pi/` :

| Fichier | Pièce | Encombrement |
|---|---|---|
| `boitier-reef-pi/boitier noir.stl` | boîtier des connecteurs : corps (façade, côtés décorés, arrière, fond) | 175 × 121 × 117 mm |
| `boitier-reef-pi/couvercle rouge.stl` | boîtier des connecteurs : couvercle gravé, avec rebord de centrage | 175 × 120 × 5 mm |
| `boitier-reef-pi/support_gpio rouge.stl` | support de la carte en T, vissé dans le fond | 66 × 74 × 30 mm |
| `boitier-reef-pi/pi_base noir.stl` | boîtier du Pi : base (entretoises, accès microSD, fentes d'aération) | 99 × 78 × 8 mm |
| `boitier-reef-pi/pi_couvercle rouge.stl` | boîtier du Pi : couvercle (ports, ventilateur, nappe) | 99 × 78 × 19 mm |
| `boitier-reef-pi/plaque noir.stl` | plaque (équerre du Pi et équerre du jack 12 V comprises) | 178 × 178 × 86 mm |
| `boitier-reef-pi/assemblage.stl` / `.3mf` | **ensemble monté** pour visualiser (pas à imprimer) ; le 3MF est en **noir et rouge** (une couleur par pièce : plaque, boîtiers et base du Pi en noir ; couvercles et support GPIO en rouge ; couleurs `noir` / `rouge` en tête de `plaque.scad`) | 178 × 178 × 123 mm |

Sources paramétrables (OpenSCAD) : `boitier-connecteurs.scad` (formes du poisson dans `svg/`), `boitier-pi.scad`,
`plaque.scad` (reprend les cotes des deux boîtiers), `decor.scad` (décor récifal). Après modification : `make impression-3d` (OpenSCAD dans Docker,
rien à installer). `piece = "tout"` dans chaque fichier : vue d'ensemble.

## Filtre à rouleau en triangle

`roller-filter-triangle/` : le Rollermat « Paragon » (printables.com/model/80776) rétréci à 113 mm (rouleaux Red Sea),
**replié en triangle** pour une décante de 23 × 32 cm (bac en V, rouleaux
au-dessus du bac, tuyaux d'arrivée entre eux : 280 mm au lieu de ≈ 356 mm). Seuls le bac (avec un bord de déversement
comme l'original) et les 4 plaques des supports de rouleau sont à réimprimer, le reste est conservé. Détails, montage et commande de régénération : `roller-filter-triangle/README.md`.

## Nourrisseur automatique

`feeder/` : nourrisseur à disque doseur pour la page Nourrissage (moteur N20 12 V 10 tr/min, 0,5 s = 1 alvéole,
alvéoles de 0,13 ou 0,06 ml), **hors de l'aquarium** (seul un tube de descente passe au-dessus de l'eau), accroché
par une potence à pince sur la vitre (8 mm ou 10 mm), couvercle à dessiccant et capuchon au poisson-clown. STL dans
`feeder/stl/` (générés par `make impression-3d`), pièces, montage et réglage : `feeder/README.md`.

## Support des capteurs de l'osmolateur

`osmolateur/` : support des 2 flotteurs (bas à 14 cm, haut à 18 cm de niveau d'eau) accroché sur la vitre de 8 mm de
la décante, **sans vis** : curseurs rouges en queue d'aronde bloqués par des goupilles imprimées tous les 5 mm, règle
graduée en cm de niveau d'eau, petits ponts pour les fils, bloc « OSMO » au poisson-clown en haut pour les soudures noyées
dans le silicone. STL dans `osmolateur/stl/`, montage et réglage : `osmolateur/README.md`.

## Décor récifal

Les illustrations de l'appli (`public/build/img/`) décorent l'ensemble, comme sur le site :

- **Flanc gauche** du boîtier des connecteurs : chirurgien bleu, chelmon, bulles, et en bas coraux (acropora, corail
  cerveau, corail tubulaire, gorgone, anémone) et algues de `reef-bottom.svg` ;
- **Flanc droit** : chirurgien jaune et poisson-clown, nageant vers la façade, autres coraux ;
- **Dos de l'équerre du Pi** : crevette *Lysmata*, petit chirurgien bleu, poisson-clown, coraux, gravés autour des vis.

Le décor est **gravé en creux sur 1 mm** (parois de 2,4 mm) ; les détails (œil, bandes du chelmon et du poisson-clown,
motif du chirurgien bleu, sillons du corail cerveau, centre des bulles) restent en surface. Rien ne dépasse des faces
verticales : impression **sans support**.

Silhouettes des poissons : `svg/` (`<poisson>.svg` + `<poisson>-motif.svg`). Coraux, algues, pattes et antennes de la
crevette sont tracés dans `decor.scad` d'après les SVG de l'appli. Profondeur : `decor_gravure` ; sans décor :
`decor = false` (boîtier) et `decor_gravure = 0` (plaque).

## Boîtier des connecteurs : carte GPIO

Support prévu pour la carte en T « GPIO Extension Board » rouge (nappe 40 fils, connecteur en haut du T, broches mâles
dessous) : **2 trous seulement, au bout du pied**. Le support a 2 entretoises vissées sous ces trous et 2 appuis sous
les extrémités de la barre (pas de trou sur la barre : ils reprennent l'effort quand on enfiche la nappe, avec un
rebord de centrage de chaque côté). Cotes relevées sur photo avec règle (± 0,5 mm), section « Carte GPIO en T » :

| Paramètre | Mesure | Valeur |
|---|---|---|
| `longueur_carte` | du bord arrière (connecteur) au bout du pied | 72 |
| `largeur_barre` | largeur de la barre du T | 60 |
| `entraxe_trous` | entre les 2 trous du pied | 14,1 |
| `trous_bord` | bout du pied → centre des trous | 2,6 |
| `entretoise` | hauteur libre sous la carte (broches + fiches Dupont femelles) | 25 |

Le support est une pièce séparée (≈ 30 min d'impression) : en cas d'écart, seul lui est à réimprimer.
Les GX-12 se montent dans un trou de 12,2 mm (`diametre_trou`) : selon l'imprimante, ajuster de ± 0,2 mm.

## Boîtier du Pi 4

- Carte vissée sur 4 entretoises de 4 mm (4 vis M2 × 6) ; couvercle tenu par 4 vis M2 × 14 passées par les oreilles
  (couvercle + base percés de part en part) et vissées dans les avant-trous de l'équerre de la plaque.
- Inspiré d'un boîtier de l'utilisateur (`pi4_bottom.stl`, `TOPrpi4_fan_40mm.stl`, retirés du dépôt, dans l'historique git au commit `b9e56497`) :
  couvercle bas (17 mm au-dessus de la carte, juste les USB), ventilateur dehors, bout des ports ouvert, fond à fentes.
- Découpes : USB-C, 2 micro-HDMI, audio (bord long), microSD dans la base ; **bout USB / Ethernet ouvert** sur toute
  la hauteur, 2 languettes entre les prises tiennent le dessus.
- **Ventilateur 40 × 40 × 10 mm, 12 V vissé dehors** sur le dessus (ouverture Ø 38, vis à 32 mm d'entraxe passées de
  l'intérieur, trous Ø 3,2), sur le processeur, décalé vers l'USB-C pour ne pas couvrir la fente de la nappe. Son câble
  reste dehors jusqu'à la prise « OUT 12 V » du boîtier des connecteurs (la nappe occupe tout le connecteur GPIO).
- **Aérations** : 8 fentes dans le fond, **reprises dans l'équerre** de la plaque (l'air soufflé sur le processeur
  ressort derrière), rangée de fentes à côté du ventilateur, fentes côté microSD et côté GPIO.
- Fente au-dessus du connecteur GPIO : la fiche de la nappe passe, le couvercle s'enlève nappe branchée.
- Monté debout sur l'équerre de la plaque **par les 4 vis des oreilles** (M2 × 14, posées par devant) : les mêmes vis
  ferment le boîtier et le fixent. Pour ouvrir le boîtier : dévisser ces 4 vis, le couvercle vient, la base reste en
  place (tenue par la nappe et les câbles : la soutenir).

## Plaque de montage

- Une seule pièce de 4 mm, 178 × 178 mm, **4 trous de fixation** aux coins (vis Ø 4 à tête fraisée ; les 2 de devant
  sont sous le boîtier des connecteurs : visser la plaque d'abord).
- Le boîtier des connecteurs n'a plus de pattes : 4 vis de 2 mm fraisées dans son fond, dans les avant-trous de la
  plaque. Convertisseur : 2 avant-trous (trous de 4 mm de ses pattes : vis de 2 mm **avec rondelle**).
- **Pi debout** derrière le boîtier des connecteurs, contre une équerre de 81 mm au bord arrière (elle porte les 4 oreilles du boîtier) : couvercle et
  ventilateur tournés vers le boîtier (16 mm d'air devant le ventilateur), connecteur GPIO en bas, **en face de la fente « NAPPE GPIO (Pi) »**
  (nappe courte qui monte de la fente du couvercle à celle du boîtier) ; USB-C, HDMI et audio en haut ; USB / Ethernet
  vers la gauche, au bord de la plaque ; microSD à droite. Les vis du Pi se posent par devant (oreilles), sans
  accès à l'arrière de la plaque.
- À droite du Pi : convertisseur posé en long derrière le boîtier, sous les deux presse-étoupes, et équerre du jack
  12 V au bord arrière.
- **Support 12 V** : équerre au bord arrière pour une embase jack DC 5,5 × 2,1 (trou de 11 mm, type DC-022 ;
  `jack_d = 8` pour le modèle DC-099). Une embase jack est limitée à environ 5 A : si la consommation 12 V totale
  dépasse (pompes, moteurs, éclairage du refuge, convertisseur ≈ 2 A), prendre un connecteur plus costaud (GX-16,
  bornier) et adapter `jack_d`.
- Câblage : jack 12 V → entrée du convertisseur + presse-étoupe « IN 12 V » du boîtier des connecteurs ; sortie
  5 V du convertisseur → presse-étoupe « IN 5 V » (VCC des modules relais). Le Pi et son ventilateur sont alimentés
  **depuis le boîtier** par deux embases jack DC 5,5 × 2,1 à visser au dos (filetage 12 mm, collerette Ø 20,
  fils rouge = +, noir = −) : « OUT 5 V » → USB-C du Pi (cordon jack 5,5 × 2,1 mâle → USB-C, ≥ 3 A), « OUT 12 V » →
  ventilateur 40 mm 12 V (cordon jack 5,5 × 2,1 mâle à fils). Trou :
  `jack_out_d` (12,2 mm) dans `boitier-connecteurs.scad` si le filetage mesuré diffère. Bilan 5 V : Pi ≈ 3 A + 14 modules relais ≈ 1 A, dans les 5 A (le ventilateur est sur le 12 V).

## Impression

- PETG de préférence (meuble humide, chaleur des alimentations), sinon PLA ; 0,2 mm, 3 périmètres, 20 % de remplissage.
- **Boîtier** : posé sur le fond, ouverture vers le haut, **sans support** (trous en goutte tronquée, cachée par la
  collerette du connecteur ; la fente de la nappe fait un pont de 62 mm).
- **Couvercle** : face extérieure sur le plateau, rebord vers le haut. La gravure (0,8 mm) est contre le plateau :
  **changement de filament à 0,8 mm** (blanc puis orange) ⇒ poisson orange à bandes blanches, textes orange.
  Titre, nom et taille du poisson : section « Couvercle : gravure » du fichier.
- **Support GPIO** : à plat, entretoises vers le haut.
- **Base du Pi** : à plat. **Couvercle du Pi** : dessus sur le plateau (languettes du bout ouvert vers le haut).
- **Plaque** : à plat, équerres vers le haut (sans support ; trous de vis et fentes de l'équerre du Pi à l'horizontale, haut des fentes arrondi).

## Montage du boîtier des connecteurs

1. Visser le boîtier sur la plaque **avant les connecteurs** : 4 vis M2 × 6 à tête fraisée dans le fond.
2. Monter les GX-12 (écrou par l'intérieur). Embases **femelles** pour les connecteurs sous tension, **mâles** pour les
   contacts secs (règle de détrompage de la page Câblage › Connecteurs) :

   | Broches | Embase femelle (sous tension) | Embase mâle (contact sec) |
   |---|---|---|
   | 2 | pompe osmolateur, éclairage refuge, nourrisseur | cuve d'eau osmosée, écumeur, trop-plein du refuge |
   | 3 | température eau, température air | capteurs osmolateur |
   | 4 | filtre à rouleau, pompes doseuses, fuite, rallonge 2, sondes pH / ORP / salinité | bailling |
   | 7 | rallonge 1 | — |

3. Poser la carte en T sur le support (barre sur les appuis) et la visser au bout du pied (2 vis M2 × 6, autotaraudeuses dans les entretoises), puis le support dans le
   fond (4 vis M2 × 6), connecteur de nappe vers l'arrière.
4. Passer la nappe du Pi par la fente « NAPPE GPIO (Pi) », les alimentations 12 V et 5 V par deux presse-étoupes PG7
   (« IN 12 V », « IN 5 V ») ; visser les deux embases jack « OUT 12 V » et « OUT 5 V » au-dessus (écrou à l'intérieur).
5. Couvercle : 4 vis M2 × 8 à tête fraisée.

**Visserie** (vis de 2 mm autotaraudeuses) :

| Pièce | Vis |
|---|---|
| Boîtier des connecteurs : support GPIO + carte, couvercle, fond sur la plaque | 6 × M2 × 6, 4 × M2 × 8 tête fraisée, 4 × M2 × 6 tête fraisée |
| Boîtier du Pi : carte, couvercle + base par les oreilles dans l'équerre | 4 × M2 × 6, 4 × M2 × 14 |
| Convertisseur | 2 × M2 × 6 + 2 rondelles |
| Plaque sur son support | 4 vis Ø 4 tête fraisée |

À prévoir aussi : ventilateur 40 × 40 × 10 mm 12 V, embase jack DC 5,5 × 2,1 (11 mm), 2 embases jack DC 5,5 × 2,1 à visser (OUT 12 V / OUT 5 V, filetage 12 mm), 2 presse-étoupes PG7, câble
USB-C coudé à queue de cochon.

La place libre de part et d'autre du support (≈ 50 × 90 mm de chaque côté, derrière les connecteurs) peut recevoir le bornier de masse, la
résistance de 4,7 kΩ du bus 1-Wire ou des modules relais 12 V.
