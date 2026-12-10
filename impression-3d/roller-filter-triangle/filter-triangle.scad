// Filtre à rouleau « Paragon Rollermat » (printables.com/model/80776), version 113 mm (rouleaux Red Sea),
// replié en TRIANGLE pour une décante de 23 × 32 cm : bac en V, rouleaux au-dessus du bac,
// écartés pour laisser descendre un tuyau Ø 50 (ou 40) et un Ø 25 entre eux.
//
// Pièces NOUVELLES (à imprimer) : le bac en V et les 4 plaques des supports de rouleau.
// Plaques collées sur des pions imprimés avec le bac (pas de vis).
// Toutes les autres pièces sont celles déjà imprimées (copiées dans ce dossier, inchangées).
//
//   piece = "bac"            -> 1. Tank triangle 113mm black - reprint.stl
//   piece = "propre_gauche"  -> 2. support rouleau propre, côté moteur (gauche)
//   piece = "propre_droite"  -> 2. support rouleau propre, côté flotteur (droite)
//   piece = "sale_gauche"    -> 3. support rouleau sale, côté moteur (reçoit le support moteur)
//   piece = "sale_droite"    -> 3. support rouleau sale, côté flotteur (reçoit le clamp du moteur)
//   piece = "tout"           -> ensemble monté (assemblage, pas à imprimer)
//
// Repère : X = axe des rouleaux (celui du STL d'origine, version 113 mm : tout ce qui est à droite décalé de -37),
//          Y = 0 au milieu du filtre (rouleau propre côté -Y, rouleau sale côté +Y), Z = 0 sous le bac.
// Les têtes des plaques (encoche de l'axe, fentes du support moteur et des clamps TPU) sont reprises
// telles quelles des supports 113 mm déjà imprimés : toutes les pièces qui s'y fixent restent compatibles.

use <float-adapter.scad>   // équerre du flotteur vertical sur le support du flotteur (7. Float Mount - P5 à P7)
use <splice-box.scad>      // boîtier de soudure sur la fixation sur la vitre (11. Splice Box)

piece = "tout";
$fn = 64;

noir  = "#1E1E1E";
rouge = "#C81E1E";

ORIG = "sources/";            // supports 113 mm d'origine déjà imprimés (on en reprend les têtes, pas à réimprimer)
ICI  = "stl/";                // STL à imprimer (pièces conservées et plaques réimprimées)

// ---------------------------------------------------------------- cotes
// Largeur (X) : celle du bac 113 mm. Faces des parois latérales et des plaques des supports.
x_int_g = -30.4;  x_int_d = 90.3;          // faces intérieures des parois latérales (papier 113 mm au milieu)
x_ext_g = -32.8;  x_ext_d = 92.5;          // faces extérieures
plaque_g = [-36.6, -33.4];                 // plaques des supports (X des têtes d'origine)
plaque_d = [93.0, 96.2];

// Bac en V (profil Y-Z)
fond_z  = 3;      // épaisseur du fond
a       = 30;     // demi-largeur intérieure du fond
z_levre = 145;    // hauteur des lèvres (arête sur laquelle passe le papier)
u_levre = 83.15;  // demi-largeur intérieure à la lèvre
ep      = 2.4;    // épaisseur des parois inclinées
r_bourrelet = 3.5;
k  = (u_levre - a) / (z_levre - fond_z);   // pente (≈ 20° par rapport à la verticale)
th = ep * sqrt(1 + k * k);                 // épaisseur mesurée à l'horizontale
function u_in(z)  = a + k * (z - fond_z);
function u_out(z) = u_in(z) + th;
u_bourrelet = u_levre + th / 2;            // axe du bourrelet de la lèvre (bord extérieur à ±88)

