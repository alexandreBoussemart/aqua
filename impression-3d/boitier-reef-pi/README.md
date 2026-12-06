# Boîtier Reef Pi : boîtier des connecteurs, Raspberry Pi compris

Le boîtier électronique de l'installation (**146 × 114 × 107 mm** couvercle compris, plateau de 180 × 180) : **tout est dedans** (carte GPIO, Raspberry
Pi 4, convertisseur 5 V, ventilateur, 2 modules 4 relais), une seule prise au dos, fixé au meuble par 4 vis dans le fond.

![Ensemble monté](apercu.png)

- **Façade** aux **16 connecteurs aviation GX-12** en 4 rangées de 4, resserrés (entraxe 32 × 24 mm ; nom au-dessus
  de chaque trou, **numéro 1 à 16** à gauche ; le nombre de broches est sur la fiche de soudure et la page, à reporter sur le câble : le même que sur la page Câblage › Connecteurs). Même liste et même brochage que la page **Câblage › Connecteurs**.
- **Couvercle** vissé gravé « Reef-pi / Alex » avec le poisson-clown de l'appli.
- **Support GPIO et Pi** (une pièce) : la **carte d'extension GPIO en T** sur ses entretoises et, au-dessus, le
  **Raspberry Pi 4 nu** à plat sur 4 colonnes.
- **Convertisseur 12 V → 5 V 5 A** (Greluma) vissé sur le flanc gauche, sous des fentes d'entrée d'air.
- **Ventilateur 40 mm 12 V** en extraction sur le flanc droit.
- **2 modules 4 relais 5 V** (75 × 55 mm) sur une **étagère amovible** au-dessus du Pi : le couvercle reste une simple
  plaque, on l'ouvre et on voit les relais.
- Au dos : la prise **IN 12 V** seulement.

## Notices (PDF)

- [`notices/notice-de-montage.pdf`](notices/notice-de-montage.pdf) : matériel et visserie, plan de l'intérieur,
  montage pas à pas en 7 étapes, câblage d'alimentation, vérifications finales.
- [`notices/fiche-de-soudure-gx12.pdf`](notices/fiche-de-soudure-gx12.pdf) : les 16 connecteurs GX-12 (faces côté
  soudures, brochage, fils), générée depuis `App\Domain\Connectors` (même contenu que la page Câblage › Connecteurs).

À refaire si le boîtier ou les connecteurs changent.

## À imprimer

