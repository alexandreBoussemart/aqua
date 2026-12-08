// Boîtier de soudure du filtre à rouleau (comme le bloc de l'osmolateur) et passe-câbles.
//
// - Boîtier : posé à cheval sur le haut de la fixation sur la vitre (4. Filter Holder - P5), au-dessus de l'eau et
//   de la vitre, tenu par 2 goupilles imprimées passées dans les 2 trous du haut de P5. Les 4 fils (2 du flotteur,
//   2 du moteur) entrent dans la cavité (flotteur : petit trou côté filtre ; moteur : trou du bout côté rouleau sale,
//   d'où arrivent ses fils) et se soudent sur une embase GX-12 4 broches vissée dans le capuchon (dessus,
//   au-dessus de l'eau) : le câble vers le connecteur n° 3 « Filtre à rouleau » du boîtier se débranche ici ;
//   cavité remplie de silicone, fermée par le capuchon.
// - Passe-câbles à coller (cyanoacrylate gel ou époxy) : fils du moteur le long de la paroi extérieure du bac côté
//   rouleau sale, fils du flotteur sur la tête du support du flotteur.
//
// Repère : celui de filter-triangle.scad (X = axe des rouleaux, la vitre est côté +X ; Z = 0 sous le bac).
// P5 mesurée sur son STL : plaque de 7,1 mm (x 110,2 → 117,3), 75 mm de large, haut à z = 214,9 ; 2 trous
// 13,5 × 12,8 centrés à y = ±24,85, z = 199,7 ; P9 (crochet de la vitre) jusqu'à z = 182,6 ; plaques des
// supports de rouleau jusqu'à x = 96,2 et z = 206.
// Rendu des STL : make impression-3d → roller-filter-triangle/stl/
// piece = "boitier" | "capuchon" | "goupille" | "passe_cable" | "tout"

use <../osmolateur/osmolateur.scad>   // poisson(l), arrondi(r)

piece = "tout";
$fn = 48;

/* [P5 (fixation sur la vitre)] */
p5_x = [110.2, 117.3];
p5_haut = 214.9;
p5_l = 75;
trous_p5 = [[-24.85, 199.7], [24.85, 199.7]];   // (y, z)
trou_p5 = [13.5, 12.8];

/* [Boîtier] */
jeu = 0.25;
z_bas = 187;            // au-dessus du crochet de la vitre P9 (182,6)
x_pied = 97;            // pied côté filtre : après les plaques des supports de rouleau (96,2)
x_haut = 86;            // partie haute, au-dessus des plaques (z > 206) : plus large pour la cavité
x_ext = 121;            // face côté pièce
z_dessous_haut = 216;   // dessous de la partie haute (au-dessus de P5)
z_haut = 245;            // cavité assez profonde sous l'embase GX-12 (corps, écrou, cosses à souder)
Lb = 80;                // longueur (y)
paroi = 2.4;
cavite_fond = 219;
trou_flotteur = 4;      // 2 petits fils du flotteur (face côté filtre)
trou_moteur = 6;        // 2 fils du moteur (bout +y, côté rouleau sale)
moteur_x = 96;          // au droit des passe-câbles de la plaque du rouleau sale (face à x = 96,2)

/* [Embase GX-12 (capuchon)] */
gx_trou = 12.2;         // filetage M12 + jeu (comme la façade du boîtier du Pi)
gx_y = -20;             // loin de l'entrée des fils (+y)
gx_bossage = [22, 1];   // surépaisseur sous le capuchon : 3 mm de plaque pour l'écrou de l'embase
gx_derriere = 22;       // embase sous la plaque : écrou, corps, cosses et départ des fils (≈ 15 + coude)
goupille_d = 6;
grav = 0.6;

/* [Passe-câble] */
pc = [18, 8, 10.5];      // base (largeur, longueur), hauteur ; passage triangulaire, cercle inscrit Ø 5,8

fente = [p5_x[0] - jeu, p5_x[1] + jeu];
cav = [x_haut + paroi, x_ext - paroi, -Lb / 2 + paroi, Lb / 2 - paroi];   // x0, x1, y0, y1
entree_y = 18;          // trou du flotteur, côté rouleau sale (+y)

// trou horizontal suivant y, en goutte (pointe en haut)
module goutte_y(d, y0, y1, x, z) translate([x, y1, z]) rotate([90, 0, 0]) linear_extrude(y1 - y0) hull() {
    circle(d = d);
    translate([0, d / 2 * sqrt(2)]) circle(d = 0.01);
}

// trou horizontal suivant x, en goutte (pointe en haut : imprimé dans le sens du montage)
module goutte_x(d, x0, x1, y, z) translate([x0, y, z]) rotate([0, 90, 0]) linear_extrude(x1 - x0) hull() {
    circle(d = d);
    translate([-d / 2 * sqrt(2), 0]) circle(d = 0.01);   // -x (2D) = +z après la rotation
}