// Rouleaux
y_rouleau = 91;     // entraxe 182 mm (280 mm hors tout) : place pour les tuyaux d'arrivée entre les rouleaux
z_rouleau = 206;
// Tiges du bas (6. Bottom Guides) : dans les angles du V, à 8,2 mm du fond et de la paroi (comme l'original)
z_tige = fond_z + 8.2;
y_tige = a + 8.2 * k - 8.2 * sqrt(1 + k * k) + 0;
// Languette du flotteur (7. Float Mount) et de la fixation sur la vitre (4. Filter Holder) : paroi droite
z_languette = 162;
// Butées (4. Filter Holder P1 + TPU P3) : paroi droite
// Butée (4. Filter Holder P1 + TPU P3) : UNE seule, tout en bas de la paroi droite, au milieu, entre les têtes des
// deux tiges ; logement de 1 mm (Ø 22,8) comme l'original. Le support vertical P5 doit s'arrêter au-dessus (z > 27).
butee = [0, 14];
x_logement_butee = 93.0;
// Bord de déversement (comme l'original : paroi côté moteur, crête 20 mm sous les lèvres du papier). Papier colmaté et
// flotteur en panne : l'eau sort par là, dans la décante, au lieu de passer par-dessus le papier ou les rouleaux.
z_deversoir = z_levre - 20;   // crête (au-dessus du réglage du flotteur, sous les lèvres)
l_deversoir = 60;             // largeur de l'échancrure (entre les plaques des supports, à ±36)
s_deversoir = 20;             // saillie du bec vers l'extérieur
j_deversoir = 2.4;            // joues de chaque côté du bec
// Tuyaux d'arrivée d'eau entre les rouleaux (assemblage seulement) : [diamètre, x, y]
// en quinconce : le Ø 25 décalé vers le moteur pour ne pas tomber sur le flotteur (x ≥ 33)
tuyaux = [[50, 1, 8.75], [25, 20.5, -23.25]];
z_tuyaux = 170;
// Flotteur vertical (float-adapter.scad) : hauteur de l'axe de la vis de l'équerre, réglable le long de la fente
// de la barre du support (7. Float Mount - P1), de flotteur_z_min à flotteur_z_max
flotteur_z = 100;
barre_face_y = 663 - 657.05;                    // face +y de la barre (repère du filtre)
lamage_z = [284.5, 375] - [228.05, 228.05];     // lamage de la fente de la barre, mesuré sur le STL de P1   // bas des tuyaux (au-dessus des lèvres)
// Pions des plaques (u = distance au milieu, z) : imprimés sur les flancs du bac, ils traversent la plaque et
// on colle (pas de vis métallique). Ø 6 dans un trou de Ø 6,4, dépassent de 1,5 mm de la plaque.
vis = [[44, 92], [58, 117], [76, 142]];
d_pion = 6; d_trou_pion = 6.4; depasse_pion = 1.5;
// formes en goutte (plan Y-Z) pour imprimer le bac debout sans support : pointe en bas pour une pièce pleine
// horizontale (pion, bossage), pointe en haut pour un trou horizontal ; tronque = hauteur max de la pointe
module goutte_bas(d) hull() { circle(d = d); translate([0, -d / 2 * sqrt(2)]) circle(d = 0.01); }
module goutte_haut(d, tronque = 0) intersection() {
    hull() { circle(d = d); translate([0, d / 2 * sqrt(2)]) circle(d = 0.01); }
    if (tronque > 0) translate([-d, -d]) square([2 * d, d + tronque]);
}
module goutte_x(y, z, x0, x1) translate([x0, y, z]) rotate([90, 0, 90]) linear_extrude(x1 - x0) children();
// pion en goutte pointe en bas (les trous des plaques ont la même forme) : de x0 vers x1, bout chanfreiné
module pion_x(y, z, x0, x1) {
    sens_x = x1 > x0 ? 1 : -1; L = abs(x1 - x0);
    translate([x0, y, z]) scale([sens_x, 1, 1]) rotate([90, 0, 90]) {
        linear_extrude(L - 0.8) goutte_bas(d_pion);
        translate([0, 0, L - 0.8]) linear_extrude(0.8, scale = (d_pion - 1.6) / d_pion) goutte_bas(d_pion);
    }
}

