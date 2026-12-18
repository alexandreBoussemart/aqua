# Boîtier MyReefPi v2 : version compacte

**150 × 80 × 102 mm** couvercle compris (**≈ 1,2 L**, contre 164 × 165 × 107 ≈ 2,9 L pour la
[v1](../boitier-myreefpi/README.md)). Même contenu : 16 connecteurs GX-12 + le **17ᵉ pour les sondes I²C**
(pH / ORP / salinité), Raspberry Pi 4 nu, module 8 relais HW-281, convertisseur 12 V → 5 V, ventilateur 40 mm et
une demi-plaque à souder. **Plus de carte GPIO en T** : fils Dupont femelles directement sur le Pi.

![Intérieur vu de l'arrière, sans le couvercle](apercu.png)
![Façade et couvercle](apercu-facade.png)

## Principe

- **Les connecteurs sont dans le fond imprimé.** Le boîtier s'imprime façade contre le plateau : trous ronds et
  numéros gravés nets, sans support. Il s'ouvre par l'arrière : **le couvercle est le dos**. Le boîtier est
  **simplement posé** sur une étagère, connecteurs vers l'avant (rien à visser au meuble).
- **Façade** : 17 GX-12 en 3 rangées de 6, **entraxe 22 × 22 mm** (32 × 24 en v1), **numéros seuls** (1 à 17,
  gravés au-dessus de chaque trou). Les noms sont sur la fiche de soudure et sur la page Câblage › Connecteurs.
  Les numéros 1 à 16 sont les mêmes qu'en v1 (ceux des câbles), 17 = SONDES I²C. L'emplacement de droite de la
  rangée du milieu reste libre pour l'embase d'alimentation.
- **Entrée 12 V** : embase GX-16 2 broches sur le **flanc droit**, gravée « IN 12 V ».
- **Trois couches** de l'avant vers l'arrière :
  1. les embases GX-12 et leurs soudures (28 mm derrière la façade) ;
  2. le **module 8 relais** parallèle à la façade, vissé sur 4 colonnes qui partent de la façade, relais et
     borniers vers l'arrière. Ses broches IN1-IN8 / VCC / JD-VCC sont sur le petit côté gauche : on plie les fils
     Dupont vers le haut, sous la platine ;
  3. la **platine** amovible (rouge), vissée sur 4 appuis des parois haute et basse. Elle porte :
     - le **Pi** : prises USB contre le flanc gauche, microSD vers le convertisseur, USB-C en bas (fiche coudée),
       connecteur GPIO en haut ;
     - le **convertisseur**, debout ;
     - la **demi-plaque à souder** de 2 × 6 cm (une plaque 4 × 6 coupée en long), qui sert à la répartition 5 V / 12 V
       (pas de bornier de masse : chaque capteur a sa broche GND du Pi, cf. fiche de soudure).
- Les fils passent par les **2 bandes libres** au-dessus et au-dessous du module relais et de la platine.
- **Ventilateur 40 mm 12 V** vissé sur le couvercle, en extraction par l'arrière. L'air entre par les fentes du
  dessus et des deux flancs, au niveau des relais. **Laisser 2 à 3 cm derrière le boîtier.**
- **Décor** : seulement le poisson-clown et « MyReefPi » gravés sur le dessus.

## À imprimer

| Fichier (`stl/`) | Pièce | Encombrement |
|---|---|---|
| `1. Boitier v2 noir.stl` | boîtier : façade aux 17 trous numérotés, GX-16 sur le flanc droit, fentes d'air, colonnes des relais, appuis de la platine, tubes des vis du couvercle ; **imprimé façade sur le plateau** | 150 × 80 × 99 mm |
| `2. Platine Pi rouge.stl` | platine ajourée : 4 plots du Pi, 2 plots du convertisseur, 4 colonnes de la demi-plaque, encoches des tubes ; plots vers le haut | 144 × 73 × 6,5 mm |
| `3. Couvercle ventilateur rouge.stl` | dos : grille et 4 trous du ventilateur, 4 vis fraisées ; face extérieure vers le haut | 150 × 80 × 3 mm |
| `4. Gabarit percage demi-plaque rouge.stl` | gabarit pour percer les 2 trous manquants de la demi-plaque : 2 pions dans les trous d'origine, 2 trous guides Ø 2,6 (foret de 2,5) | 24 × 64 × 5 mm |
| `assemblage.stl` / `.3mf` | ensemble posé **sans le couvercle**, en noir et rouge, pour voir l'intérieur (pas à imprimer) | 150 × 99 × 80 mm |

Tout s'imprime **sans support** : surplombs à 45° au plus, trou de la GX-16 en goutte, gravures en creux.

## Visserie

Toutes les vis sont des vis de 2 mm autotaraudeuses, dans des avant-trous Ø 1,7 :

| Usage | Vis |
|---|---|
| Module relais (4 colonnes) | 4 × M2 × 6 |
| Platine (4 appuis) | 4 × M2 × 6 |
| Pi (4 plots) | 4 × M2 × 6 |
| Demi-plaque (4 colonnes) | 4 × M2 × 6 |
| Convertisseur (2 pattes Ø 4) | 2 × M2 × 8 + rondelles |
| Couvercle (4 coins, têtes fraisées) | 4 × M2 × 10 |
| Ventilateur | 4 vis fournies avec lui |

## Montage

1. **GX-12 et GX-16** : visser les embases, souder les fils.
2. **Module relais** : le visser sur les 4 colonnes, puis câbler ses borniers. Les fils passent par les bandes du
   haut et du bas.
3. **Platine, hors du boîtier** : visser le convertisseur, la demi-plaque (percée avec le gabarit) et le Pi.
4. **Platine en place** : la visser sur ses 4 appuis, puis brancher les fils Dupont sur le Pi et la fiche USB-C
   coudée.
5. **Couvercle** : visser le ventilateur dessus, brancher ses 2 fils sur la demi-plaque, puis visser le couvercle.

Pour atteindre les borniers des relais : dévisser la platine (4 vis) et la sortir, les fils restent branchés.

## Points à vérifier avant d'imprimer

- **Fils Dupont des relais** : ils ont environ 3 mm sous la platine, à cet endroit au-dessus du boîtier des fiches.
  Si c'est trop juste, augmenter `p_platine` et `D` de la même valeur.
- **Embases GX-12** : prévu pour une collerette et un écrou de Ø 16 au plus (`collerette_r`, `gx_r`). Avec
  l'entraxe de 22, il reste 6 mm entre deux fiches pour les doigts.
- **Demi-plaque** : les 2 trous à percer sont à 18 mm du bord des trous d'origine, à 8 mm des bouts
  (`plaque_trous`), parce que les tubes des coins sont à côté.

## Modifier

Source paramétrable : `boitier-v2.scad`. Toutes les positions sont calculées depuis les cotes en tête du fichier,
et des `assert` vérifient l'implantation (GX-12, GX-16, relais, Pi, convertisseur, plaque, ventilateur, fentes).
L'ensemble monté en couleurs est dans `ensemble.scad`. Après une modification : `make impression-3d`. Les
collisions entre les pièces ont été vérifiées : seulement des contacts de volume nul.

## Notice (PDF)

[`notices/notice-de-montage.pdf`](notices/notice-de-montage.pdf) : 4 pages, pièces et visserie à cocher, façade
numérotée, les 5 étapes avec vues 3D, relais 8 à 15 (IN, GPIO, broche, sortie), masses directes par priorité,
signaux des capteurs et rallonges, vérifications avant la mise sous tension. Générée depuis le code
(`Connectors`, `GpioWiring`, `config/gpio.json`, `rangees` de `boitier-v2.scad`) par `make notices`
(`scripts/tools/pdf/`). La fiche de soudure de la v1 (`../boitier-myreefpi/notices/fiche-de-soudure-gx12.pdf`) reste
valable fil par fil pour les connecteurs 1 à 16.
