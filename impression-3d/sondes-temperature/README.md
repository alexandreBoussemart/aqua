# Supports des sondes de température DS18B20

Deux supports imprimés pour les sondes **DS18B20 étanches** (tube inox Ø 6 × 50 mm, câble Ø 5 à 6 mm), à pincer sur une
**vitre de 8 mm**, **sans vis ni colle** : la sonde se clipse dans des pinces en C. Source paramétrable : `sondes.scad`.

![Les deux supports montés](apercu.png)

## Sonde de l'eau (décante)

- Se pose sur la vitre de la décante, **à côté du support de l'osmolateur**.
- La plaque descend côté eau jusqu'à 209 mm sous le haut de la vitre (rallongée : imprimée en diagonale du plateau).
  Le tube de la sonde se clipse dans la pince du bas : réglée d'origine (haut du tube au ras de la pince), la pointe
  est à **9,3 cm du fond**, soit 5,7 cm sous le niveau normal de 15 cm et sous le déclenchement bas de l'osmolateur
  (14 cm). Pour la descendre, faire glisser le tube
  dans la pince.
- Le câble se **clipse de face** dans **5 clips ouverts** sur la plaque et 1 au-dessus de la vitre (Ø 6,4, ouverture
  4,4 mm) puis redescend côté extérieur : pas besoin de l'enfiler, on le met ou l'enlève même fiche soudée.
  Poisson-clown gravé sur la face extérieure.

## Sonde de l'air (vitre du fond de l'aquarium)

- Petite pince de **12 mm de large**, discrète : la patte intérieure ne descend que de 12 mm dans l'aquarium (au-dessus
  de l'eau), la sonde est tenue **côté pièce**, derrière l'aquarium, à 9 mm de la vitre.
- Sonde **pointe en haut**, câble vers le bas, tenue par 2 pinces en C.

## À imprimer (noir)

| Fichier (`stl/`) | Encombrement | Impression |
|---|---|---|
| `1. Support sonde eau noir.stl` | 221 × 25 × 24 | **sur le côté**, **en diagonale du plateau** (174 × 174 une fois tourné de 45°), **sans support** (ponts et dessous des pinces à 45°, trou de la pince en goutte tronquée) |
| `2. Support sonde air noir.stl` | 12 × 22 × 69 | **debout**, pince sur le plateau, **sans support** (pente à 45° sous chaque pince en C) |

`assemblage.stl` / `.3mf` : les deux supports montés (sondes et vitres schématiques), **pas à imprimer**.

## Montage

1. Clipser le tube de la sonde dans la (les) pince(s) en C, par l'avant.
2. Sonde de l'eau : clipser le câble dans les clips de la plaque puis dans celui du haut, en appuyant de face.
3. Poser la pince sur la vitre.

Impression sans support vérifiée sur les STL (faces à plus de 45° : ≈ 25 mm² pour l'eau, petits ponts de 1 mm ;
≈ 5 mm² pour l'air) : sur la pince de l'eau, imprimée couchée, le haut du trou est en **goutte tronquée** (petit vide
au-dessus du tube, la sonde reste tenue), la lèvre du haut de l'ouverture est évasée à 45° et la mâchoire épaissie par
l'extérieur ; sous chaque pince de l'air, une **pente à 45°** rejoint la patte (percée et fendue comme la pince).

Si le tube de vos sondes ne fait pas 6 mm, régler `tube` (et `pince_ouv`) en tête de `sondes.scad`.

## Régénérer

```bash
make impression-3d     # tous les STL, dont sondes-temperature/stl/
```