// Points d'ancrage de l'assemblage d'origine (Assembly_all.stl)
o_propre = [518.9, 419];     // axe du rouleau propre
o_sale   = [795.05, 419];    // axe du rouleau sale
o_lang   = [657.05, 390.05]; // trou de la languette du flotteur
o_tige   = [583.2, 258];     // tige du bas
o_butee  = [591.55, 283.85]; // butée
dx_113   = -37;              // décalage des pièces de droite (150 mm -> 113 mm)

// ---------------------------------------------------------------- outils
// Profil 2D (Y, Z) extrudé le long de X entre x0 et x1
module en_x(x0, x1) translate([x0, 0, 0]) rotate([90, 0, 90]) linear_extrude(x1 - x0) children();
module cyl_x(y, z, d, x0, x1) translate([x0, y, z]) rotate([0, 90, 0]) cylinder(d = d, h = x1 - x0);

// ---------------------------------------------------------------- bac en V
module profil_ext() {
    polygon([[-u_out(0), 0], [u_out(0), 0], [u_out(z_levre), z_levre], [-u_out(z_levre), z_levre]]);
    bourrelets();
}
// bourrelet des lèvres, raccordé aux parois par un chanfrein à 45° dessous dehors et un congé presque vertical dedans
// (rien en surplomb, dessus inchangé)
module bourrelets() {
    for (s = [-1, 1]) mirror([s < 0 ? 1 : 0, 0]) hull() {
        translate([u_bourrelet, z_levre]) circle(r = r_bourrelet);
        translate([u_in(z_levre - 8), z_levre - 8]) circle(d = 0.01);
        translate([chanfrein_bourrelet()[0], chanfrein_bourrelet()[1]]) circle(d = 0.01);
    }
}
// point de la paroi extérieure où arrive la tangente à 45° du dessous du bourrelet
function chanfrein_bourrelet() = let(c = [u_bourrelet + r_bourrelet * cos(45), z_levre - r_bourrelet * sin(45)],
    t = (c[0] - u_out(c[1])) / (1 - k)) [c[0] - t, c[1] - t];
module profil_int() polygon([[-u_in(fond_z), fond_z], [u_in(fond_z), fond_z], [u_in(z_levre), z_levre], [-u_in(z_levre), z_levre]]);

// fente traversante, haut en pointe (goutte) : imprimable debout sans support
module fente(l) hull() {
    for (t = [-l / 2, l / 2]) translate([0, 0, t]) rotate([90, 0, 0]) cylinder(d = 5, h = 12, center = true);
    translate([0, 0, l / 2 + 2.5 * sqrt(2)]) rotate([90, 0, 0]) cylinder(d = 0.01, h = 12, center = true);
}

// bec en saillie sur la paroi gauche : plancher légèrement incliné vers l'extérieur, joues, dessous à 45° (sans support)
z_bec_bas = z_deversoir - 2 - 2.4 - s_deversoir - 2;   // dessous du bec contre la paroi : pente > 45° (≈ 48°)
module bec() {
    x0 = x_ext_g + 0.01; x1 = x_ext_g - s_deversoir;
    w = l_deversoir / 2 + j_deversoir;
    difference() {
        hull() {
            translate([x1, -w, z_deversoir - 2 - 2.4]) cube([0.01, 2 * w, 2.4 + 6]);              // bout du bec
            translate([x0 - 0.01, -w, z_bec_bas]) cube([0.01, 2 * w, z_deversoir + 12 - z_bec_bas]);  // contre la paroi
        }
        // canal : plancher de z_deversoir (paroi) à z_deversoir - 2 (bout)
        hull() {
            translate([x0 + 1, -l_deversoir / 2, z_deversoir]) cube([0.01, l_deversoir, 40]);
            translate([x1 - 1, -l_deversoir / 2, z_deversoir - 2]) cube([0.01, l_deversoir, 40]);
        }
    }
}

