# Couvercle du refuge

Couvercle du refuge avec l'**éclairage LED** dessous, protégé par une **plaque de plexi** tenue par un cadre, **ventilé**
par un ventilateur de 80 × 80. Le **boîtier de soudure** de l'éclairage est sur le dessus, et le câble s'y débranche
par une **embase GX-12**. Il reprend le modèle SketchUp de l'utilisateur (`sources/couvercle refuge.skp`). Source
paramétrable : `couvercle-refuge.scad`.

![Ensemble monté](apercu.png)

![Intérieur : rebords, plexi et cadre, grille du ventilateur, fentes d'aération](apercu-interieur.png)

## Principe

- **Refuge** : 181 × 161 à l'extérieur du rebord du haut (rebord de 10 mm tout autour). Un couvercle d'une pièce qui
  l'entoure ferait 188 × 168, trop grand pour le plateau de 180. Il est donc en plusieurs pièces :
  - un **corps** de **179 × 162 × 23** (fond et parois de 3 mm) ;
  - **4 pieds d'angle rouges** (cornières) séparés. Chacun emboîte un coin du corps et le tient par un **ergot qui se
    clipse** dans un creux de la paroi. Il descend de 11 mm autour du coin du rebord du refuge et s'y pose par un
    **bloc d'angle**.
- Comme sur le modèle d'origine, le dessus est à **34 mm au-dessus du rebord** et le bas du corps à **11 mm** : de
  l'air et le passage des tuyaux tout autour, sauf aux angles.
- Le corps est monté **à l'envers de l'impression** : le fond est le dessus, et le **ruban LED** se colle sous le
  fond, entre les parois.
- **Plexi** :
  - il est posé sur des **rebords** qui font tout le tour, **10 mm sous le fond** ;
  - un **cadre rouge** de 7 mm le tient en place. Le cadre se **clipse** dans une rainure des parois ;
  - le cadre cache la tranche du plexi et les rebords. Il n'y a pas de colle, et le plexi se démonte pour le
    nettoyer.
- **Ventilation** :
  - un **ventilateur 80 × 80 × 10 en 12 V**, au centre du dessus, aspire l'air chaud de l'espace des LED (entre le
    fond et le plexi) à travers une grille du fond ;
  - l'air frais entre par des **fentes** dans les 4 parois, dans ce même espace, au-dessus du plexi ;
  - le ventilateur est pris sous un **capot-grille rouge**, avec un poisson-clown sur le moyeu. Le capot se clipse
    dans le couvercle par **4 pattes** aux coins, **sans vis**.
- **Dessus** : coraux, poisson-clown, chirurgien, chelmon et bulles **gravés au trait** (1,2 mm), et « **REFUGE** »
  gravé en plein, à 0,6 mm de profondeur. Ils sont gravés en miroir sur la face contre le plateau d'impression, et se
  lisent à l'endroit une fois le couvercle retourné. Au trait, le plafond de chaque gravure n'est qu'un pont de
  1,2 mm (2,5 mm pour les lettres), au lieu de 30 mm pour une silhouette pleine.
- **Boîtier de soudure** sur le dessus, comme ceux du filtre à rouleau et de l'osmolateur :
  - un **trou de Ø 10** dans son fond et dans le couvercle descend dans l'espace des LED ;
  - les fils du ruban et du ventilateur y montent et se soudent sur une **embase GX-12 4 broches** vissée dans le
    capuchon. C'est le connecteur « Éclairage refuge » du boîtier du Pi : **broche 1 = −12 V**, **broche 2 = +12 V**,
    broches 3 et 4 non câblées ;
  - le ventilateur est **en parallèle du ruban** : il tourne quand l'éclairage est allumé ;
  - la cavité se remplit de **silicone**, puis on la ferme avec le capuchon ;
  - le boîtier est tenu par **2 goupilles à clip**, passées depuis la cavité à travers son fond et celui du
    couvercle, qui s'encliquettent dessous.

## À imprimer (tout tient sur le plateau de 180)

| Fichier (`stl/`) | Pièce | Encombrement | Impression |
|---|---|---|---|
| `1. Corps du couvercle noir.stl` | corps : rebords du plexi, rainure du cadre, fentes d'aération, grille du ventilateur, creux des ergots, décor gravé | 179 × 162 × 23 | dessus sur le plateau, tel qu'exporté. Sans support : dessous des rebords et haut de la rainure à 45°, fentes en pointe ; seuls les plafonds des gravures au trait, à 0,6 mm, sont de petits ponts (1,2 mm, 2,5 mm pour les lettres) |
| `2. Pieds d angle rouge - x4.stl` | les 4 pieds : 2 droits et 2 en miroir (coins opposés), bulles gravées | 75 × 97 × 29 | couchés sur leur face extérieure, tels qu'exportés, sans support (bloc d'angle en pente à 45° vers le haut) |
| `3. Cadre plexi rouge.stl` | cadre du plexi, bourrelet de clip, 2 encoches pour le déclipser | 174 × 157 × 3 | à plat, face vue (chanfreinée) sur le plateau |
| `4. Capot ventilateur rouge.stl` | capot-grille du ventilateur, 4 pattes à clip, poisson-clown gravé | 99 × 99 × 18 | grille sur le plateau, pattes vers le haut |
| `5. Boitier de soudure noir.stl` | boîtier, trou des fils, trous des goupilles, poisson-clown gravé sur le flanc | 36 × 60 × 28 | fond sur le plateau |
| `6. Capuchon GX-12 rouge.stl` | ferme la cavité, trou de l'embase GX-12 avec un bossage dessous, poisson-clown gravé | 36 × 60 × 5 | dessus sur le plateau |
| `7. Goupilles clip rouge - x2.stl` | 2 goupilles à clip du boîtier | 21 × 9 × 10,4 | tête sur le plateau |

