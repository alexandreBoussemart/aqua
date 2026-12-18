# Boîtier MyReefPi : boîtier des connecteurs, Raspberry Pi compris

Le boîtier électronique de l'installation (**164 × 165 × 107 mm** couvercle compris, plateau de 180 × 180) : **tout est dedans** (carte GPIO, Raspberry
Pi 4, convertisseur 5 V, ventilateur, module 8 relais), une seule prise au dos, fixé au meuble par 4 vis dans le fond.

![Ensemble monté](apercu.png)

- **Façade** aux **16 connecteurs aviation GX-12** en 4 rangées de 4, resserrés (entraxe 32 × 24 mm ; nom au-dessus
  de chaque trou, **numéro 1 à 16** à gauche ; toutes en **GX-12 4 broches** sauf les rallonges 1 et 2 (**7 broches**, même brochage : 1 = GND, 2 = + 5 V, 3 à 7 = IN) ; brochage sur la fiche de soudure et la page Câblage › Connecteurs : 12 V en broches 1-2, contacts secs en 3-4, broches libres non câblées). Même liste et même brochage que la page **Câblage › Connecteurs**.
- **Couvercle** vissé gravé « MyReefPi / Alex » avec le poisson-clown de l'appli.
- **Support GPIO** : la **carte d'extension GPIO en T** sur ses entretoises, dans le fond.
- **Convertisseur 12 V → 5 V 5 A** (Greluma) vissé sur le flanc gauche, sous des fentes d'entrée d'air.
- **Ventilateur 40 mm 12 V** en extraction sur le flanc droit.
- **Étagère amovible** au-dessus : le **module 8 relais** (HW-281, 138 × 56 mm, dans la longueur contre le fond) et, à côté, le
  **Raspberry Pi 4 nu**, **posé en dernier** et vissé sur 4 plots : rien au-dessus de lui, couvercle ouvert on a la
  microSD, la nappe et l'USB-C sous la main. Le couvercle reste une simple plaque.
- Au dos : la prise **IN 12 V** seulement.

## Notices (PDF)

- [`notices/notice-de-montage.pdf`](notices/notice-de-montage.pdf) : matériel et visserie, plan de l'intérieur,
  montage pas à pas en 7 étapes, câblage d'alimentation, vérifications finales.
- [`notices/guide-percage-plaque.pdf`](notices/guide-percage-plaque.pdf) : gabarit de perçage **1:1** de la plaque à
  souder 4 × 6 cm (4 trous Ø 2,5 à 56 × 36 mm, règle de 100 mm pour vérifier l'impression à 100 %), sur papier.
- [`notices/fiche-de-soudure-gx12.pdf`](notices/fiche-de-soudure-gx12.pdf) : 3 pages, générées depuis
  `App\Domain\Connectors` et `config/gpio.json` : les 16 connecteurs GX-12 disposés comme sur la façade (face,
  brochage), puis **les 15 relais** : module et canal (relais 8 à 15 sur le module 8 relais du boîtier : IN1 à IN8 =
  relais 8 à 15, borniers K1 à K8 ; relais 1 à 7 dans les rallonges), GPIO et broche physique du Pi, bornes, connecteur et broche de sortie. ; page 3 : **plan des 40 broches** du Pi (`GpioWiring`). Chaque connecteur
  de capteur porte sa **masse directe** : broche GND du Pi et priorité 1 à 7 (`GpioWiring::SENSOR_GROUNDS` : 20 osmolateur,
  25 fuite, 9 trop-plein du refuge, 6 sondes, 30 filtre, 14 écumeur, 34 bailling + cuve ; 39 = modules relais).

La fiche de soudure et le guide de perçage se régénèrent depuis le code par `make notices` (`scripts/tools/pdf/`) ;
la notice de montage n'a plus de générateur (PDF seulement, elle parle encore d'un bornier de masse sur la plaque :
les masses des capteurs vont maintenant en direct au Pi).

À refaire si le boîtier ou les connecteurs changent.

## À imprimer

