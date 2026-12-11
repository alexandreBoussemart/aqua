# Couvercle du refuge

Couvercle du refuge avec l'**éclairage LED** dessous, protégé par une **plaque de plexi** tenue par un cadre, **ventilé**
par un ventilateur de 60 × 60. Le **boîtier de soudure** de l'éclairage est sur le dessus, et le câble s'y débranche
par une **embase GX-12**. Il reprend le modèle SketchUp de l'utilisateur (`sources/couvercle refuge.skp`). Source
paramétrable : `couvercle-refuge.scad`.

![Ensemble monté](apercu.png)

![Intérieur : rebords, plexi et cadre, grille du ventilateur, fentes d'aération](apercu-interieur.png)

## Principe

- **Refuge** : 181 × 161 à l'extérieur du rebord du haut (rebord de 10 mm tout autour). Un couvercle d'une pièce qui
  l'entoure ferait 188 × 168, trop grand pour le plateau de 180. Il est donc en plusieurs pièces :
  - un **corps** de **179 × 162 × 23** (fond et parois de 3 mm) ;
  - **4 pieds d'angle rouges** (cornières) séparés. Chacun emboîte un coin du corps et y est **vissé par 2 vis**
    (une par branche) dans la colonne d'angle du corps. Il descend de 11 mm autour du coin du rebord du refuge et s'y
    pose par un **bloc d'angle**.
- **Vis partout au lieu des clips** (demande de l'utilisateur) : vis de **2 mm autotaraudeuses à tête fraisée**,
  comme sur le boîtier Reef Pi (avant-trous Ø 1,7, passages Ø 2,4 fraisés). Liste au § Visserie.
- Comme sur le modèle d'origine, le dessus est à **34 mm au-dessus du rebord** et le bas du corps à **11 mm** : de
  l'air et le passage des tuyaux tout autour, sauf aux angles.
- Le corps est monté **à l'envers de l'impression** : le fond est le dessus, et le **ruban LED** se colle sous le
  fond, entre les parois.
- **Plexi** :
  - il est posé sur des **rebords** qui font tout le tour, **10 mm sous le fond**, ses **4 coins coupés à 45°**
    pour laisser la place à 4 **colonnes d'angle** du corps ;
  - un **cadre rouge** de 7 mm le tient en place. Le cadre est **vissé sur les colonnes** (4 vis, une par angle) ;
  - le cadre cache la tranche du plexi et les rebords. Il n'y a pas de colle, et le plexi se démonte pour le
    nettoyer.
- **Ventilation** :
  - un **ventilateur 60 × 60 × 10 en 12 V**, au centre du dessus, aspire l'air chaud de l'espace des LED (entre le
    fond et le plexi) à travers une grille du fond ;
  - l'air frais entre par des **fentes** dans les 4 parois, dans ce même espace, au-dessus du plexi ;
  - le ventilateur est pris sous un **capot-grille rouge**. Le capot est
    **vissé par 4 vis** passées de l'intérieur du couvercle (côté LED) dans ses 4 bossages d'angle : rien ne se
    voit sur le dessus.
- **Dessus** : coraux, poisson-clown, chirurgien, chelmon et bulles **gravés au trait** (1,2 mm), et « **REFUGE** »
  gravé en plein, à 0,6 mm de profondeur. Ils sont gravés en miroir sur la face contre le plateau d'impression, et se
  lisent à l'endroit une fois le couvercle retourné. Au trait, le plafond de chaque gravure n'est qu'un pont de
  1,2 mm (2,5 mm pour les lettres), au lieu de 30 mm pour une silhouette pleine.
- **Boîtier de soudure** sur le dessus, comme ceux du filtre à rouleau et de l'osmolateur :
  - un **trou de Ø 10** dans son fond et dans le couvercle descend dans l'espace des LED ;
  - les fils du ruban et du ventilateur y montent et se soudent sur une **embase GX-12 4 broches** vissée dans le
    capuchon. C'est le connecteur « Éclairage refuge » du boîtier du Pi : **broche 1 = −12 V éclairage**,
    **broche 2 = +12 V éclairage** (commuté par le relais 9), **broche 3 = +12 V ventilateur** (même relais 9), **broche 4 = −12 V
    ventilateur** ;
  - le ventilateur est commandé par le **même relais 9** que l'éclairage : il tourne quand l'éclairage est allumé ;
  - la cavité se remplit de **silicone**, puis on la ferme avec le capuchon ;
  - le boîtier est tenu par **2 vis** passées de l'intérieur du couvercle (côté LED) dans 2 plots de sa cavité.

## À imprimer (tout tient sur le plateau de 180)

| Fichier (`stl/`) | Pièce | Encombrement | Impression |
|---|---|---|---|
| `1. Corps du couvercle noir.stl` | corps : rebords du plexi, 4 colonnes d'angle (vis du cadre et des pieds), fentes d'aération, grille du ventilateur, passages fraisés des vis du capot et du boîtier, décor gravé | 179 × 162 × 23 | dessus sur le plateau, tel qu'exporté. Sans support : dessous des rebords à 45°, fentes en pointe ; seuls les plafonds des gravures au trait, à 0,6 mm, sont de petits ponts (1,2 mm, 2,5 mm pour les lettres), et le haut des 8 avant-trous horizontaux des pieds (Ø 1,7) |
| `2. Pieds d angle rouge - x4.stl` | les 4 pieds : 2 droits et 2 en miroir (coins opposés), bulles gravées | 75 × 97 × 29 | couchés sur leur face extérieure, tels qu'exportés, sans support (bloc d'angle en pente à 45° vers le haut ; trou de vis de la branche x horizontal, Ø 2,4) |
| `3. Cadre plexi rouge.stl` | cadre du plexi, 4 trous fraisés dans les angles | 172 × 155 × 3 | à plat, face vue (chanfreinée) sur le plateau |
| `4. Capot ventilateur rouge.stl` | capot-grille du ventilateur, 4 bossages d'angle avec avant-trous | 79 × 79 × 14 | grille sur le plateau |
| `5. Boitier de soudure noir.stl` | boîtier, trou des fils, 2 plots de vis dans la cavité, poisson-clown gravé sur le flanc | 36 × 60 × 28 | fond sur le plateau |
| `6. Capuchon GX-12 rouge.stl` | ferme la cavité, trou de l'embase GX-12 avec un bossage dessous, poisson-clown gravé | 36 × 60 × 5 | dessus sur le plateau |

`assemblage.stl` / `.3mf` : ensemble monté sur le haut du refuge, avec le plexi et le ventilateur schématiques. Ce n'est **pas à
imprimer**.

## À acheter

- Plaque de plexi de **172 × 155 × 4 mm**, **les 4 coins coupés à 45° à 17 mm** sur chaque bord (place des
  colonnes d'angle).
- Ventilateur **60 × 60 × 10 mm, 12 V** (2 fils). Le capot laisse 2 mm de jeu en largeur et en hauteur.

## Visserie

Vis de **2 mm autotaraudeuses à tête fraisée** (pas d'écrou : tous les trous sont des avant-trous) :

| Pièce | Vis | Passées |
|---|---|---|
| Pieds (branche du flanc) | 4 × M2 × 10 | de l'extérieur du pied |
| Pieds (branche du bout, avec la cale) | 4 × M2 × 12 | de l'extérieur du pied |
| Capot du ventilateur | 4 × M2 × 10 | de l'intérieur du couvercle (côté LED) |
| Boîtier de soudure | 2 × M2 × 10 | de l'intérieur du couvercle (côté LED) |
| Cadre du plexi | 4 × M2 × 8 | côté vu du cadre |

## Montage

1. **LED** : coller le ruban sous le fond. Passer ses fils par le trou de Ø 10.
2. **Ventilateur** : le poser sur la grille du dessus, **étiquette vers le haut** (il souffle du côté de l'étiquette,
   donc vers le capot). Faire passer ses fils dans la grille, puis dans l'espace des LED jusqu'au trou de Ø 10.
   Poser le capot par-dessus et le visser par l'intérieur du couvercle : 4 vis M2 × 10.
3. **Boîtier** : le poser sur le dessus, au-dessus du trou des fils (les 3 trous se superposent) et le visser par
   l'intérieur du couvercle : 2 vis M2 × 10.
4. **Plexi** (en dernier, il cache les vis du capot et du boîtier) : le poser sur les rebords, coins coupés contre
   les colonnes, puis visser le cadre par-dessus : 4 vis M2 × 8 dans les angles. Pour nettoyer le plexi, dévisser
   le cadre.
5. **Soudures** :
   - fils du ruban et du ventilateur ensemble sur l'embase GX-12 (1 = −12 V, 2 = +12 V) ;
   - visser l'embase dans le capuchon, broches vers le haut ;
   - remplir la cavité de silicone et poser le capuchon.
6. **Pieds** : emboîter un pied sur chaque coin du corps (les pieds « en miroir » vont sur 2 coins opposés) et le
   visser : M2 × 10 dans la branche du flanc, M2 × 12 dans celle du bout. Poser le couvercle sur le refuge : les pieds entourent les coins du rebord, et leurs blocs
   d'angle s'appuient dessus.

## Modifier

`couvercle-refuge.scad` permet de changer :
- les cotes du refuge (`refuge`), du corps et des pieds (`coin`, `pied_bas`, `bloc`) ;
- le plexi et le cadre (`plexi_dz`, `plexi_ep`, `cadre_l`) ;
- le ventilateur (`vent`, `vent_uv`) et les fentes (`fente`, `fente_pas`) ;
- la position du boîtier (`boite_uv`, vue de dessus) ;
- le décor (`decor()`).

Les vérifications (`assert`) contrôlent :
- la taille du corps par rapport au plateau ;
- la place de l'embase, des plots du boîtier et des vis du capot ;
- les colonnes d'angle (hors des fentes), les vis du cadre et des pieds, et les coins coupés du plexi ;
- les fentes sous le plexi ;
- le bloc d'angle par rapport au rebord du refuge.

```bash
make impression-3d     # régénère tous les STL, dont refuge/stl/
```

Collisions vérifiées par intersection dans l'ensemble monté (volume nul) : refuge, corps, pieds, cadre, plexi, capot,
ventilateur et boîtier.
