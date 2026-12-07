# Nourrisseur automatique (à imprimer)

Nourrisseur à **disque doseur** pour l'appli AQUA (relais 14 « nourrisseur », moteur 12 V, page **Nourrissage**),
accroché par une pince sur une vitre de l'aquarium (vitre de côté, 8 mm, sans renfort). Fait pour distribuer de
**très petites quantités** de granulés.

**Version extérieure** : tout le nourrisseur (moteur, disque, trémie) est **hors de l'aquarium**, côté pièce, au-dessus
du haut de la vitre. Seul le bout d'un **tube de descente** incliné passe au-dessus de l'eau : l'humidité qui monte de
l'aquarium n'atteint presque plus la nourriture (environ 1 cm² ouvert au-dessus de l'eau au lieu de tout le dessous du
socle).

![Ensemble](apercu-3d.png) ![Vue éclatée](apercu-eclate.png) ![Coupe](apercu-coupe.png)

## Principe

La nourriture est dans la **trémie** (≈ 150 ml) dont le fond en entonnoir mène à une petite fenêtre, côté pièce.
Sous la fenêtre tourne le **disque doseur** (12 alvéoles traversantes) : chaque alvéole qui passe sous la fenêtre se
remplit, le bord de la fenêtre l'arase (quantité toujours la même), puis elle tourne à plat sur la sole du socle et se
vide à l'opposé (180°, côté aquarium) dans le **trou de chute**. Les granulés descendent ensuite le **tube de la
potence** (pente de 50°), qui passe au-dessus de la vitre et s'ouvre vers le bas, à environ 1 cm de la vitre côté eau.

Contre l'humidité :

- la trémie n'est jamais ouverte sur le tube : le disque fait écran, seule l'alvéole qui se vide est face au tube ;
- le bout du tube est coupé en biais, ouverture tournée vers le bas : une goutte de condensation retombe dans le bac ;
- le **couvercle** porte un **godet à dessiccant** (sachet de gel de silice ou billes) qui assèche l'air de la trémie
  à travers son fond ajouré ; on le change en enlevant le **capuchon** au poisson-clown, sans ouvrir la trémie.

| Disque | Alvéole | Par alvéole |
|---|---|---|
| `3. Disque doseur - alvéoles 5 mm` | Ø 5 × 6,5 mm | ≈ 0,13 ml |
| `3. Disque doseur fin - alvéoles 3,5 mm` | Ø 3,5 × 6,5 mm | ≈ 0,06 ml (granulés ≤ 1,5 mm) |

