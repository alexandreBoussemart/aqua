# Filtre à rouleau en triangle (décante 23 × 32 cm)

Le Rollermat « Paragon » ([printables.com/model/80776](https://www.printables.com/model/80776-filtr-automatyczny-150mm-rollermat-paragon-rollerm/files)),
déjà rétréci à 113 mm pour les rouleaux Red Sea, est **replié en triangle** : au lieu
d'un bac en U avec un rouleau de chaque côté (≈ 356 mm de long), le bac est en **V** et les deux rouleaux
sont **au-dessus du bac**, écartés (entraxe 182 mm) pour laisser descendre entre eux un **tuyau Ø 50 (ou 40) et un
tuyau Ø 25**.

| | Original 113 mm | Triangle |
|---|---|---|
| Longueur (sens du papier, profondeur de la décante, 32 cm max.) | ≈ 356 mm | **280 mm** (flasques des rouleaux) |
| Largeur (axe des rouleaux, moteur → fixation vitre) | ≈ 257 mm | 257 mm (inchangé) |
| Hauteur (sous le bac → haut des flasques) | ≈ 221 mm | **255 mm** |
| Bac | 161 × 174 × 155, U | **130 × 176 × 174, V de 145 mm de profondeur** (pentes à 20°, fond de 60 mm) |

`preview-3d.png` / `preview-profile.png` : ensemble monté. `stl/Assembly_triangle.stl` / `.3mf` (noir, rouge, papier, tuyaux en bleu) :
à ouvrir dans le trancheur pour voir le résultat, **pas à imprimer**.

## Notice (PDF)

[`notices/notice-de-montage.pdf`](notices/notice-de-montage.pdf) : pièces à imprimer et déjà imprimées, matériel,
chemin du papier en coupe (niveaux du flotteur et du déversoir), montage pas à pas en 8 étapes (plaques, tiges et
butée, rouleaux et moteur, papier, fixation sur la vitre, flotteur vertical, boîtier de soudure et passe-câbles,
mise en place et tuyaux), brochage du GX-12 n° 3 « Filtre », vérifications à la mise en eau. À refaire si le filtre change.

## À imprimer (5 pièces nouvelles, toutes < 180 × 180 × 180)

| Fichier (`stl/`) | Pièce | Encombrement | Impression |
|---|---|---|---|
| `1. Tank triangle 113mm black - reprint.stl` | bac en V (avec les 12 pions des plaques et le bord de déversement) | 151 × 176 × 174 | debout, ouverture en haut, **sans support** : rien au-delà de 45° (vérifié sur le STL) : pentes à 20° de la verticale, dessous du bec à ≈ 48°, bourrelet des lèvres raccordé aux parois par un chanfrein à 45°, pions, cales et bossages en goutte pointe en bas, trous horizontaux (tiges, languette) et haut des fentes en goutte pointe en haut, dessous de la languette chanfreiné |
| `2. Clean Roll Holder triangle left black - reprint.stl` | rouleau propre, plaque côté moteur | 143 × 95 × 9 | à plat (rebord vers le haut) |
| `2. Clean Roll Holder triangle right black - reprint.stl` | rouleau propre, plaque côté flotteur, **crochet de la fixation sur la vitre** (4. P2, forme d'origine) | 143 × 95 × 15 | à plat, **supports sous la tête du crochet** (elle déborde de 4,5 mm de chaque côté de la tige) |
| `3. Dirty Roll Holder triangle left motor black - reprint.stl` | rouleau sale, plaque du support moteur | 136 × 95 × 9 | à plat |
| `3. Dirty Roll Holder triangle right black - reprint.stl` | rouleau sale, plaque côté flotteur, **crochet de la fixation sur la vitre** (4. P2, forme d'origine) | 136 × 95 × 15 | à plat, **supports sous la tête du crochet** (elle déborde de 4,5 mm de chaque côté de la tige) |

### Flotteur vertical (celui de l'osmolateur) : 3 pièces de plus

| Fichier (`stl/`) | Pièce | Encombrement | Impression |
|---|---|---|---|
| `7. Float Mount - P5 (Vertical Sensor Bracket) black.stl` | équerre : patte sur la barre du support, tablette du capteur | 32 × 39 × 42 | tablette sur le plateau, sans support (trou de la vis en goutte, logement de la tête avec un pont de 10 mm) |
| `7. Float Mount - P6 (Bolt) black.stl` | vis imprimée (tête hexagonale de 18) | 21 × 18 × 32 | tête sur le plateau |
| `7. Float Mount - P7 (Knob Nut) black.stl` | écrou à molette | Ø 26 × 10 | à plat |

Le support du flotteur d'origine (`7. Float Mount - P1`) attend un flotteur **à 90°** (horizontal, passé dans la
fente de la barre). L'**équerre** (`float-adapter.scad`) permet d'y mettre le **flotteur vertical** de
l'osmolateur (filetage M10, flotteur Ø 25 qui pend sous la tablette) :

- La patte se plaque sur la face de la barre **côté rouleau sale** (+y, loin du tuyau Ø 25) ; son **tenon** entre
  dans le lamage de la fente (17 × 4,5 mm) : l'équerre ne tourne pas.
- La **vis imprimée** passe de l'équerre vers l'autre face de la barre (tête prise dans la patte) ; la **molette**
  serre de l'autre côté. **Réglage de la hauteur** : desserrer la molette, faire glisser l'équerre, resserrer.
- Le capteur se visse dans la tablette comme sur l'osmolateur : filetage vers le haut à travers la tablette (joint
  torique dessous), écrou plastique dessus ; le flotteur pend à 3,5 mm de la patte.
- Les 2 entretoises `P4` ne servent plus.
- Plage de réglage : axe de la vis de **68 à 135 mm** au-dessus du dessous du bac, soit une bascule du flotteur vers
  **60 à 127 mm** (30 mm sous la tablette, à vérifier dans un verre d'eau comme pour l'osmolateur). Rester **sous
  la crête du déversoir (125 mm)**, avec de la marge : l'assemblage est réglé à 100 mm (bascule vers 92 mm),
  `flotteur_z` dans `filter-triangle.scad`. Vérifié sans collision avec le bac et le papier sur toute la plage.
- Filet de la vis : filet rond imprimé (Ø 12, pas de 3 mm, jeu de 0,4 mm dans la molette) ; si la molette force,
  augmenter `jeu_filet` dans `float-adapter.scad`.

### Boîtier de soudure et passe-câbles : 4 pièces de plus

| Fichier (`stl/`) | Pièce | Encombrement | Impression |
|---|---|---|---|
| `11. Splice Box - P1 (Box) black.stl` | boîtier de soudure, à cheval sur le haut de la fixation sur la vitre (P5) | 35 × 80 × 58 | debout, comme monté, sans support (pont de 7,6 mm au-dessus de la fente, trous en goutte, chanfrein à 45°) |
| `11. Splice Box - P2 (Cap) red.stl` | capuchon de la cavité, **embase GX-12 4 broches** (trou Ø 12,2), poisson-clown gravé | 35 × 80 × 5 | dessus sur le plateau |
| `11. Splice Box - P3 (Pin x2) black.stl` | goupille de fixation | Ø 11 × 21,5 | **2 fois**, tête sur le plateau |
| `12. Cable Clip (x8) black.stl` | passe-câble à coller (passage Ø 5,8) | 18 × 8 × 10,5 | **8 fois**, à plat |

Comme le bloc de l'osmolateur (`splice-box.scad`) :

- Le **boîtier** se pose à cheval sur le haut de la plaque **P5** de la fixation sur la vitre, au-dessus du crochet
  de la vitre (P9) et de l'eau. Il est tenu par **2 goupilles** passées de l'extérieur dans les 2 trous du haut de
  P5. Côté filtre, il passe au-dessus des plaques des supports de rouleau. Vérifié sans collision dans l'assemblage.
- **Embase GX-12 sur le dessus** : le filtre se débranche ici. Une **embase GX-12 4 broches** (une paire de plus :
  l'embase mâle va dans le capuchon, la fiche femelle de la paire au bout du câble) est vissée dans le capuchon,
  broches vers le haut (plaque de 3 mm avec le bossage dessous, cavité de 25 mm sous la plaque pour l'écrou, le corps
  et les cosses). Le câble vers le connecteur n° 3 « Filtre » du boîtier du Pi a une **fiche femelle à chaque
  bout**, câblée broche à broche (1 → 1 … 4 → 4). Fiche branchée : ≈ 45 mm au-dessus du capuchon (vérifié sans
  collision avec les tuyaux).
- **Soudures** : les **2 fils du flotteur** entrent par le **petit trou côté filtre** (Ø 4), les **2 fils du moteur**
  par le **trou du bout côté rouleau sale** (Ø 6, au droit des passe-câbles de la plaque, d'où ils arrivent) ; ils se
  soudent sur l'embase (même brochage que le n° 3 : broche 1 = − moteur, 2 = + moteur, 3 = flotteur,
  4 = flotteur / GND). Souder sur l'embase vissée dans le capuchon, gainer, remplir la cavité de **silicone**,
  poser le capuchon (les cosses s'enfoncent dans le silicone).
- **Passe-câbles**, à coller (cyanoacrylate gel ou époxy) : fils du moteur le long de la **paroi extérieure du bac
  côté rouleau sale** (+y, sous la lèvre, hors du chemin du papier) : **5 passe-câbles**, bord haut à 135 mm du
  dessous du bac, tous les 25 mm ; puis **3** sur la face extérieure de la plaque du rouleau sale côté vitre
  (à 140, 155 et 170 mm) pour monter vers le boîtier. Les **2 plaques du rouleau sale** ont un **trou de Ø 8**
  dans l'axe des passe-câbles de la paroi (à 125 mm du dessous du bac) : côté moteur, les fils du moteur
  descendent la face extérieure de la plaque et la traversent ; côté vitre, ils traversent la plaque tout droit
  et remontent vers le boîtier. Positions dans
  l'assemblage (`pc_paroi_*`, `pc_plaque` dans `filter-triangle.scad`), sans collision. Les 8 sont tous placés :
  en imprimer 1 ou 2 de plus pour les fils du flotteur et le câble dehors si besoin.
- Gravure « FILTRE » et poisson-clown sur la face côté pièce.

Les supports de rouleau ne sont plus une pièce en U qui s'accroche sur le bac mais **4 plaques plates** collées
sur les flancs du bac (sans vis métallique) (impression facile, sans support). **Le haut de chaque plaque est repris tel quel des supports
113 mm** : encoche de l'axe (mandrin 38 compris), fentes du support moteur et des clamps TPU.

## Pièces conservées (déjà imprimées, copiées ici sans modification)

Toutes les autres : mandrin 38 et axe moteur, flasques, clamp du rouleau sale, support et capot du moteur, clamps
TPU, tiges du bas avec manchons et écrous, support du flotteur, fixation sur la vitre (P2, P3, P4, P5 171 mm, P7, P9),
butées. Le bac en reprend les interfaces : trous Ø 10,8 et lamage de la tête des tiges, languette du flotteur
(3,4 mm, trou Ø 11).

**Butée (patin contre la vitre)** : **une seule** (au lieu de 2), tout en bas de la paroi droite du bac, au milieu,
entre les têtes des deux tiges (logement Ø 22,8 de 1 mm comme l'original). Imprimer 1 butée (4. P1) et 1 patin TPU
(10. P3) au lieu de 2. Le support vertical P5 doit s'arrêter au-dessus d'elle (haut de la butée à 25 mm du dessous
du bac ; dans l'assemblage, P5 descend à 44 mm).

**Bord de déversement** (comme sur le bac d'origine) : sur la paroi côté moteur, entre les plaques des supports,
une échancrure de 60 mm dont la crête est **20 mm sous les lèvres du papier** (125 mm du dessous du bac), prolongée
par un bec de 20 mm vers l'extérieur (plancher légèrement incliné, joues, dessous à 45°). Si le papier est colmaté et
que le filtre n'avance pas (flotteur, moteur, rouleau vide), l'eau déborde par là dans la décante au lieu de passer
par-dessus le papier ou les rouleaux. Côté moteur comme l'original : le jet ne tombe pas sur le flotteur.

## Montage

- **Plaques** : **aucune vis**. Chaque flanc du bac porte des **pions Ø 6 imprimés avec lui** (3 par plaque, 12 en
  tout, **en goutte pointe en bas** pour s'imprimer sans support ; les trous des plaques ont la même forme, 0,2 mm de jeu : la plaque ne peut se poser que dans le bon sens) qui traversent les trous de la plaque et dépassent de 1,5 mm : ils positionnent la plaque, on la colle.
  Colle : **cyanoacrylate gel** ou **époxy** (inertes une fois secs ; laisser sécher 24 h avant la mise en eau), sur la
  cale autour de chaque pion et dans le trou. Sans colle : écraser le bout de chaque pion au fer à souder (rivet).
  Dans les deux cas c'est définitif : les rouleaux se retirent par le haut, sans démonter les plaques.
  Rien ne dépasse à l'intérieur du bac côté papier.
- **Tiges du bas** : dans les deux angles du fond du V, comme avant (tête côté flotteur, manchon + écrou côté moteur) ;
  le papier passe entre la tige et l'angle.
- **Papier** : rouleau propre → descend le long de la paroi inclinée côté propre → sous la 1re tige → fond → sous la
  2e tige → remonte la paroi côté sale → rouleau sale. Il part et arrive **par le côté intérieur et le bas** des
  rouleaux, comme sur l'original : le sens du moteur ne change pas (s'il enroule à l'envers, inverser ses 2 fils).
- **Arrivée d'eau** : 84 mm entre les flasques, 86 mm entre les rouleaux de papier au pire (rouleau propre neuf
  Ø 94 d'un côté, rouleau sale plein Ø 98 de l'autre). Les deux tuyaux en **quinconce**, côté moteur (le côté
  flotteur est à éviter : le jet tomberait sur le flotteur) : Ø 50 au milieu, Ø 25 décalé de 20 mm vers le
  flotteur et de 32 mm vers le rouleau propre (vue de dessus dans `Assembly_triangle`). Bas des tuyaux 20 mm
  au-dessus des lèvres. Il reste ≈ 8 mm entre les tuyaux et le papier dans le pire cas, plus en temps normal ;
  avec un Ø 40 au lieu du Ø 50, ≈ 13 mm.
- **Flotteur** : languette sur la paroi droite, au milieu, 19 mm plus haut que l'original par rapport au fond (le V
  est plus profond) : le support du flotteur commence à 39 mm du fond. Régler la hauteur de déclenchement avec les
  entretoises (P4) après un essai en eau, en restant bien sous la crête du bord de déversement (125 mm) : le flotteur doit faire avancer le papier avant que
  l'eau ne passe par le déversoir.
- **Fixation sur la vitre** : pièces inchangées. Le support **P2** (Filter Mount) a une poche ouverte en haut à
  chaque bout : sur le bac d'origine, 2 crochets sortent de la paroi et on y descend P2, qui porte tout le filtre.
  Sur le bac en V, la paroi s'arrête à la lèvre et les plaques côté vitre sont devant : **les 2 crochets d'origine
  sont moulés sur les 2 plaques « right »**, de **la même forme** (découpés dans le bac d'origine, `1. Kosz.stl` de
  printables.com/model/80776, à partir de la face des plaques : `sources/Crochets P2 - bac d origine.stl`) : socle
  de 30 mm avec son congé, tige de 21 mm au dessous en pente, tête de 30 × 3,2 mm, de 138 à 159 mm du dessous du
  bac, centrés à 54 mm du milieu. P2 s'y pose comme sur l'original (vérifié : contact sans chevauchement, même
  jeu). Descendre P2 sur les 2 crochets, puis P3, P4, P5 (réglable en hauteur), P7 et P9 comme d'origine. Le poids
  du filtre passe par les collages des plaques sur les pions du bac.

## Modifier

Source paramétrable : `filter-triangle.scad` (entraxe et hauteur des rouleaux, pente et profondeur du V, fentes,
position des pions, bord de déversement `*_deversoir`…). Les plaques reprennent les têtes des supports d'origine
gardés dans `sources/` (supports 113 mm déjà imprimés, **pas à réimprimer** ; le bac et l'ensemble monté n'en
ont pas besoin : l'assemblage reprend les plaques déjà exportées). Le dossier est autonome : l'ancien
`roller-filter/` (bac en U) n'est plus dans le dépôt. Régénérer :

```bash
make impression-3d     # tous les STL, dont roller-filter-triangle/stl/ (seuls les 5 « - reprint » et l'assemblage sont régénérés)
```

Vérifié sur l'ensemble monté (intersections calculées) : aucune collision entre les nouvelles pièces et les pièces
conservées, hors celles qui existent déjà dans l'assemblage d'origine (TPU comprimés dans les fentes, support du
flotteur plaqué contre la paroi).
