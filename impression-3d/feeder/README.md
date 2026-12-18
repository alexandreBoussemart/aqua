# Nourrisseur automatique (à imprimer)

Nourrisseur à **disque doseur** pour l'appli MyReefPi (relais 14 « nourrisseur », moteur 12 V, page **Nourrissage**),
accroché par une pince sur une vitre de l'aquarium (vitre de côté, 8 mm, sans renfort). Fait pour distribuer de
**très petites quantités** de granulés.

**Version extérieure** : tout le nourrisseur (moteur, disque, trémie) est **hors de l'aquarium**, côté pièce, au-dessus
du haut de la vitre. Seul le bout d'un **tube de descente** incliné passe au-dessus de l'eau : l'humidité qui monte de
l'aquarium n'atteint presque plus la nourriture (environ 1 cm² ouvert au-dessus de l'eau au lieu de tout le dessous du
socle).

**Forme d'œuf** (Ø 75, ≈ 10 cm de haut), posé sur sa pointe : dessous du socle arrondi, trémie noire et couvercle en
dôme rouge qui continuent la même courbe, le plus large au joint du verrou, où une **bague rouge cannelée** sert de
prise ; **décor récifal en relief** ton sur ton sur l'avant (coraux, poisson-clown, bulles), poisson-clown en relief
sur le capuchon.

**Deux nourrisseurs** : celui des **poissons** (granulés, relais 14, connecteur « NOURRISSEUR », STL dans `stl/`) et
celui des **coraux** (nourriture en poudre, relais 15, connecteur « CORAUX », STL dans **`stl/coraux/`**). La version
coraux a les mêmes pièces, avec deux repères pour ne pas les confondre : un **corail en relief sur le capuchon** à la
place du poisson-clown et un **petit corail gravé sur le socle**, à gauche du cadenas ouvert (c'est le socle qui est
câblé sur le connecteur). Elle a aussi le **disque fin** (alvéoles Ø 3,5, ≈ 0,06 ml). Pour la poudre : une nourriture
qui coule bien, toujours sèche (dessiccant changé régulièrement) ; régler la portion avec « Tester une portion »
(1 s = 2 alvéoles par défaut). `variante = "coraux"` dans `nourrisseur.scad`.

![Ensemble](apercu-3d.png) ![Version coraux](apercu-coraux.png) ![Vue éclatée](apercu-eclate.png) ![Coupe](apercu-coupe.png) ![Verrou quart de tour](apercu-verrou.png)

## Principe

La nourriture est dans la **trémie** (≈ 53 ml) dont le fond en entonnoir mène à une petite fenêtre, côté pièce.
Sous la fenêtre tourne le **disque doseur** (12 alvéoles traversantes) : chaque alvéole qui passe sous la fenêtre se
remplit, le bord de la fenêtre l'arase (quantité toujours la même), puis elle tourne à plat sur la sole du socle et se
vide à l'opposé (180°, côté aquarium) dans le **trou de chute**. Les granulés descendent ensuite le **tube de la
potence** (pente de 50°), qui passe au-dessus de la vitre et s'ouvre vers le bas, à environ 1 cm de la vitre côté eau.

Contre l'humidité :

- la trémie n'est jamais ouverte sur le tube : le disque fait écran, seule l'alvéole qui se vide est face au tube ;
- le bout du tube est coupé en biais, ouverture tournée vers le bas : une goutte de condensation retombe dans le bac ;
- le **couvercle** (dôme) contient une **chambre à dessiccant** (≈ 6 ml de billes de gel de silice) qui assèche l'air
  de la trémie à travers son fond ajouré ; on la remplit en enlevant le **capuchon** au poisson-clown, sans ouvrir la
  trémie.

| Disque | Alvéole | Par alvéole |
|---|---|---|
| `3. Disque doseur - alvéoles 5 mm` | Ø 5 × 5,6 mm | ≈ 0,11 ml |
| `3. Disque doseur fin - alvéoles 3,5 mm` | Ø 3,5 × 5,6 mm | ≈ 0,05 ml (granulés ≤ 1,5 mm) |