module bac() {
    bec();
    difference() {
        union() {
            en_x(x_int_g, x_int_d) difference() { profil_ext(); difference() { profil_int(); bourrelets(); } }
            // parois latérales pleines
            en_x(x_ext_g, x_int_g + 0.01) hull() profil_ext();
            en_x(x_int_d - 0.01, x_ext_d) hull() profil_ext();
            // languette du flotteur / de la fixation sur la vitre (mêmes cotes que l'original : 3,4 mm, trou Ø 11)
            en_x(90.6, 94.0) hull() { translate([0, z_languette]) circle(r = 12); translate([-12, 110]) square([24, 1]); }
            // dessous de la partie de la languette qui dépasse de la paroi : chanfrein à 45°
            translate([0, 12, 0]) rotate([90, 0, 0]) linear_extrude(24) polygon([[x_ext_d - 0.01, 110 - (94 - x_ext_d) - 0.01], [94, 110.01], [x_ext_d - 0.01, 110.01]]);
            // bossages des têtes de tige à droite
            // (en goutte pointe en bas, coupée au plateau)
            intersection() {
                union() {
                    for (s = [-1, 1]) goutte_x(s * y_tige, z_tige, x_ext_d - 0.01, 97) goutte_bas(21);
                    goutte_x(butee[0], butee[1], x_ext_d - 0.01, 94.0) goutte_bas(26);   // bossage de la butée
                }
                translate([x_ext_d - 1, -100, 0]) cube([10, 200, 100]);
            }
            // butées : logement de 1 mm (Ø 22,8) dans un bossage
            // cales sous les plaques des supports (comblent le jeu paroi / plaque)
            for (s = [-1, 1], v = vis) {
                goutte_x(s * v[0], v[1], plaque_g[1] + 0.1, x_ext_g + 0.01) goutte_bas(10);
                goutte_x(s * v[0], v[1], x_ext_d - 0.01, plaque_d[0] - 0.1) goutte_bas(10);
                pion_x(s * v[0], v[1], plaque_g[1] + 0.2, plaque_g[0] - depasse_pion);
                pion_x(s * v[0], v[1], plaque_d[0] - 0.2, plaque_d[1] + depasse_pion);
            }
        }
        // fentes des parois inclinées (dans la largeur du papier, marge de 6 mm de chaque côté)
        for (s = [-1, 1], zc = [16 : 17 : 132], x = [-18 : 8 : 78])
            translate([x, s * (u_in(zc) + th / 2), zc]) rotate([-s * atan(k), 0, 0]) fente(10);
        // fentes du fond
        for (x = [-18 : 8 : 78]) translate([x, 0, fond_z / 2]) hull() for (t = [-17, 17]) translate([0, t, 0]) cylinder(d = 5, h = 10, center = true);
        // tiges du bas : Ø 10,8 à travers les deux parois, lamage Ø 15,6 de la tête à droite
        for (s = [-1, 1]) {
            goutte_x(s * y_tige, z_tige, x_ext_g - 1, 98) goutte_haut(10.8);
            goutte_x(s * y_tige, z_tige, 92.3, 98) goutte_haut(15.6, 15.6 / 2 + 1.5);   // pointe tronquée : sous le haut du bossage
        }
        // portée du support du flotteur : face intérieure à 90,6 comme l'original (le support y est plaqué)
        translate([x_int_d - 0.01, -16, 8]) cube([90.6 - x_int_d + 0.01, 32, 150]);
        // logement de la butée
        cyl_x(butee[0], butee[1], 22.8, x_logement_butee, 95);
        // trou de la languette
        goutte_x(0, z_languette, 89, 95) goutte_haut(11);
        // échancrure du bord de déversement dans la paroi gauche
        translate([x_ext_g - 1, -l_deversoir / 2, z_deversoir]) cube([x_int_g - x_ext_g + 1.01, l_deversoir, 100]);
    }
}

