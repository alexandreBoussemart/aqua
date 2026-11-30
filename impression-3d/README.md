# Boîtier des connecteurs (impression 3D)

Boîtier du Pi côté aquarium : façade aux **15 connecteurs aviation GX-12** (nom au-dessus de chaque trou, nombre de
broches en dessous), couvercle vissé gravé « Reef-pi / Alex » avec le poisson-clown de l'appli, support de la **carte d'extension GPIO en T** (nappe 40 fils venant du Pi),
pattes de fixation sur une plaque (vis de 2 mm). Même liste et même brochage que la page **Câblage › Connecteurs**.

| Fichier | Pièce | Encombrement |
|---|---|---|
| `stl/boitier.stl` | corps (façade, côtés, arrière, fond, pattes) | 175 × 144 × 89,5 mm |
| `stl/couvercle.stl` | couvercle gravé, avec rebord de centrage | 175 × 120 × 5 mm |
| `stl/support_gpio.stl` | support de la carte en T, vissé dans le fond | 66 × 74 × 30 mm |

Tout tient sur un plateau de **180 × 180 mm**. Source paramétrable : `boitier-connecteurs.scad` (OpenSCAD ; formes du poisson dans `svg/`) ;
après modification : `make impression-3d` (OpenSCAD dans Docker, rien à installer).

## Carte GPIO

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

## Impression

- PETG de préférence (meuble humide, chaleur des alimentations), sinon PLA ; 0,2 mm, 3 périmètres, 20 % de remplissage.
- **Boîtier** : posé sur le fond, ouverture vers le haut, **sans support** (trous en goutte tronquée, cachée par la
  collerette du connecteur ; la fente de la nappe fait un pont de 62 mm).
- **Couvercle** : face extérieure sur le plateau, rebord vers le haut. La gravure (0,8 mm) est contre le plateau :
  **changement de filament à 0,8 mm** (blanc puis orange) ⇒ poisson orange à bandes blanches, textes orange.
  Titre, nom et taille du poisson : section « Couvercle : gravure » du fichier.
- **Support GPIO** : à plat, entretoises vers le haut.

## Montage

1. Visser le boîtier sur sa plaque : 4 pattes, trous de 2,4 mm (vis de 2 mm).
2. Monter les GX-12 (écrou par l'intérieur). Embases **femelles** pour les connecteurs sous tension, **mâles** pour les
   contacts secs (règle de détrompage de la page Câblage › Connecteurs) :

   | Broches | Embase femelle (sous tension) | Embase mâle (contact sec) |
   |---|---|---|
   | 2 | pompe osmolateur, éclairage refuge, nourrisseur | cuve d'eau osmosée, écumeur |
   | 3 | température eau, température air | capteurs osmolateur |
   | 4 | filtre à rouleau, pompes doseuses, fuite, rallonge 2, sondes pH / ORP / salinité | bailling |
   | 7 | rallonge 1 | — |

3. Poser la carte en T sur le support (barre sur les appuis) et la visser au bout du pied (2 vis M2 × 6, autotaraudeuses dans les entretoises), puis le support dans le
   fond (4 vis M2 × 6), connecteur de nappe vers l'arrière.
4. Passer la nappe du Pi par la fente « NAPPE GPIO (Pi) », les alimentations 12 V et 5 V par deux presse-étoupes PG7.
5. Couvercle : 4 vis M2 × 8 à tête fraisée.

**Visserie** : 10 vis M2 autotaraudeuses (6 × 6 mm, 4 × 8 mm tête fraisée) + 4 vis de 2 mm pour la fixation du boîtier.

La place libre de part et d'autre du support (≈ 50 × 90 mm de chaque côté, derrière les connecteurs) peut recevoir le bornier de masse, la
résistance de 4,7 kΩ du bus 1-Wire ou des modules relais 12 V.
