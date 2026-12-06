# Boîtier Reef Pi : boîtier des connecteurs et boîtier du Pi

Le boîtier électronique de l'installation, sur un plateau de **180 × 180 mm**, **sans plaque de montage** : le Pi est
vissé au dos du boîtier des connecteurs, qui est vissé au meuble par le fond.

![Ensemble monté, vu de derrière](apercu.png)

- **Boîtier des connecteurs** : façade aux **16 connecteurs aviation GX-12** en 4 rangées de 4 (nom au-dessus de chaque trou, nombre de
  broches en dessous, **numéro 1 à 16** à gauche, à reporter sur le câble : le même que sur la page Câblage › Connecteurs), couvercle vissé gravé « Reef-pi / Alex » avec le poisson-clown de l'appli, support de la **carte
  d'extension GPIO en T** (nappe 40 fils venant du Pi), **convertisseur 12 V → 5 V 5 A** (Greluma) vissé à l'intérieur
  du flanc gauche, 3 prises jack au dos. Même liste et même brochage que la page **Câblage › Connecteurs**.
- **Boîtier du Raspberry Pi 4** (inspiré d'un boîtier Pi 4 à ventilateur 40 mm de l'utilisateur) : base + couvercle
  bas, **ventilateur 40 mm 12 V vissé dehors** sur le dessus, bout USB / Ethernet ouvert, fente de la nappe GPIO ;
  **vissé debout contre la paroi arrière** du boîtier des connecteurs, ventilateur vers l'extérieur.

## À imprimer

| Fichier (`stl/`) | Pièce | Encombrement |
|---|---|---|
| `1. Boitier connecteurs noir.stl` | boîtier des connecteurs : corps (façade, côtés décorés, arrière, fond, plots du Pi et du convertisseur) | 175 × 121 × 117 mm |
| `2. Couvercle connecteurs rouge.stl` | boîtier des connecteurs : couvercle gravé (plaque simple, vissée aux 4 coins) | 175 × 120 × 3,5 mm |
| `3. Support GPIO rouge.stl` | support de la carte en T, vissé dans le fond | 66 × 75 × 29 mm |
| `4. Base Pi noir.stl` | boîtier du Pi : base (entretoises, accès microSD, fond plein) | 102 × 81 × 9 mm |
| `5. Couvercle Pi rouge.stl` | boîtier du Pi : couvercle (ports, ventilateur, nappe) | 102 × 81 × 20,5 mm |
| `assemblage.stl` / `.3mf` | **ensemble monté** pour visualiser (pas à imprimer) ; le 3MF est en **noir et rouge** (une couleur par pièce : boîtier et base du Pi en noir ; couvercles et support GPIO en rouge ; couleurs `noir` / `rouge` en tête de `ensemble.scad`) | 175 × 160 × 121 mm |

## Modifier

Sources paramétrables (OpenSCAD) : `boitier-connecteurs.scad` (formes du poisson dans `svg/` ; pose du Pi, plots,
convertisseur, prises et vérifications par `assert`), `boitier-pi.scad`, `ensemble.scad` (ensemble monté en couleurs),
`decor.scad` (décor récifal). Après modification : `make impression-3d` (OpenSCAD dans Docker,
rien à installer). `piece = "tout"` dans chaque fichier : vue d'ensemble.

## Décor récifal

Les illustrations de l'appli (`public/build/img/`) décorent les flancs du boîtier des connecteurs, comme sur le site :

- **Flanc gauche** : chirurgien bleu, chelmon, bulles, et en bas coraux (acropora, corail
  cerveau, corail tubulaire, gorgone, anémone) et algues de `reef-bottom.svg` ; les fentes d'aération du convertisseur
  le traversent ;
- **Flanc droit** : chirurgien jaune et poisson-clown, nageant vers la façade, autres coraux.

Le décor est **gravé en creux sur 1 mm** (parois de 3,5 mm) ; les détails (œil, bandes du chelmon et du poisson-clown,
motif du chirurgien bleu, sillons du corail cerveau, centre des bulles) restent en surface. Rien ne dépasse des faces
verticales : impression **sans support**.

Silhouettes des poissons : `svg/` (`<poisson>.svg` + `<poisson>-motif.svg`). Coraux et algues sont tracés dans
`decor.scad` d'après les SVG de l'appli. Profondeur : `decor_gravure` ; sans décor : `decor = false`.

## Boîtier des connecteurs : carte GPIO

Support prévu pour la carte en T « GPIO Extension Board » rouge (nappe 40 fils, connecteur gris en haut du T,
broches mâles dessous) : **2 trous seulement, au bout du pied**. Le support a :