// ---------------------------------------------------------------- supports de rouleau (4 plaques)
// Profil de la plaque sous la tête (u = distance au milieu du filtre, z)
plaque_pts = [[36, 190], [131, 190], [131, 170], [86, 100], [68, 80], [42, 80], [36, 90]];
// Crochets de la fixation sur la vitre (4. Filter Holder - P2) : sur le bac d'origine, 2 crochets sortent de la paroi
// côté vitre et P2 (une poche ouverte en haut à chaque bout) s'y suspend : il porte tout le filtre. Ici la paroi
// s'arrête à la lèvre et les plaques côté vitre sont devant : les crochets d'origine sont repris tels quels (demande
// de l'utilisateur : même forme que l'original), découpés dans le bac d'origine (printables.com/model/80776,
// « 1. Kosz.stl », pièces de droite décalées de -37 comme la fixation) à partir de la face extérieure des plaques
// (x 96,2) : socle de 30 mm jusqu'à z 151,9 avec son congé, tige de 21 mm (dessous en pente), tête de 30 × 3,2 mm de
// z 144 à 158,9. Fichier : sources/Crochets P2 - bac d origine.stl (repère du filtre). Impression : la tête déborde
// de la tige de 4,5 mm de chaque côté → supports sous la tête (plaque à plat).
crochet_u = [36, 80];                // bande de chaque crochet (distance au milieu) : sur la plaque (bord à u = 36)
module crochet(s) intersection() {
    import(str(ORIG, "Crochets P2 - bac d origine.stl"));
    translate([90, s > 0 ? crochet_u[0] : -crochet_u[1], 100]) cube([30, crochet_u[1] - crochet_u[0], 80]);
}
nervure = 2.4;      // largeur du rebord raidisseur
z_nervure = 174;    // pas de rebord au-dessus (place du support moteur et des clamps)

function sens(rouleau) = rouleau == "propre" ? -1 : 1;
module vers_rouleau(rouleau) // assemblage d'origine -> filtre en triangle
    translate(rouleau == "propre" ? [0, -y_rouleau - o_propre[0], z_rouleau - o_propre[1]]
                                  : [0,  y_rouleau - o_sale[0],   z_rouleau - o_sale[1]]) children();

module tete(rouleau, x) vers_rouleau(rouleau) intersection() {
    if (rouleau == "propre") translate([-36.6, 478.7, 316.6]) import(str(ORIG, "2. Clean Roll Holder 113mm black.stl"));
    else                     translate([-36.6, 739.5, 316.6]) import(str(ORIG, "3. Dirty Roll Holder 113mm black.stl"));
    translate([x[0] - 0.01, 0, 399]) cube([x[1] - x[0] + 0.02, 2000, 100]);
}

module profil_plaque(s) scale([s, 1]) polygon(plaque_pts);
module rebord(s) scale([s, 1]) intersection() {
    difference() { polygon(plaque_pts); offset(delta = -nervure) polygon(plaque_pts); }
    translate([0, 0]) square([200, z_nervure]);
}

module support(rouleau, cote) {
    s = sens(rouleau);
    x = cote == "gauche" ? plaque_g : plaque_d;
    h_reb = cote == "gauche" ? 6 : 3;   // à droite, la fixation sur la vitre commence à 3,8 mm de la plaque
    difference() {
        union() {
            tete(rouleau, x);
            en_x(x[0], x[1]) profil_plaque(s);
            if (cote == "gauche") en_x(x[0] - h_reb, x[0] + 0.01) rebord(s);
            else                  { en_x(x[1] - 0.01, x[1] + h_reb) rebord(s); crochet(s); }
        }
        for (v = vis) goutte_x(s * v[0], v[1], x[0] - 10, x[1] + 10) goutte_bas(d_trou_pion);   // même forme que les pions
        // passage des fils du moteur dans l'axe des passe-câbles de la paroi (plaques du rouleau sale)
        if (rouleau == "sale") cyl_x(pc_axe[0], pc_axe[1], trou_cable_d, x[0] - 10, x[1] + 10);
    }
}
// Plaque posée à plat sur le plateau (face intérieure en dessous, rebord vers le haut)
module a_plat(cote) {
    if (cote == "gauche") translate([0, 0, plaque_g[1]]) rotate([0, 90, 0]) children();
    else                  translate([0, 0, -plaque_d[0]]) rotate([0, -90, 0]) children();
}