| Fichier (`stl/`) | Pièce | Encombrement |
|---|---|---|
| `1. Boitier connecteurs noir.stl` | boîtier : façade, côtés décorés (fentes d'air, grille du ventilateur), arrière, fond, plots du convertisseur | 164 × 165 × 103 mm |
| `2. Couvercle connecteurs rouge.stl` | couvercle gravé (plaque simple, vissée aux 4 coins) | 164 × 164 × 3,5 mm |
| `3. Support GPIO rouge.stl` | support de la carte en T, vissé dans le fond | 66 × 75 × 29 mm |
| `4. Etagere relais et Pi rouge.stl` | étagère amovible du module 8 relais et du Pi (plaque ajourée à la forme de l'intérieur, languette avant sous la carte, 8 plots à vis, fentes des fils, de la nappe et de l'USB-C, 4 butées sous le couvercle) | 156 × 139 × 25,5 mm |
| `5. Gabarit percage plaque rouge.stl` | gabarit de perçage de la plaque à souder 4 × 6 cm : cadre posé sur la plaque (logement de 1,2 mm), 4 trous guides Ø 2,6 pour un foret de 2,5 au droit des colonnes, fenêtre, encoche, « FACADE » gravé ; imprimé logement vers le haut, sans support, puis retourné sur la plaque | 68,6 × 48,6 × 6,2 mm |
| `assemblage.stl` / `.3mf` | **ensemble monté sans le couvercle** pour voir l'intérieur (pas à imprimer) ; le 3MF est en **noir et rouge** (couleurs `noir` / `rouge` en tête de `ensemble.scad`) ; Pi, convertisseur, ventilateur et relais schématiques | 164 × 165 × 103 mm |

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

## Raspberry Pi 4, relais, convertisseur et ventilateur

- **Pi nu sur l'étagère, à côté des relais, posé en dernier** (demande de l'utilisateur : le Pi en dernier, rien
  au-dessus de lui), composants vers le haut, en long (85 mm suivant la profondeur), vissé sur 4 **plots** de 4 mm
  (avant-trous Ø 1,7, pied évasé) par **4 vis M2 × 6 autotaraudeuses** dans ses trous Ø 2,7 (demande de l'utilisateur :
  vis comme ailleurs au lieu de pions à clipser).
  - **Connecteur GPIO côté relais** : la nappe descend par une fente de l'étagère (7 × 60 mm, la fiche IDC 40 broches y
    passe) jusqu'à la carte en T, dont le connecteur est juste en dessous (nappe de 20 à 30 cm, l'excédent replié).
  - **USB-C vers le flanc droit** : **câble USB-C à fils coudé** (9 mm jusqu'à la paroi), qui descend par une fente de
    l'étagère vers la sortie 5 V du convertisseur.
  - **microSD vers la façade** (place libre devant), USB et Ethernet vers l'arrière, inutilisés (Wi-Fi).
  - Fentes d'entrée d'air dans le flanc droit au niveau du Pi : l'air descend par l'ajourage de l'étagère sous le Pi
    jusqu'au ventilateur.
  - Haut des prises USB à 101 mm (couvercle à 103), vérifié par `assert`.
- **Convertisseur 12 V → 5 V 5 A** (Greluma, 58,3 × 25 × 20,5 mm, 2 trous Ø 4 à 51 mm ; 50 mesurés, rattrapés par le jeu des
  trous) vissé à l'intérieur du **flanc gauche** (vu de face), en long, centré à 58 mm de haut (sous l'étagère des relais), pattes contre 2 plots Ø 10 de 4 mm (2 vis M2 × 6
  **avec rondelle**). 8 fentes verticales dans le flanc au droit du convertisseur : **entrée d'air**.