`assemblage.stl` / `.3mf` : ensemble monté sur le haut du refuge, avec le plexi et le ventilateur schématiques. Ce n'est **pas à
imprimer**.

## À acheter

- Plaque de plexi de **172 × 155 × 4 mm**.
- Ventilateur **80 × 80 × 10 mm, 12 V** (2 fils).

## Montage

1. **LED** : coller le ruban sous le fond. Passer ses fils par le trou de Ø 10.
2. **Ventilateur** : le poser sur la grille du dessus, **étiquette vers le haut** (il souffle du côté de l'étiquette,
   donc vers le capot). Faire passer ses fils dans la grille, puis dans l'espace des LED jusqu'au trou de Ø 10.
   Enfoncer le capot par-dessus jusqu'au clic des 4 pattes.
3. **Plexi** : le poser sur les rebords, puis clipser le cadre par-dessus. Pour le déclipser, utiliser un tournevis
   plat dans les encoches des petits côtés.
4. **Boîtier** : le poser sur le dessus, au-dessus du trou des fils (les 3 trous se superposent). Enfoncer les
   2 goupilles depuis la cavité jusqu'au clic sous le couvercle.
5. **Soudures** :
   - fils du ruban et du ventilateur ensemble sur l'embase GX-12 (1 = −12 V, 2 = +12 V) ;
   - visser l'embase dans le capuchon, broches vers le haut ;
   - remplir la cavité de silicone et poser le capuchon.
6. **Pieds** : emboîter un pied sur chaque coin du corps jusqu'au clic des ergots (les pieds « en miroir » vont sur
   2 coins opposés). Poser le couvercle sur le refuge : les pieds entourent les coins du rebord, et leurs blocs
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
- la place de l'embase, des goupilles et des pattes du capot ;
- les fentes sous le plexi ;
- le bloc d'angle par rapport au rebord du refuge.

```bash
make impression-3d     # régénère tous les STL, dont refuge/stl/
```

Collisions vérifiées par intersection dans l'ensemble monté (volume nul) : refuge, corps, pieds, cadre, plexi, capot,
ventilateur, boîtier, capuchon et goupilles.