// Plaques déjà exportées (« - reprint ») remises en place : l'assemblage n'a pas besoin de sources/
function fichier_support(r, c) = str(r == "propre" ? "2. Clean Roll Holder triangle " : "3. Dirty Roll Holder triangle ",
                                     c == "gauche" ? "left" : "right", r == "sale" && c == "gauche" ? " motor" : "", " black - reprint.stl");
module support_stl(r, c) {
    if (c == "gauche") rotate([0, -90, 0]) translate([0, 0, -plaque_g[1]]) import(str(ICI, fichier_support(r, c)));
    else               rotate([0, 90, 0]) translate([0, 0, plaque_d[0]]) import(str(ICI, fichier_support(r, c)));
}

// ---------------------------------------------------------------- pièces conservées (assemblage)
module stl(f) import(str(ICI, f));
module groupe_rouleau(rouleau) vers_rouleau(rouleau) children();
module groupe_languette() translate([dx_113, -o_lang[0], z_languette - o_lang[1]]) children();

module papier() {
    // papier au milieu de la largeur, chemin : rouleau propre -> lèvre -> paroi -> fond (sous les tiges) -> paroi -> lèvre -> rouleau sale
    r_p = 35; r_s = 33; e = 0.6;
    function tangente(c1, r1, c2, r2, cote) = let(d = c2 - c1, L = norm(d), an = atan2(d[1], d[0]), g = acos((r1 - r2) / L), t = an + cote * g)
        [c1 + r1 * [cos(t), sin(t)], c2 + r2 * [cos(t), sin(t)]];
    cp = [-y_rouleau, z_rouleau]; cs = [y_rouleau, z_rouleau];
    bp = [-u_bourrelet, z_levre]; bs = [u_bourrelet, z_levre];
    tp = tangente(cp, r_p, bp, r_bourrelet + e, 1);
    ts = tangente(bs, r_bourrelet + e, cs, r_s, 1);
    chemin = [tp[0], tp[1], [-u_in(z_levre) + e, z_levre - 1],
              [-u_in(fond_z) + e, fond_z + e], [u_in(fond_z) - e, fond_z + e], [u_in(z_levre) - e, z_levre - 1], ts[0], ts[1]];
    color("WhiteSmoke") {
        en_x(-26.5, 86.5) for (i = [0 : len(chemin) - 2]) hull() { translate(chemin[i]) circle(d = e, $fn = 8); translate(chemin[i + 1]) circle(d = e, $fn = 8); }
        cyl_x(-y_rouleau, z_rouleau, 2 * r_p, -26.5, 86.5);
    }
    color("Tan") cyl_x(y_rouleau, z_rouleau, 2 * r_s, -26.5, 86.5);
}