- 2 **entretoises Ø 7** sous ces trous, percées **Ø 2** pour les vis (demande de l'utilisateur après un premier essai :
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
| `entretoise_d` / `trou_vis_carte` | entretoises / trou des vis | 7 / 2 |
| `entretoise` | hauteur libre sous la carte (broches + fiches Dupont femelles) | 25 |

Le support est une pièce séparée (≈ 30 min d'impression) : en cas d'écart, seul lui est à réimprimer.
Les GX-12 se montent dans un trou de 12,2 mm (`diametre_trou`) : selon l'imprimante, ajuster de ± 0,2 mm.

## Boîtier du Pi 4

- Carte vissée sur 4 entretoises de 4 mm (4 vis M2 × 6) ; couvercle tenu par 4 vis **M2 × 20** passées par les oreilles
  (couvercle + base percés de part en part, 12 mm) et vissées dans la paroi arrière du boîtier des connecteurs
  (3,5 mm) et dans 4 plots intérieurs de 5 mm.
- Inspiré d'un boîtier de l'utilisateur (`pi4_bottom.stl`, `TOPrpi4_fan_40mm.stl`, retirés du dépôt, dans l'historique git au commit `b9e56497`) :
  couvercle bas (17 mm au-dessus de la carte, juste les USB), ventilateur dehors, bout des ports ouvert.
- Parois, fond et dessus de **3,5 mm** ; devant l'USB-C, les micro-HDMI et l'audio, la paroi est **renfoncée à 2 mm**
  (`paroi_ports`, un seul renfoncement pour les 4 prises) : les fiches s'enfoncent à fond.
- Découpes : USB-C, 2 micro-HDMI, audio (bord long), microSD dans la base ; **bout USB / Ethernet ouvert** sur toute
  la hauteur, 2 languettes entre les prises tiennent le dessus.
- **Ventilateur 40 × 40 × 10 mm, 12 V vissé dehors** sur le dessus (ouverture Ø 38, vis à 32 mm d'entraxe passées de
  l'intérieur, trous Ø 3,2), sur le processeur, décalé vers l'USB-C pour ne pas couvrir la fente de la nappe. Son câble
  reste dehors jusqu'à la prise « OUT 12 V ».
- **Aérations** : fond plein (plaqué contre le boîtier des connecteurs) ; l'air soufflé sur le processeur ressort par
  le bout USB / Ethernet ouvert, la rangée de fentes à côté du ventilateur et les fentes côté microSD et côté GPIO.
- Fente au-dessus du connecteur GPIO : la fiche de la nappe passe, le couvercle s'enlève nappe branchée.

## Montage du Pi au dos du boîtier des connecteurs

- **Pi debout contre la paroi arrière**, fond du boîtier du Pi contre la paroi, **ventilateur vers l'extérieur**
  (rien devant), connecteur GPIO en bas, USB-C / HDMI / audio en haut, USB / Ethernet du côté gauche vu de face, microSD
  du côté droit vu de face (accessible sur le côté).
- **Nappe GPIO** : elle sort par la fente du couvercle du Pi, fait **demi-tour sous le boîtier du Pi** et entre par la
  fente « NAPPE GPIO (Pi) » (68 × 16, en bas de la paroi, au droit du connecteur du Pi et de celui de la carte en T) ;
  dedans elle remonte jusqu'à la carte. Prendre une nappe 40 fils **d'au moins 20 cm**.
- Le boîtier du Pi ne cache ni la fente ni les prises (vérifié par des `assert` de `boitier-connecteurs.scad`), et ne
  touche le meuble nulle part (bas du boîtier du Pi à 30 mm du meuble, la nappe passe dessous).
- Pour ouvrir le boîtier du Pi : dévisser les 4 vis des oreilles, le couvercle vient, la base reste en place (tenue par
  la nappe et les câbles : la soutenir).

## Convertisseur et prises

- **Convertisseur 12 V → 5 V 5 A** (Greluma, 58,3 × 25 × 20,5 mm, 2 trous Ø 4 à 51 mm ; 50 mesurés, rattrapés par le jeu des
  trous) vissé à l'intérieur du **flanc gauche** (vu de face), en long, pattes contre 2 plots de 4 mm (2 vis M2 × 6
  **avec rondelle**), entre les GX-12 de la façade et les prises du dos. **8 fentes d'aération verticales** dans le
  flanc au droit du convertisseur.
- **3 prises au dos**, en colonne côté gauche (vu de face) : en bas « IN 12 V » (embase jack DC 5,5 × 2,1 type DC-022,
  trou de 11 mm), au milieu « OUT 12 V » (ventilateur du Pi), en haut « OUT 5 V » (Pi) (embases jack DC 5,5 × 2,1 à
  visser, filetage 12 mm, collerette Ø 20, fils rouge = +, noir = −). Diamètres et hauteurs : `prises` dans
  `boitier-connecteurs.scad`.
- Câblage dans le boîtier : « IN 12 V » → entrée du convertisseur + alimentation 12 V commune (relais 12 V, « OUT 12 V ») ;
  sortie 5 V du convertisseur → VCC des modules relais + « OUT 5 V ». « OUT 5 V » → USB-C du Pi (cordon jack 5,5 × 2,1
  mâle → USB-C, ≥ 3 A), « OUT 12 V » → ventilateur 40 mm 12 V (cordon jack 5,5 × 2,1 mâle à fils). Bilan 5 V : Pi ≈ 3 A
  + 14 modules relais ≈ 1 A, dans les 5 A (le ventilateur est sur le 12 V).
- Une embase jack est limitée à environ 5 A : si la consommation 12 V totale dépasse (pompes, moteurs, éclairage du
  refuge, convertisseur ≈ 2 A), prendre un connecteur plus costaud (GX-16, bornier) et adapter `prises`.

## Impression

- PETG de préférence (meuble humide, chaleur des alimentations), sinon PLA ; 0,2 mm, 3 périmètres, 20 % de remplissage.
- **Boîtier** : posé sur le fond, ouverture vers le haut, **sans support** (trous en goutte tronquée, cachée par la
  collerette du connecteur ; la fente de la nappe (68 × 16, la fiche IDC de la nappe y passe avec du jeu) fait un pont
  de 68 mm ; plots du Pi et du convertisseur en goutte, pointe en bas ; fentes d'aération verticales).
- **Couvercle** : plaque simple sans rebord, **face gravée vers le haut** (gravure de 0,8 mm sur le dessus, plus nette
  que contre le plateau). En option, **changement de filament à 2,7 mm** (3,5 − 0,8) : le fond de la gravure garde la
  couleur du dessous, le dessus prend l'autre.
  Titre, nom et taille du poisson : section « Couvercle : gravure » du fichier.
- **Support GPIO** : à plat, entretoises vers le haut.
- **Base du Pi** : à plat. **Couvercle du Pi** : dessus sur le plateau (languettes du bout ouvert vers le haut).

## Montage

1. Visser le boîtier **vide** sur le meuble : 4 vis à bois Ø 4 à tête fraisée (tête Ø 8) dans le fond, par l'intérieur.
2. Visser le convertisseur sur le flanc gauche (2 vis M2 × 6 + rondelles).
3. Monter les GX-12 (écrou par l'intérieur, embases mâles partout) et les 3 prises du dos (écrou à l'intérieur).
4. Poser la carte en T sur le support (barre sur les appuis) et la visser au bout du pied (2 vis M2 × 6 dans les trous Ø 2 des entretoises), puis le support dans le
   fond (4 vis M2 × 6), connecteur de nappe vers l'arrière.
5. Boîtier du Pi (carte vissée dans la base) : le présenter contre la paroi arrière, ventilateur dehors, et le visser
   par les 4 oreilles (M2 × 20) ; brancher la nappe (demi-tour sous le Pi, fente « NAPPE GPIO (Pi) »).
6. Couvercle : 4 vis M2 × 8 à tête fraisée.

**Visserie** (vis de 2 mm autotaraudeuses, sauf les vis à bois) :

| Pièce | Vis |
|---|---|
| Boîtier des connecteurs : support GPIO + carte, couvercle | 6 × M2 × 6, 4 × M2 × 8 tête fraisée |
| Boîtier des connecteurs sur le meuble | 4 vis à bois Ø 4 tête fraisée (longueur selon le meuble, ≈ 16 à 20 mm) |
| Boîtier du Pi : carte, couvercle + base par les oreilles dans le boîtier des connecteurs | 4 × M2 × 6, 4 × M2 × 20 |
| Convertisseur | 2 × M2 × 6 + 2 rondelles |

À prévoir aussi : ventilateur 40 × 40 × 10 mm 12 V, embase jack DC 5,5 × 2,1 (11 mm, IN 12 V), 2 embases jack DC 5,5 × 2,1
à visser (OUT 12 V / OUT 5 V, filetage 12 mm), nappe 40 fils d'au moins 20 cm, cordon jack 5,5 × 2,1 → USB-C.

La place libre à droite du support (≈ 50 × 90 mm, derrière les connecteurs) peut recevoir le bornier de masse, la
résistance de 4,7 kΩ du bus 1-Wire ou des modules relais 12 V.

## Régénérer

```bash
make impression-3d     # tous les STL, dont boitier-reef-pi/stl/
```