Le diamètre est gravé sous le disque. Granulés et micro-granulés ; les paillettes passent mal (elles s'accrochent).

## Moteur : N20 12 V, 10 tr/min

**Motoréducteur N20 (GA12-N20) 12 V, 10 tr/min** (réduction ≈ 1:1000, axe en D de 3 mm × 10 mm, 12 × 10 × 26 mm,
longueur 24 à 27 selon la réduction : réglable `n20_long`), quelques euros, ≈ 30 à 60 mA : branché directement sur
le relais 14 (+ 12 V commuté / − 12 V), connecteur GX-12 « NOURRISSEUR » (4 broches, 3 et 4 non câblées) du boîtier.

- 10 tr/min ⇒ 1 tour en 6 s ⇒ **une alvéole toutes les 0,5 s**, soit la plus petite durée de portion de l'appli :
  sur la page **Nourrissage**, « durée d'une portion » = **0,5 s ⇒ 1 alvéole** (≈ 0,06 ou 0,13 ml), 1 s ⇒ 2, etc.
  Régler avec « Tester une portion ».
- Couple largement suffisant (le réducteur 1:1000 ne force pas sur un disque de 50 mm), et le moteur ne tourne
  plus dès que le relais retombe (pas d'inertie).
- **Le sens de rotation n'a pas d'importance** : pas de polarité à respecter.
- Si tu ne trouves que du 15 tr/min, ça marche aussi : une alvéole toutes les ≈ 0,33 s (régler la durée en
  conséquence, ou imprimer un disque à 8 alvéoles : `poches_n = 8`).

## À imprimer (PETG de préférence, 0,2 mm, 3 périmètres)

Tout s'imprime **sans support**, dans le sens des fichiers.

| Fichier (`stl/`) | Pièce | Encombrement | Impression |
|---|---|---|---|
| `1. Socle noir.stl` | socle : logement du moteur, sortie du câble (côté pièce), trou de chute, prise de la potence | Ø 62 × 42 | debout, dessous sur le plateau (tronc de cône ≤ 45°) |
| `2. Potence - vitre 8 mm noir.stl` | **pince pour vitre de 8 mm** + tube de descente + embout | 35 × 22 × 62 | debout, jambes sur le plateau (tube à 50°, bout coupé à 45°) |
| `2. Potence - vitre 10 mm noir.stl` | la même pour une **vitre de 10 mm** | 36 × 22 × 62 | idem |
| `3. Disque doseur - alvéoles 5 mm rouge.stl` | disque standard | Ø 50 × 6,5 | à plat |
| `3. Disque doseur fin - alvéoles 3,5 mm rouge.stl` | disque pour très petites quantités | Ø 50 × 6,5 | à plat |
| `4. Trémie noir.stl` | réserve avec entonnoir | Ø 67 × 84 | **ouverture sur le plateau** (pentes à 45°) |
| `5. Couvercle à dessiccant rouge.stl` | couvercle avec godet à dessiccant (Ø 54 × 12 utiles, fond à fentes de 1,5 mm) | Ø 65 × 16,5 | **fond à fentes sur le plateau** (plafond du godet à 45°, bord de 2,25 mm en porte-à-faux) |
| `6. Capuchon poisson-clown rouge.stl` | ferme le godet, **poisson-clown en relief** (1,2 mm, bandes + 0,6 mm) | Ø 48,6 × 7,3 | bouchon sur le plateau, poisson vers le haut (bouchon plein, 15 % de remplissage) |
| `7. Bouchon moteur rouge.stl` | ferme le logement du moteur par-dessous | 18 × 16 × 6 | à plat |

Une seule potence (celle de ta vitre : **8 mm**) et un ou deux disques. `assemblage.stl` / `.3mf` : ensemble monté
avec la vitre, pour visualiser (pas à imprimer).

## Montage

Le **moteur se loge dans le socle**, debout, axe vers le haut, juste sous le disque : il entre **par-dessous** dans
le logement rectangulaire au centre du socle (vue éclatée), et le bouchon referme ce logement.

1. **Potence** : enfoncer son embout (méplat vers le haut : il n'entre que dans ce sens) dans la prise inclinée sous le
   socle, côté opposé à la sortie du câble, et **coller** (époxy ou cyanoacrylate gel, 24 h avant usage) : l'embout
   et la face de la potence épousent le dessous du socle. Vérifier avant de coller que le trou de chute et le tube sont
   bien dans l'alignement (on voit le jour en regardant par le trou de chute).
2. Souder 2 fils au moteur (isoler les soudures), ou un câble 2 fils Ø ≤ 4,5 mm.
3. Passer les fils **par le trou de sortie de câble** (Ø 5, sur la face inclinée du dessous, côté pièce) : de
   l'extérieur vers le logement du moteur, ressortir par le bas du logement, souder.
4. Enfoncer le moteur par-dessous dans son logement, axe vers le haut (il traverse la sole), puis le **bouchon** : ses
   2 nervures plaquent le moteur contre la sole. Une goutte de colle ou de silicone autour du bouchon et dans le trou
   du câble.
5. Poser le **disque** dans son logement, trou en D sur l'axe (il descend jusqu'à la sole ; il doit tourner librement).
6. Poser la **trémie** (l'ergot de la jupe dans l'encoche du socle), la remplir.
7. Mettre un sachet de gel de silice (≈ 1 g, 30 × 40 mm) ou des billes (≥ 2 mm) dans le **godet du couvercle**, fermer
   avec le **capuchon** (encoche à côté pour le soulever à l'ongle), poser le couvercle sur la trémie (bord évasé
   pour le soulever). Changer ou régénérer le dessiccant quand il a changé de couleur.
8. Accrocher sur la **vitre de côté** : le bras repose sur le chant, le corps du nourrisseur côté pièce, le tube
   au-dessus de l'eau. Le bourrelet de la jambe côté pièce serre la vitre. Le nourrisseur est à ≈ 4 cm au-dessus
   du haut de la vitre ; il faut ≈ 8 cm de place côté pièce. L'eau doit rester à plus de 1 cm sous le haut de la vitre.
9. Câble 2 fils (le long de la vitre, côté pièce) jusqu'à la fiche GX-12 « NOURRISSEUR » (− 12 V broche 1, + 12 V
   commuté broche 2). Page Nourrissage : durée d'une portion 0,5 s, « Tester une portion », ajuster.

Ne pas placer le bout du tube juste au-dessus d'une sortie d'eau qui éclabousse, et nettoyer disque, trémie et tube de
temps en temps (tout se démonte sans outil, sauf la potence collée au socle).

## Modifier

`nourrisseur.scad` (OpenSCAD) : `vitre` (épaisseur), `poche_d` / `poches_n` (alvéoles), `tremie_h` (contenance),
`fenetre_a` (ouverture de la fenêtre), cotes du moteur, potence (`angle_chute`, `x_ext` / `z_vitre` : position de la
vitre sous le socle, `jambe`, `serrage`), godet (`godet_h`, `fente`), `poisson_l` / `relief` (poisson du capuchon,
dessiné d'après `svg/`, copie des formes de `public/build/img/clownfish.svg`). `piece = "coupe"` : vue en coupe,
`piece = "eclate"` : vue éclatée. Régénérer avec `make impression-3d` (à la racine du dépôt).