module pieces_conservees() {
    // rouleau propre : mandrin 38, flasques
    groupe_rouleau("propre") {
        color(noir) translate([-39.2, o_propre[0] - 19.2, o_propre[1] - 19.2]) stl("5. Fleece Rollers - P3 (Clean Side Guide) 113mm core38 black.stl");
        color(rouge) for (dx = [0, 156.4 + dx_113]) translate([dx, 0, 0]) stl("5. Fleece Rollers - P1 (Clean Side Disc x2) red.stl");
    }
    // rouleau sale : axe, flasques, clamps, moteur
    groupe_rouleau("sale") {
        color(noir) translate([-39.2, 784.1, 408]) stl("5. Fleece Rollers - P4 (Dirty Side Guide) 113mm black.stl");
        color(rouge) translate([-22.2, 788.9, 406.8]) stl("5. Fleece Rollers - P6 (Dirty Side Clamp) 113mm red.stl");
        color(rouge) for (dx = [0, 153.4 + dx_113]) translate([dx, 0, 0]) stl("5. Fleece Rollers - P2 (Dirty Side Disc x2) red.stl");
        color(rouge) stl("8. Motor Mount - P1 (Motor Cover) red.stl");
        color(rouge) stl("8. Motor Mount - P2 (Motor Bracket) red.stl");
        color(rouge) translate([dx_113, 0, 0]) stl("8. Motor Mount - P3 (Bracket Clamp) red.stl");
        color(noir) for (dx = [-166.6, dx_113]) translate([dx, 0, 0]) {
            stl("10. TPU - P1 (Clamp 1 x2) black.stl");
            stl("10. TPU - P2 (Clamp 2 x2) black.stl");
        }
    }
    // tiges du bas, manchons filetés et écrous (côté moteur)
    for (s = [-1, 1]) translate([0, s * y_tige - o_tige[0], z_tige - o_tige[1]]) {
        color(rouge) translate([-34.03, 575.95, 250.75]) stl("6. Bottom Guides - P1 x2 113mm red.stl");
        color(rouge) stl("6. Bottom Guides - P2 (Nuts x2) red.stl");
        color(rouge) stl("6. Bottom Guides - P3 (Threaded Cap x2) red.stl");
    }
    // flotteur et fixation sur la vitre (sur la languette de la paroi droite)
    groupe_languette() {
        color(noir) {
            stl("7. Float Mount - P1 (Main) black.stl");
            stl("7. Float Mount - P2 (Threaded Cap) black.stl");
            stl("7. Float Mount - P3 (Nut) black.stl");
        }
        // flotteur vertical (celui de l'osmolateur) : équerre sur la face +y de la barre (côté rouleau sale, loin du
        // tuyau Ø 25), à la place du flotteur à 90° et de ses entretoises P4
        translate([84.55, 663, flotteur_z - (z_languette - o_lang[1])]) adaptateur_monte(noir);
        color(rouge) {
            stl("4. Filter Holder - P2 (Filter Mount) red.stl");
            for (dy = [0, 49.7]) translate([0, dy, 0]) {
                stl("4. Filter Holder - P3 (Filter Mount Inserts x2) red.stl");
                stl("4. Filter Holder - P4 (Filter Mount Screws x2) red.stl");
                stl("4. Filter Holder - P7 (Glass Mount Screws x2) red.stl");
            }
            translate([147.2, 608, 443 - 171]) stl("4. Filter Holder - P5 (Glass Mount) 171mm red.stl");
            stl("4. Filter Holder - P9 (For 8mm Glass) red.stl");
        }
    }
    // butées
    translate([dx_113 + x_logement_butee - 93.0, butee[0] - o_butee[0], butee[1] - o_butee[1]]) {
        color(rouge) stl("4. Filter Holder - P1 (Bumper x2) red.stl");
        color(noir) translate([0, o_butee[0] - 722.5, 0]) stl("10. TPU - P3 (Bumper x2) black.stl");  // fichier placé sur la 2e butée
    }
}

// passe-câbles à coller (12. Cable Clip, splice-box.scad) : 5 sur la paroi extérieure du bac côté rouleau sale, sous
// la lèvre (fils du moteur, le long de X), 3 sur la face extérieure de la plaque du rouleau sale côté vitre (montée
// vers le boîtier de soudure)
pc_paroi_z = 127;      // bord haut du passe-câble à 135 : sous la lèvre (141,5)
pc_paroi_x = [-20, 5, 30, 55, 80];
pc_axe = [u_out(pc_paroi_z) + 4.5 * cos(atan(k)), pc_paroi_z - 4.5 * sin(atan(k))];   // axe du passage (y, z) :
                        // 4,5 = base 1,6 + rayon 2,9 du passage du passe-câble, suivant la normale de la paroi