Le diamètre est gravé sous le disque. Granulés et micro-granulés ; les paillettes passent mal (elles s'accrochent).

## Moteur : N20 12 V, 10 tr/min

**Motoréducteur N20 (GA12-N20) 12 V, 10 tr/min** (réduction ≈ 1:1000, axe en D de 3 mm × 10 mm, 12 × 10 × 26 mm,
longueur 24 à 27 selon la réduction : réglable `n20_long`), quelques euros, ≈ 30 à 60 mA : branché directement sur
le relais 14 (+ 12 V commuté / − 12 V), connecteur GX-12 « NOURRISSEUR » (4 broches, 3 et 4 non câblées) du boîtier
(nourrisseur des coraux : relais 15, connecteur « CORAUX », même brochage).

- 10 tr/min ⇒ 1 tour en 6 s ⇒ **une alvéole toutes les 0,5 s**, soit la plus petite durée de portion de l'appli :
  sur la page **Nourrissage**, « durée d'une portion » = **0,5 s ⇒ 1 alvéole** (≈ 0,06 ou 0,12 ml), 1 s ⇒ 2, etc.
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
| `1. Socle noir.stl` | socle (bas de l'œuf) : logement du moteur, sortie du câble (côté pièce), trou de chute, prise de la potence, 3 ergots du verrou, cadenas 🔓 → 🔒 gravés sous le joint | Ø 75 × 41,8 | debout, dessous sur le plateau (cône à 45° puis congé) |
| `2. Potence - vitre 8 mm noir.stl` | **pince pour vitre de 8 mm** + tube de descente + embout | 35 × 22 × 62 | debout, jambes sur le plateau (tube à 50°, bout coupé à 45°) |
| `2. Potence - vitre 10 mm noir.stl` | la même pour une **vitre de 10 mm** | 36 × 22 × 62 | idem |
| `3. Disque doseur - alvéoles 5 mm rouge.stl` | disque standard | Ø 49,4 × 5,6 | à plat (bord du dessous chanfreiné) |
| `3. Disque doseur fin - alvéoles 3,5 mm rouge.stl` | disque pour très petites quantités | Ø 49,4 × 5,6 | à plat |
| `4. Trémie noir - bague rouge.stl` | milieu de l'œuf : réserve ≈ 53 ml en entonnoir, manchon de 10 mm à 3 rainures en L (verrou quart de tour), bague de 45 cannelures, index ▼, décor récifal en relief, alésage du couvercle | Ø 75 × 50 | **haut sur le plateau** (paroi à moins de 30°, dedans à ≥ 45°) ; **changement de filament à 41 mm** (noir → rouge : les 9 derniers mm = la bague) |
| `5. Couvercle à dessiccant rouge.stl` | dôme : portée conique à 45° et bout cylindrique dans la trémie, ergot de détrompage, chambre à dessiccant (≈ 6 ml, fond à fentes de 1,5 mm) | Ø 54 × 19,5 | **fond à fentes sur le plateau** (plafond de la chambre à 45° ; 1 mm de porte-à-faux sous le bord) |
| `6. Capuchon poisson-clown rouge.stl` | ferme la chambre, **poisson-clown en relief** (1,2 mm, bandes + 0,6 mm) | Ø 32,7 × 11,6 | goulot sur le plateau, poisson vers le haut |
| `7. Bouchon moteur rouge.stl` | ferme le logement du moteur par-dessous | 18 × 16 × 6 | à plat |
| **`coraux/`** | **nourrisseur des coraux** : les mêmes pièces (potences 8 et 10 mm, disque fin seulement), sauf : | | |
| `coraux/1. Socle coraux noir.stl` | socle avec un **petit corail gravé** (4,6 mm) à gauche du cadenas ouvert | Ø 75 × 41,8 | comme le socle |
| `coraux/6. Capuchon corail rouge.stl` | capuchon avec un **corail en relief** (24 mm, bouts des branches + 0,6 mm) à la place du poisson-clown | Ø 32,7 × 11,6 | comme le capuchon |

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
6. Poser la **trémie** (verrou quart de tour, ![verrou](apercu-verrou.png)) : mettre l'**index ▼** gravé au bas de
   la trémie en face du **cadenas ouvert** 🔓 gravé sur le socle (côté pièce), la poser à fond (les 3 ergots du socle
   entrent dans les 3 rainures du manchon ; un seul sens, l'ergot large n'entre que dans la rainure large), puis la
   **tourner d'environ 35° dans le sens des aiguilles d'une montre** (vu de dessus, flèche du socle) en la tenant par
   sa bague rouge, jusqu'au **clic**, index en face du **cadenas fermé** 🔒. Le fond des rainures monte en rampe : la
   trémie se plaque sur le bord du socle ; la fenêtre est alors au-dessus des alvéoles. Pour l'enlever : tourner dans
   l'autre sens, soulever. La remplir.
7. Verser des billes de gel de silice (≥ 2 mm, ≈ 6 ml) dans la **chambre du couvercle** par le goulot, fermer avec le
   **capuchon** (méplat du goulot : un seul sens ; encoche côté aquarium pour le soulever à l'ongle). Poser le
   couvercle sur la trémie, **ergot côté aquarium** (dans l'encoche de l'alésage : le poisson regarde la pièce) ; il
   se centre sur sa portée conique. Changer ou régénérer le dessiccant quand il a changé de couleur.
8. Accrocher sur la **vitre de côté** : le bras repose sur le chant, le corps du nourrisseur côté pièce, le tube
   au-dessus de l'eau. Le bourrelet de la jambe côté pièce serre la vitre. Le nourrisseur est à ≈ 4 cm au-dessus
   du haut de la vitre ; il faut ≈ 8 cm de place côté pièce. L'eau doit rester à plus de 1 cm sous le haut de la vitre.
9. Câble 2 fils (le long de la vitre, côté pièce) jusqu'à la fiche GX-12 « NOURRISSEUR » (− 12 V broche 1, + 12 V
   commuté broche 2). Page Nourrissage : durée d'une portion 0,5 s, « Tester une portion », ajuster.

Ne pas placer le bout du tube juste au-dessus d'une sortie d'eau qui éclabousse, et nettoyer disque, trémie et tube de
temps en temps (tout se démonte sans outil, sauf la potence collée au socle).

## Jeux (pièces qui doivent bouger ou s'emboîter)

| Où | Jeu | Réglage |
|---|---|---|
| disque dans son logement (Ø 50,8) | 0,7 mm de chaque côté | `disque_d`, `logement_d` |
| disque sous la trémie | 1,2 mm (disque de 5,6 mm depuis le 2026-12-16, 6,2 avant : le socle n'a pas changé) | `disque_ep`, `jeu_dessus` |
| manchon de la trémie autour du socle | 0,4 mm de chaque côté | `jeu_jupe` |
| ergots dans les rainures | 0,4 mm au bout et au-dessus, entrées 0,4 mm plus larges de chaque côté | `jeu_ergot` |
| sous les ergots (rampe du verrou) | 0,5 mm à l'entrée → serrage de 0,05 verrouillé ; bosse de 0,2 sous chaque ergot qui tombe dans un creux en fin de course (clic) | `verrou_entree`, `verrou_serrage`, `verrou_cran` |
| bas de la trémie / épaulement du socle | 0,5 mm (ligne de joint, la trémie porte sur le bord du socle) | `jeu_joint` |
| couvercle dans la trémie | posé sur une portée plate de 0,8 mm ; 0,25 mm autour du bout cylindrique et sur la portée conique ; ergot de détrompage 0,25 à 0,5 mm dans son encoche | `portee`, `jeu_couvercle`, `detrompeur` |
| capuchon dans le couvercle | posé sur son cône à 45° (centré), 0,15 mm autour du goulot et du bord ; il dépasse de 0,4 | `jeu_capuchon`, `capuchon_haut` |

Les hauteurs tombent sur des couches de 0,2 mm (socle 11,8, disque 5,6). La forme d'œuf demande de réimprimer
**socle, trémie, couvercle et capuchon** (la trémie cylindrique et l'ancien couvercle ne vont plus) ; disque, potence et
bouchon ne changent pas. Emboîtements vérifiés en simulation : trémie verrouillée (serrage seul), disque libre,
couvercle et capuchon en contact sans interférence, couvercle bloqué s'il est tourné (détrompeur), potence, moteur et
bouchon sans collision.
Verrou trop dur : baisser `verrou_cran` (0 = sans clic) ou `verrou_serrage` ; trop lâche : les monter de 0,05.
Pour la tenue dans le temps : socle et trémie en **PETG**, **4 périmètres** (ergots et rebord du manchon pleins).
Tout s'imprime sans support : dessous des ergots du socle à 45°, fond des rainures de la trémie à 45° dans le sens
d'impression (haut sur le plateau), plafond des rainures à plat ; dôme du couvercle ≤ 45° (assert).

## Modifier

`nourrisseur.scad` (OpenSCAD) : `vitre` (épaisseur), `poche_d` / `poches_n` (alvéoles), forme d'œuf (`oeuf_r`, `oeuf_h`,
`tremie_haut` = contenance, `oeuf_haut`, `socle_rb`, `conge`), bague (`anneau_h`, `cannelures`), décor (`scene_recif()`,
`relief_ep`, modules de `../boitier-myreefpi/decor.scad`), verrou (`ergots_a`, `ergots_l`, `verrou_rot`, `verrou_*`),
`fenetre_a` (ouverture de la fenêtre), cotes du moteur, potence (`angle_chute`, `x_ext` / `z_vitre` : position de la
vitre sous le socle, `jambe`, `serrage`), couvercle (`portee`, `siege`, `emboitement`, `detrompeur`, `ouverture_r`, `fente`), `poisson_l` / `relief` (poisson du capuchon,
dessiné d'après `svg/`, copie des formes de `public/build/img/clownfish.svg`). `piece = "coupe"` : vue en coupe,
`piece = "eclate"` : vue éclatée. Régénérer avec `make impression-3d` (à la racine du dépôt).