| Fichier (`stl/`) | Pièce | Encombrement |
|---|---|---|
| `1. Boitier connecteurs noir.stl` | boîtier : façade, côtés décorés (fentes d'air, grille du ventilateur), arrière, fond, plots du convertisseur | 146 × 114 × 103 mm |
| `2. Couvercle connecteurs rouge.stl` | couvercle gravé (plaque simple, vissée aux 4 coins) | 146 × 113 × 3,5 mm |
| `3. Support GPIO et Pi rouge.stl` | support de la carte en T et du Pi (4 colonnes), vissé dans le fond | 73 × 76 × 41 mm |
| `4. Etagere relais rouge.stl` | étagère amovible des 2 modules 4 relais (plaque ajourée à la forme de l'intérieur, 8 pions à clipser, 4 butées sous le couvercle) | 138 × 77 × 25,5 mm |
| `assemblage.stl` / `.3mf` | **ensemble monté** pour visualiser (pas à imprimer) ; le 3MF est en **noir et rouge** (couleurs `noir` / `rouge` en tête de `ensemble.scad`) ; Pi, convertisseur, ventilateur et relais schématiques | 146 × 114 × 107 mm |

## Modifier

Sources paramétrables (OpenSCAD) : `boitier-connecteurs.scad` (formes du poisson dans `svg/` ; Pi, convertisseur,
ventilateur, prise et vérifications par `assert`), `ensemble.scad` (ensemble monté en couleurs), `decor.scad` (décor
récifal). Après modification : `make impression-3d` (OpenSCAD dans Docker, rien à installer). `piece = "tout"` : vue
d'ensemble.

## Décor récifal

Les illustrations de l'appli (`public/build/img/`) décorent les flancs du boîtier des connecteurs, comme sur le site :

- **Flanc gauche** : chirurgien bleu, chelmon, bulles, et en bas coraux (acropora, corail
  cerveau, corail tubulaire, gorgone, anémone) et algues de `reef-bottom.svg` ; les fentes d'entrée d'air le traversent ;
- **Flanc droit** : chirurgien jaune et poisson-clown, nageant vers la façade, autres coraux ; la grille du
  ventilateur est découpée en haut, vers l'arrière.

Le décor est **gravé en creux sur 1 mm** (parois de 3,5 mm) ; les détails (œil, bandes du chelmon et du poisson-clown,
motif du chirurgien bleu, sillons du corail cerveau, centre des bulles) restent en surface. Rien ne dépasse des faces
verticales : impression **sans support**.

Silhouettes des poissons : `svg/` (`<poisson>.svg` + `<poisson>-motif.svg`). Coraux et algues sont tracés dans
`decor.scad` d'après les SVG de l'appli. Profondeur : `decor_gravure` ; sans décor : `decor = false`.

## Boîtier des connecteurs : carte GPIO

Support prévu pour la carte en T « GPIO Extension Board » rouge (nappe 40 fils, connecteur gris en haut du T,
broches mâles dessous) : **2 trous seulement, au bout du pied**. Le support a :

- 2 **entretoises Ø 8** sous ces trous (le maximum : pied de la carte), percées **Ø 2** pour les vis (demande de l'utilisateur après un premier essai :
  les entretoises de Ø 6 percées à 1,7 étaient trop fines) ;
- 2 **appuis d'un seul morceau** sous les bouts de la barre, **devant le connecteur gris** (la bande de 4,7 mm entre
  le connecteur et le bord avant de la barre : rien dessous, ni les soudures du connecteur ni ses débords sur les côtés),
  avec un petit rebord de centrage devant le bord avant de la barre, plus bas que le dessus de la carte. Ils reprennent
  l'effort quand on enfiche la nappe. (Premier essai : appui et rebord séparés par 1 mm, rebords sous le connecteur.)

Cotes relevées sur photo quadrillée (`photo-carte-gpio-1.heic` / `-2.heic`, échelle prise sur le pas de 2,54 mm des
broches, ± 0,3 mm), section « Carte GPIO en T » de `boitier-connecteurs.scad` :

| Paramètre | Mesure | Valeur |
|---|---|---|
| `longueur_carte` | du bord arrière (connecteur) au bout du pied | 72 |
| `largeur_barre` / `profondeur_barre` | barre du T | 60 / 13,7 |
| `largeur_pied` | pied du T | 20,5 |
| `connecteur_p` | connecteur gris depuis le bord arrière | 9 |
| `entraxe_trous` | entre les 2 trous du pied | 14,4 |
| `trous_bord` | bout du pied → centre des trous | 2,8 |
| `entretoise_d` / `trou_vis_carte` | entretoises / trou des vis | 8 / 2 |
| `entretoise` | hauteur libre sous la carte (broches + fiches Dupont femelles) | 25 |

Le support est une pièce séparée (≈ 30 min d'impression) : en cas d'écart, seul lui est à réimprimer.
Les GX-12 se montent dans un trou de 12,2 mm (`diametre_trou`) d'une façade de 3 mm : selon l'imprimante, ajuster de ± 0,2 mm.

## Raspberry Pi 4, convertisseur et ventilateur

- **Pi nu, à plat au-dessus de la carte en T**, composants vers le haut, sur 4 colonnes Ø 9 du support, pied Ø 15 (4 vis M2 × 6) ;
  le dessous de la carte du Pi est à 48,5 mm du bas du boîtier, 11 mm au-dessus de la carte en T.
  - **Connecteur GPIO vers l'arrière, au droit du connecteur de la carte en T** : la nappe monte de la carte en T et
    redescend dans le Pi (boucle courte : une nappe de 10 à 20 cm, l'excédent replié). Le bord arrière du Pi s'arrête
    devant le connecteur de la carte (vérifié par `assert`).
  - **USB-C vers la façade**, entre les rangées 3 et 4 des GX-12 : alimenté depuis la
    sortie 5 V du convertisseur par un **câble USB-C à fils** (de préférence coudé).
  - **microSD** à gauche : accessible couvercle ouvert, dans l'espace libre entre le convertisseur et le Pi.
  - USB et Ethernet à droite, inutilisés (Wi-Fi), pas d'ouverture dans le boîtier.
  - Pourquoi pas debout contre la paroi arrière : la fiche USB-C, vers le bas, tombait sur la fiche de la nappe de la
    carte en T.
- **Convertisseur 12 V → 5 V 5 A** (Greluma, 58,3 × 25 × 20,5 mm, 2 trous Ø 4 à 51 mm ; 50 mesurés, rattrapés par le jeu des
  trous) vissé à l'intérieur du **flanc gauche** (vu de face), en long, centré à 58 mm de haut (sous l'étagère des relais), pattes contre 2 plots Ø 10 de 4 mm (2 vis M2 × 6
  **avec rondelle**). 8 fentes verticales dans le flanc au droit du convertisseur : **entrée d'air**.
- **Ventilateur 40 × 40 × 10 mm 12 V** vissé à l'intérieur du **flanc droit**, vers l'arrière, centré à 52 mm de haut (sous l'étagère des relais), **en extraction**
  (flèche du ventilateur vers l'extérieur), par 4 vis fournies avec le ventilateur passées de l'extérieur (trous
  Ø 3,4 à 32 mm). L'air entre à gauche, passe sur le convertisseur puis sur le Pi et ressort à droite. Grille de
  fentes verticales dans un cercle de Ø 37. Alimenté en 12 V à l'intérieur.
- **2 modules 4 relais 5 V** (cartes bleues 75 × 55 mm, relais SRD-05VDC, trous Ø 3,1 aux coins) sur une **étagère
  amovible** au-dessus du Pi, côte à côte, longueur vers l'arrière, **relais vers le haut** (demande de l'utilisateur :
  rien sur le couvercle, pour l'ouvrir facilement ; d'abord prévus tête en bas sous le couvercle) :
  - l'**étagère** (`etagere_relais()`) a la forme de l'intérieur du boîtier derrière les GX-12 (elle se centre entre
    les parois et les tubes des coins) et **se pose sur 2 appuis** moulés sur les flancs (dessus à 77 mm du bas du
    boîtier, dessous à 45° : sans support) ;
  - **4 butées** Ø 6 montent de l'étagère jusqu'à 0,5 mm du couvercle : couvercle fermé, l'étagère ne peut plus
    bouger ; couvercle ouvert, elle **se sort par le haut** avec ses relais (accès au Pi et à la microSD) : pas de
    loquet ni de vis ;
  - chaque carte se **clipse** sur **4 pions imprimés** (entretoise de 4 mm, tige fendue Ø 2,9, ergot) : sans vis.
    Entraxe des trous pris à **49 × 69 mm** (`trous_relais`, à vérifier sur la carte) ;
  - **borniers vers les flancs** (12 mm jusqu'aux parois), entrées IN et VCC / GND vers le milieu ; les fils
    descendent par les fentes de l'étagère (une de chaque côté, une au milieu entre les cartes) ; **laisser du mou**
    pour poser l'étagère à côté du boîtier ;
  - haut des relais à ≈ 100,5 mm (couvercle à 103), étagère au-dessus du convertisseur, du ventilateur, du Pi et de
    sa nappe, derrière les GX-12 (vérifié par `assert`).
- **Prise IN 12 V** au dos (embase jack DC 5,5 × 2,1 type DC-022, trou de 11 mm ; `prise_in`).
- Câblage dans le boîtier : IN 12 V → entrée du convertisseur, ventilateur, alimentation 12 V commune (relais 12 V) ;
  sortie 5 V du convertisseur → câble USB-C du Pi + VCC des modules relais. Bilan 5 V : Pi ≈ 3 A + 8 relais
  (≈ 70 mA chacun, ≈ 0,6 A), dans les 5 A. Une embase jack est limitée à environ 5 A : si la consommation 12 V totale dépasse (pompes,
  moteurs, éclairage du refuge, convertisseur ≈ 2 A), prendre un connecteur plus costaud (GX-16, bornier).

## Impression

- PETG de préférence (meuble humide, chaleur des alimentations), sinon PLA ; 0,2 mm, 3 périmètres, 20 % de remplissage.
- Épaisseurs : façade **3 mm**, côtés, arrière, fond et couvercle **3,5 mm** ; tubes des vis épais pour la solidité :
  coins du couvercle Ø 10, colonnes du Pi Ø 9, entretoises de la carte Ø 8, plots du support Ø 9, plots du
  convertisseur Ø 10.
- **Boîtier** : posé sur le fond, ouverture vers le haut, **sans support** (trous en goutte tronquée, cachée par la
  collerette du connecteur ; plots du convertisseur en goutte, pointe en bas ; fentes d'air et grille du ventilateur
  verticales).
- **Couvercle** : plaque simple sans rebord, **face gravée vers le haut** (gravure de 0,8 mm sur le dessus, plus nette
  que contre le plateau). En option, **changement de filament à 2,7 mm** (3,5 − 0,8) : le fond de la gravure garde la
  couleur du dessous, le dessus prend l'autre.
  Titre, nom et taille du poisson : section « Couvercle : gravure » du fichier.
- **Support GPIO et Pi** : à plat, entretoises et colonnes vers le haut.
- **Étagère relais** : à plat, pions et butées vers le haut.

## Montage

1. Visser le boîtier **vide** sur le meuble : 4 vis à bois Ø 4 à tête fraisée (tête Ø 8) dans le fond, par l'intérieur.
2. Visser le convertisseur sur le flanc gauche (2 vis M2 × 6 + rondelles) et le ventilateur sur le flanc droit
   (soufflant vers l'extérieur).
3. Monter les GX-12 (écrou par l'intérieur, embases mâles partout) et la prise IN 12 V (écrou à l'intérieur).
4. Poser la carte en T sur le support (barre sur les appuis) et la visser au bout du pied (2 vis M2 × 6 dans les trous
   Ø 2 des entretoises) ; brancher et câbler ses fils Dupont ; visser le support dans le fond (4 vis M2 × 6),
   connecteur de nappe vers l'arrière.
5. Brancher la nappe sur la carte en T, visser le Pi sur les 4 colonnes (4 vis M2 × 6), brancher la nappe sur le Pi
   puis le câble USB-C.
6. Clipser les 2 modules relais sur l'étagère (relais vers le haut, borniers vers les flancs), les câbler en passant
   les fils par les fentes, poser l'étagère sur ses appuis.
7. Couvercle : 4 vis M2 × 8 à tête fraisée.

**Visserie** (vis de 2 mm autotaraudeuses, sauf les vis à bois et celles du ventilateur) :

| Pièce | Vis |
|---|---|
| Support GPIO : carte en T, Pi, support dans le fond | 2 × M2 × 6, 4 × M2 × 6, 4 × M2 × 6 |
| Couvercle | 4 × M2 × 8 tête fraisée |
| Convertisseur | 2 × M2 × 6 + 2 rondelles |
| Ventilateur | 4 vis fournies avec le ventilateur |
| Boîtier sur le meuble | 4 vis à bois Ø 4 tête fraisée (longueur selon le meuble, ≈ 16 à 20 mm) |

À prévoir aussi : ventilateur 40 × 40 × 10 mm 12 V, embase jack DC 5,5 × 2,1 type DC-022 (trou de 11 mm), câble USB-C
à fils (coudé de préférence), nappe 40 fils de 10 à 20 cm.

## Régénérer

```bash
make impression-3d     # tous les STL, dont boitier-reef-pi/stl/
```