trou_cable_d = 8;       // trou des plaques du rouleau sale dans cet axe : les fils traversent tout droit
pc_plaque = [plaque_d[1], pc_axe[0] + 7, [140, 155, 170]];   // x de la face, y, hauteurs : au-dessus du trou,
                        // décalés de 7 mm vers l'extérieur (pion de collage à y = 76 et barre P2 jusqu'à y = 79,5)
module passe_cables_montes() {
    for (x = pc_paroi_x) translate([x, u_out(pc_paroi_z), pc_paroi_z]) rotate([-(90 + atan(k)), 0, 0]) rotate(90) passe_cable();
    for (z = pc_plaque[2]) translate([pc_plaque[0], pc_plaque[1], z]) rotate([90, 0, 90]) passe_cable();
}

module tout() {
    color(noir) bac();
    color(noir) { boitier(); goupilles_montees(); passe_cables_montes(); }
    color(rouge) translate([0, 0, boitier_haut()]) capuchon();
    for (r = ["propre", "sale"], c = ["gauche", "droite"]) color(noir) support_stl(r, c);
    pieces_conservees();
    papier();
    color("LightSteelBlue") for (t = tuyaux) translate([t[1], t[2], z_tuyaux]) difference() { cylinder(d = t[0], h = 110); translate([0, 0, -1]) cylinder(d = t[0] - 4, h = 112); }
}

if (piece == "bac") bac();
else if (piece == "propre_gauche") a_plat("gauche") support("propre", "gauche");
else if (piece == "propre_droite") a_plat("droite") support("propre", "droite");
else if (piece == "sale_gauche")   a_plat("gauche") support("sale", "gauche");
else if (piece == "sale_droite")   a_plat("droite") support("sale", "droite");
else if (piece == "supports") { for (r = ["propre", "sale"], c = ["gauche", "droite"]) support(r, c); }
else if (piece == "conservees") pieces_conservees();
else if (piece == "supports_stl") { for (r = ["propre", "sale"], c = ["gauche", "droite"]) support_stl(r, c); }
else if (piece == "nouvelles") { color(noir) bac(); for (r = ["propre", "sale"], c = ["gauche", "droite"]) color(noir) support(r, c); }
else tout();

// flotteur vertical : dans la plage de la fente, bascule sous le bord de déversement, flotteur loin du papier
// même tout en bas (le papier longe les parois inclinées du V)
flotteur_z_min = lamage_z[0] + tenon_demi_h();
flotteur_z_max = lamage_z[1] - tenon_demi_h();
assert(flotteur_z >= flotteur_z_min && flotteur_z <= flotteur_z_max, "équerre du flotteur hors de la fente");
assert(flotteur_z + declenchement_z() <= z_deversoir - 10, "flotteur réglé trop haut : l'eau passerait par le déversoir");
assert(barre_face_y + flotteur_bord_y() <= u_in(flotteur_z_min + flotteur_bas()) - 3, "flotteur contre le papier en position basse");
echo(flotteur_reglage = [flotteur_z_min, flotteur_z_max], bascule = [flotteur_z_min + declenchement_z(), flotteur_z_max + declenchement_z()]);

// trou des fils dans les plaques du rouleau sale : loin des pions de collage et du rebord
for (v = vis) assert(norm([v[0] - pc_axe[0], v[1] - pc_axe[1]]) >= trou_cable_d / 2 + 5 + 2, "trou des fils sur un pion de la plaque");
echo(trou_fils_plaques = pc_axe);
// crochets de P2 (socle de u 35,7 à 72,1, z 137,9 à 158,9) : hors des pions et des passe-câbles de la plaque
for (v = vis) assert(v[1] + d_trou_pion / 2 < 137.8 || v[0] - d_pion / 2 > 72.1 + 0.5, "crochet de P2 sur un pion");
assert(abs(pc_plaque[1]) - 6 > 72.1, "crochet de P2 sur les passe-câbles de la plaque");