- **Ventilateur 40 × 40 × 10 mm 12 V** vissé à l'intérieur du **flanc droit**, sous le Pi, centré à 52 mm de haut (sous l'étagère), **en extraction**
  (flèche du ventilateur vers l'extérieur), par 4 vis fournies avec le ventilateur passées de l'extérieur (trous
  Ø 3,4 à 32 mm). L'air entre à gauche (convertisseur) et à droite au niveau du Pi, et ressort par le ventilateur. Grille de
  fentes verticales dans un cercle de Ø 37. Alimenté en 12 V à l'intérieur.
- **Module 8 relais** de l'utilisateur (« 8 Relay Module » HW-281, carte bleue ≈ 138 × 56 mm, relais FL-3FF-S-Z
  **12 V**, optocoupleurs, cavalier JD-VCC, trous Ø 3,1 aux coins, **entraxe 51 × 132 mm mesuré**) sur
  l'**étagère amovible**, **dans la longueur** (suivant la profondeur), **relais vers le haut**, **poussé contre le
  fond entre les 2 arcs** des tubes des coins arrière (0,5 mm de jeu) ; remplace les 2 modules 4 relais 75 × 55
  (2026-12-16). Plus long que l'étagère (138 mm pour 129) : il **dépasse de 9 mm vers la façade** (languette sous
  ses 2 plots avant) et arrive à 19 mm derrière la façade, au-dessus de l'arrière des 2 GX-12 du haut à gauche
  (POMPE OSMO, ÉCL. REFUGE) : **leur embase, soudures et fils compris, doit tenir en 18 mm** (`gx_arriere_max`) :
  - l'**étagère** (`etagere_relais()`) a la forme de l'intérieur du boîtier derrière les GX-12 (elle se centre entre
    les parois et les tubes des coins) et **se pose sur 2 appuis** moulés sur les flancs (dessus à 77 mm du bas du
    boîtier, dessous à 45° : sans support) ;
  - **4 butées** Ø 6 montent de l'étagère jusqu'à 0,5 mm du couvercle : couvercle fermé, l'étagère ne peut plus
    bouger ; couvercle ouvert, elle **se sort par le haut** avec les relais et le Pi (accès à la carte en T) : pas de
    loquet ni de vis ;
  - la carte se **visse** sur **4 plots** de 4 mm (avant-trous Ø 1,7) par **4 vis M2 × 6 autotaraudeuses** dans ses
    trous Ø 3,1 ;
  - **borniers** K1-K8 vers le flanc gauche (K1 côté façade), fils par une **fente le long du flanc** ; broches
    GND IN1-IN8 VCC et JD-VCC côté Pi, fils par une fente à droite de la carte ; **laisser du mou** pour poser
    l'étagère à côté du boîtier ;
  - haut des relais à ≈ 100,5 mm (couvercle à 103), étagère au-dessus du convertisseur, du ventilateur et de la carte
    en T, derrière les GX-12 (vérifié par `assert`).
- **Plaque à souder** (pastilles, **4 × 6 cm** standard, en travers) **devant la carte en T, au même niveau**
  (dessous à 35,5 mm du bas du boîtier) : résistance 4,7 kΩ du 1-Wire, répartition + 5 V / + 12 V… (pas de bornier de
  masse : chaque capteur a sa broche GND du Pi, cf. fiche de soudure)
  Vissée par **4 vis de 2 mm autotaraudeuses** sur 4 colonnes Ø 8 moulées avec le fond (avant-trous, pied évasé),
  entraxe des trous des coins **56 × 36 mm** (`plaque`, `plaque_trous` : à mesurer sur la plaque achetée ; une 4 × 4
  ou une autre taille se règle là ; gabarit de perçage à imprimer `5. Gabarit percage plaque rouge.stl` ou sur papier dans `notices/`). 7 mm derrière les soudures des GX-12, 4,5 mm devant le support de la carte en T,
  hors du convertisseur, du ventilateur et des vis du fond (`assert`) ; sans collision.
- **Prise IN 12 V** au dos : **embase GX-16 2 broches** (≈ 10 A, trou Ø 16,2 en goutte, centrée à 25 mm du flanc gauche et 22 mm du bas ; `prise_in`), écrou à l'intérieur ; **broche 1 = − 12 V, broche 2 = + 12 V**, fiche femelle côté alimentation (les broches nues de l'embase ne sont jamais sous tension câble débranché). Seule embase 2 broches du boîtier : la fiche du 12 V n'entre dans aucun connecteur de la façade (4 ou 7 broches). Vis du fond B décalée à x = 46 pour laisser la place au corps de l'embase (28 mm derrière la paroi, vérifié sans collision).
- Câblage dans le boîtier : IN 12 V → entrée du convertisseur, ventilateur, alimentation 12 V commune (relais 12 V) ;
  sortie 5 V du convertisseur → câble USB-C du Pi + VCC des modules relais. Bilan 5 V : Pi ≈ 3 A + 8 relais
  (≈ 70 mA chacun, ≈ 0,6 A), dans les 5 A. Entrée 12 V : la GX-16 supporte ≈ 10 A (fils de 1 mm² au moins).

