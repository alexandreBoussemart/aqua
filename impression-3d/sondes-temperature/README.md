# Supports des sondes de température DS18B20

Deux supports imprimés pour les sondes **DS18B20 étanches** (tube inox Ø 6 × 50 mm, câble Ø 4 mm), à pincer sur une
**vitre de 8 mm**, **sans vis ni colle** : la sonde se clipse dans des pinces en C. Source paramétrable : `sondes.scad`.

![Les deux supports montés](apercu.png)

## Sonde de l'eau (décante)

- Se pose sur la vitre de la décante, **à côté du support de l'osmolateur**.
- La plaque descend côté eau jusqu'à 168 mm sous le haut de la vitre. Le tube de la sonde se clipse dans la pince du
  bas : réglée d'origine (haut du tube au ras de la pince), la pointe est à **13,4 cm du fond**, soit 1,6 cm sous le
  niveau normal de 15 cm et sous le déclenchement bas de l'osmolateur (14 cm). Pour la descendre, faire glisser le tube
  dans la pince.
- Le câble remonte sous **4 petits ponts**, passe dans un tunnel au-dessus de la vitre et ressort côté extérieur.
  Poisson-clown gravé sur la face extérieure.

## Sonde de l'air (vitre du fond de l'aquarium)

- Petite pince de **12 mm de large**, discrète : la patte intérieure ne descend que de 12 mm dans l'aquarium (au-dessus
  de l'eau), la sonde est tenue **côté pièce**, derrière l'aquarium, à 9 mm de la vitre.
- Sonde **pointe en haut**, câble vers le bas, tenue par 2 pinces en C.

## À imprimer (noir)

| Fichier (`stl/`) | Encombrement | Impression |
|---|---|---|
| `1. Support sonde eau noir.stl` | 180 × 25 × 24 | **sur le côté**, tel qu'exporté, sans support (ponts et dessous des pinces à 45°) |
| `2. Support sonde air noir.stl` | 12 × 22 × 69 | **debout**, pince sur le plateau, sans support |

`assemblage.stl` / `.3mf` : les deux supports montés (sondes et vitres schématiques), **pas à imprimer**.

## Montage

1. Clipser le tube de la sonde dans la (les) pince(s) en C, par l'avant.
2. Sonde de l'eau : enfiler le câble sous les petits ponts puis dans le tunnel du haut, par le bout libre du câble.
3. Poser la pince sur la vitre.

Si le tube de vos sondes ne fait pas 6 mm, régler `tube` (et `pince_ouv`) en tête de `sondes.scad`.

## Régénérer

```bash
make impression-3d     # tous les STL, dont sondes-temperature/stl/
```