module boitier() {
    difference() {
        // profil (x, z) extrudé sur la longueur : pied côté filtre, pied côté pièce, partie haute avec chanfrein à 45°
        // sous le débord au-dessus des plaques
        translate([0, Lb / 2, 0]) rotate([90, 0, 0]) linear_extrude(Lb) arrondi(1.5) polygon([
            [x_pied, z_bas], [fente[0], z_bas], [fente[0], p5_haut + 0.5], [fente[1], p5_haut + 0.5], [fente[1], z_bas],
            [x_ext, z_bas], [x_ext, z_haut], [x_haut, z_haut], [x_haut, z_dessous_haut - 0.01],
            [x_haut + (z_dessous_haut - 205), 205]]);   // chanfrein 45° : de (86, 216) à (97, 205)
        // cavité des soudures (ouverte en haut)
        translate([cav[0], cav[2], cavite_fond]) cube([cav[1] - cav[0], cav[3] - cav[2], z_haut]);
        // entrées des fils : flotteur (face côté filtre), moteur (bout côté rouleau sale)
        goutte_x(trou_flotteur, x_haut - 1, x_haut + paroi + 1, entree_y, cavite_fond + 1 + trou_flotteur / 2);
        goutte_y(trou_moteur, Lb / 2 - paroi - 1, Lb / 2 + 1, moteur_x, cavite_fond + 1 + trou_moteur / 2);
        // goupilles : du côté pièce, à travers le pied extérieur et le trou de P5, jusque dans le pied intérieur
        for (t = trous_p5) goutte_x(goupille_d + 0.3, x_pied + 4, x_ext + 1, t[0], t[1]);
        // gravure côté pièce (vue de dehors, +y à droite) : FILTRE et poisson-clown
        translate([x_ext - grav, 0, 0]) rotate([90, 0, 90]) linear_extrude(grav + 0.01) {
            translate([-9, (z_dessous_haut + z_haut) / 2]) text("FILTRE", size = 6.5, font = "DejaVu Sans:style=Bold", halign = "center", valign = "center");
            translate([17, (z_dessous_haut + z_haut) / 2]) poisson(13);
        }
    }
}

// capuchon : couvre la cavité, rebord creux qui y entre, embase GX-12 (bossage dessous), poisson gravé sur le dessus
// (imprimé dessus sur le plateau)
module capuchon() {
    e = 2; rebord = [1.2, 3]; j = 0.25;
    gx_x = (cav[0] + cav[1]) / 2;
    difference() {
        union() {
            translate([gx_x, gx_y, -gx_bossage[1]]) cylinder(d = gx_bossage[0], h = gx_bossage[1] + 0.01);
            translate([x_haut, -Lb / 2, 0]) linear_extrude(e) arrondi(1.5) square([x_ext - x_haut, Lb]);
            translate([0, 0, -rebord[1]]) linear_extrude(rebord[1] + 0.01) difference() {
                translate([cav[0] + j, cav[2] + j]) square([cav[1] - cav[0] - 2 * j, cav[3] - cav[2] - 2 * j]);
                translate([cav[0] + j + rebord[0], cav[2] + j + rebord[0]])
                    square([cav[1] - cav[0] - 2 * j - 2 * rebord[0], cav[3] - cav[2] - 2 * j - 2 * rebord[0]]);
            }
        }
        translate([gx_x, gx_y, -gx_bossage[1] - 1]) cylinder(d = gx_trou, h = e + gx_bossage[1] + 2);
        translate([gx_x, 14, e - grav]) linear_extrude(grav + 0.01) rotate(90) poisson(24);
    }
}

// goupille : tête crantée côté pièce, traverse le pied extérieur, P5 et entre dans le pied intérieur
module goupille() {
    l = x_ext - (x_pied + 5);
    cylinder(d = 11, h = 2.5, $fn = 12);
    cylinder(d = goupille_d, h = 2.5 + l - 0.8);
    translate([0, 0, 2.5 + l - 0.8]) cylinder(d1 = goupille_d, d2 = goupille_d - 1.6, h = 0.8);
}

// passe-câble à coller : base collée, pont à passage triangulaire (sans support), le long de l'axe y
module passe_cable() {
    rotate([90, 0, 0]) translate([0, 0, -pc[1] / 2]) linear_extrude(pc[1]) difference() {
        polygon([[-pc[0] / 2, 0], [pc[0] / 2, 0], [pc[0] / 2, 1.6], [1, pc[2]], [-1, pc[2]], [-pc[0] / 2, 1.6]]);
        polygon([[-7, 1.6], [7, 1.6], [0, 8.6]]);
    }
}

function boitier_haut() = z_haut;   // pour filter-triangle.scad (pose du capuchon)

module goupilles_montees() for (t = trous_p5) translate([x_ext + 2.5, t[0], t[1]]) rotate([0, -90, 0]) goupille();

if (piece == "boitier") translate([0, 0, -z_bas]) boitier();
else if (piece == "capuchon") rotate([180, 0, 0]) translate([0, 0, -2]) capuchon();
else if (piece == "goupille") goupille();
else if (piece == "passe_cable") passe_cable();
else if (piece == "tout") { boitier(); translate([0, 0, z_haut]) capuchon(); goupilles_montees(); }

// ---------------------------------------------------------------- vérifications
assert(z_bas - 182.6 >= 3, "boîtier sur le crochet de la vitre");
assert(x_pied >= 96.2 + 0.5, "pied du boîtier sur les plaques des supports de rouleau");
assert(goupille_d + 0.3 < min(trou_p5) - 4, "goupille trop grosse pour les trous de P5");
assert(cavite_fond > p5_haut + 2, "fond de la cavité trop mince au-dessus de P5");
assert(Lb > p5_l, "boîtier plus étroit que P5");
assert(moteur_x - trou_moteur / 2 >= cav[0] + 1 && moteur_x + trou_moteur / 2 <= cav[1] - 1, "trou du moteur hors de la cavité");
assert(z_haut - gx_bossage[1] - cavite_fond >= gx_derriere, "cavité trop basse sous l'embase GX-12");
assert(gx_bossage[0] / 2 < (cav[1] - cav[0]) / 2 - 0.25 - 1.2 && -gx_y + gx_bossage[0] / 2 < Lb / 2 - paroi - 1.5, "bossage de l'embase sur le rebord du capuchon");
assert(gx_y + 9.5 < 14 - 12, "embase sur le poisson gravé");
assert(z_haut + 2 - z_bas <= 180 && x_ext - x_haut <= 180, "boîtier plus grand que le plateau");