## Impression

- PETG de préférence (meuble humide, chaleur des alimentations), sinon PLA ; 0,2 mm, 3 périmètres, 20 % de remplissage.
- Épaisseurs : façade **3 mm**, côtés, arrière, fond et couvercle **3,5 mm** ; tubes des vis épais pour la solidité :
  coins du couvercle Ø 10, entretoises de la carte Ø 8, plots du support Ø 9, plots du
  convertisseur Ø 10.
- **Boîtier** : posé sur le fond, ouverture vers le haut, **sans support** (trous en goutte tronquée, cachée par la
  collerette du connecteur ; plots du convertisseur en goutte, pointe en bas ; fentes d'air et grille du ventilateur
  verticales).
- **Couvercle** : plaque simple sans rebord, **face gravée vers le haut** (gravure de 0,8 mm sur le dessus, plus nette
  que contre le plateau). En option, **changement de filament à 2,7 mm** (3,5 − 0,8) : le fond de la gravure garde la
  couleur du dessous, le dessus prend l'autre.
  Titre, nom et taille du poisson : section « Couvercle : gravure » du fichier.
- **Support GPIO** : à plat, entretoises vers le haut.
- **Étagère relais et Pi** : à plat, plots et butées vers le haut.

## Montage

1. Visser le boîtier **vide** sur le meuble : 4 vis à bois Ø 4 à tête fraisée (tête Ø 8) dans le fond, par l'intérieur.
2. Visser le convertisseur sur le flanc gauche (2 vis M2 × 6 + rondelles) et le ventilateur sur le flanc droit
   (soufflant vers l'extérieur).
3. Monter les GX-12 (écrou par l'intérieur, embases mâles partout) et la prise IN 12 V (écrou à l'intérieur).
4. Poser la carte en T sur le support (barre sur les appuis) et la visser au bout du pied (2 vis M2 × 6 dans les trous
   Ø 2 des entretoises) ; brancher et câbler ses fils Dupont ; visser le support dans le fond (4 vis M2 × 6),
   connecteur de nappe vers l'arrière.
5. Brancher la nappe sur la carte en T ; câbler le câble USB-C à fils sur la sortie 5 V du convertisseur.
6. Visser le module 8 relais sur l'étagère (4 vis M2 × 6) (relais vers le haut, borniers vers le flanc gauche, contre le fond), le
   câbler en passant les fils par les fentes ; passer la nappe et le câble USB-C par leurs fentes ; poser l'étagère sur
   ses appuis.
7. **En dernier, le Pi** : le visser sur ses 4 plots (4 vis M2 × 6 ; GPIO côté relais, USB-C vers le flanc droit), brancher la nappe
   puis l'USB-C.
8. Couvercle : 4 vis M2 × 8 à tête fraisée.

**Visserie** (vis de 2 mm autotaraudeuses, sauf les vis à bois et celles du ventilateur) :

| Pièce | Vis |
|---|---|
| Support GPIO : carte en T, support dans le fond | 2 × M2 × 6, 4 × M2 × 6 |
| Étagère : module 8 relais, Pi | 4 × M2 × 6, 4 × M2 × 6 |
| Couvercle | 4 × M2 × 8 tête fraisée |
| Convertisseur | 2 × M2 × 6 + 2 rondelles |
| Ventilateur | 4 vis fournies avec le ventilateur |
| Boîtier sur le meuble | 4 vis à bois Ø 4 tête fraisée (longueur selon le meuble, ≈ 16 à 20 mm) |

À prévoir aussi : ventilateur 40 × 40 × 10 mm 12 V, **paire GX-16 2 broches** (IN 12 V), câble USB-C
à fils **coudé**, nappe 40 fils de 20 à 30 cm.

## Régénérer

```bash
make impression-3d     # tous les STL, dont boitier-myreefpi/stl/
```
