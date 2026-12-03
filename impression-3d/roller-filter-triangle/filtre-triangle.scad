// Filtre à rouleau « Paragon Rollermat » (printables.com/model/80776), version 113 mm (rouleaux Red Sea),
// replié en TRIANGLE pour une décante de 23 × 32 cm : bac en V, rouleaux au-dessus du bac,
// écartés pour laisser descendre un tuyau Ø 50 (ou 40) et un Ø 25 entre eux.
//
// Pièces NOUVELLES (à imprimer) : le bac en V et les 4 plaques des supports de rouleau.
// Plaques collées sur des pions imprimés avec le bac (pas de vis).
// Toutes les autres pièces sont celles déjà imprimées (copiées dans ce dossier, inchangées).
//
//   piece = "bac"            -> 1. Kosz_triangle_113mm noir - à réimprimer.stl
//   piece = "propre_gauche"  -> 2. support rouleau propre, côté moteur (gauche)
//   piece = "propre_droite"  -> 2. support rouleau propre, côté flotteur (droite)
//   piece = "sale_gauche"    -> 3. support rouleau sale, côté moteur (reçoit le support moteur)
//   piece = "sale_droite"    -> 3. support rouleau sale, côté flotteur (reçoit le docisk du moteur)
//   piece = "tout"           -> ensemble monté (assemblage, pas à imprimer)
//
// Repère : X = axe des rouleaux (celui du STL d'origine, version 113 mm : tout ce qui est à droite décalé de -37),
//          Y = 0 au milieu du filtre (rouleau propre côté -Y, rouleau sale côté +Y), Z = 0 sous le bac.
// Les têtes des plaques (encoche de l'axe, fentes du support moteur et des docisk TPU) sont reprises
// telles quelles des supports 113 mm déjà imprimés : toutes les pièces qui s'y fixent restent compatibles.

piece = "tout";
$fn = 64;

noir  = "#1E1E1E";
rouge = "#C81E1E";

ORIG = "sources/";            // supports 113 mm d'origine déjà imprimés (on en reprend les têtes, pas à réimprimer)
ICI  = "";                    // pièces inchangées copiées dans ce dossier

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
// Tiges du bas (6. Prowadnice Dolne) : dans les angles du V, à 8,2 mm du fond et de la paroi (comme l'original)
z_tige = fond_z + 8.2;
y_tige = a + 8.2 * k - 8.2 * sqrt(1 + k * k) + 0;
// Languette du flotteur (7. Mocowanie Pływaka) et de la fixation sur la vitre (4. Uchwyt Filtra) : paroi droite
z_languette = 162;
// Butées (4. Uchwyt Filtra P1 + TPU P3) : paroi droite
// Butée (4. Uchwyt Filtra P1 + TPU P3) : UNE seule, tout en bas de la paroi droite, au milieu, entre les têtes des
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
z_tuyaux = 170;   // bas des tuyaux (au-dessus des lèvres)
// Pions des plaques (u = distance au milieu, z) : imprimés sur les flancs du bac, ils traversent la plaque et
// on colle (pas de vis métallique). Ø 6 dans un trou de Ø 6,4, dépassent de 1,5 mm de la plaque.
vis = [[44, 92], [58, 117], [76, 142]];
d_pion = 6; d_trou_pion = 6.4; depasse_pion = 1.5;
module pion_x(y, z, x0, x1) { // de x0 vers x1, bout chanfreiné
    sens_x = x1 > x0 ? 1 : -1; L = abs(x1 - x0);
    translate([x0, y, z]) rotate([0, sens_x * 90, 0]) { cylinder(d = d_pion, h = L - 0.8); translate([0, 0, L - 0.8]) cylinder(d1 = d_pion, d2 = d_pion - 1.6, h = 0.8); }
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
    for (s = [-1, 1]) translate([s * u_bourrelet, z_levre]) circle(r = r_bourrelet);
}
module profil_int() polygon([[-u_in(fond_z), fond_z], [u_in(fond_z), fond_z], [u_in(z_levre), z_levre], [-u_in(z_levre), z_levre]]);

module fente(l) hull() for (t = [-l / 2, l / 2]) translate([0, 0, t]) rotate([90, 0, 0]) cylinder(d = 5, h = 12, center = true);

// bec en saillie sur la paroi gauche : plancher légèrement incliné vers l'extérieur, joues, dessous à 45° (sans support)
module bec() {
    x0 = x_ext_g + 0.01; x1 = x_ext_g - s_deversoir;
    w = l_deversoir / 2 + j_deversoir;
    difference() {
        hull() {
            translate([x1, -w, z_deversoir - 2 - 2.4]) cube([0.01, 2 * w, 2.4 + 6]);              // bout du bec
            translate([x0 - 0.01, -w, z_deversoir - 2.4 - s_deversoir]) cube([0.01, 2 * w, s_deversoir + 2.4 + 12]);  // contre la paroi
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
            en_x(x_int_g, x_int_d) difference() { profil_ext(); profil_int(); }
            // parois latérales pleines
            en_x(x_ext_g, x_int_g + 0.01) hull() profil_ext();
            en_x(x_int_d - 0.01, x_ext_d) hull() profil_ext();
            // languette du flotteur / de la fixation sur la vitre (mêmes cotes que l'original : 3,4 mm, trou Ø 11)
            en_x(90.6, 94.0) hull() { translate([0, z_languette]) circle(r = 12); translate([-12, 110]) square([24, 1]); }
            // bossages des têtes de tige à droite
            for (s = [-1, 1]) cyl_x(s * y_tige, z_tige, 21, x_ext_d - 0.01, 97);
            cyl_x(butee[0], butee[1], 26, x_ext_d - 0.01, 94.0);   // bossage de la butée
            // butées : logement de 1 mm (Ø 22,8) dans un bossage
            // cales sous les plaques des supports (comblent le jeu paroi / plaque)
            for (s = [-1, 1], v = vis) {
                cyl_x(s * v[0], v[1], 10, plaque_g[1] + 0.1, x_ext_g + 0.01);
                cyl_x(s * v[0], v[1], 10, x_ext_d - 0.01, plaque_d[0] - 0.1);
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
            cyl_x(s * y_tige, z_tige, 10.8, x_ext_g - 1, 98);
            cyl_x(s * y_tige, z_tige, 15.6, 92.3, 98);
        }
        // portée du support du flotteur : face intérieure à 90,6 comme l'original (le support y est plaqué)
        translate([x_int_d - 0.01, -16, 8]) cube([90.6 - x_int_d + 0.01, 32, 150]);
        // logement de la butée
        cyl_x(butee[0], butee[1], 22.8, x_logement_butee, 95);
        // trou de la languette
        cyl_x(0, z_languette, 11, 89, 95);
        // échancrure du bord de déversement dans la paroi gauche
        translate([x_ext_g - 1, -l_deversoir / 2, z_deversoir]) cube([x_int_g - x_ext_g + 1.01, l_deversoir, 100]);
    }
}

// ---------------------------------------------------------------- supports de rouleau (4 plaques)
// Profil de la plaque sous la tête (u = distance au milieu du filtre, z)
plaque_pts = [[36, 190], [131, 190], [131, 170], [86, 100], [68, 80], [42, 80], [36, 90]];
nervure = 2.4;      // largeur du rebord raidisseur
z_nervure = 174;    // pas de rebord au-dessus (place du support moteur et des docisk)

function sens(rouleau) = rouleau == "propre" ? -1 : 1;
module vers_rouleau(rouleau) // assemblage d'origine -> filtre en triangle
    translate(rouleau == "propre" ? [0, -y_rouleau - o_propre[0], z_rouleau - o_propre[1]]
                                  : [0,  y_rouleau - o_sale[0],   z_rouleau - o_sale[1]]) children();

module tete(rouleau, x) vers_rouleau(rouleau) intersection() {
    if (rouleau == "propre") translate([-36.6, 478.7, 316.6]) import(str(ORIG, "2. Uchwyt_Rolki_Czysta_Strona_113mm noir.stl"));
    else                     translate([-36.6, 739.5, 316.6]) import(str(ORIG, "3. Uchwyt_Rolki_Brudna_Strona_113mm noir.stl"));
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
            else                  en_x(x[1] - 0.01, x[1] + h_reb) rebord(s);
        }
        for (v = vis) cyl_x(s * v[0], v[1], d_trou_pion, x[0] - 10, x[1] + 10);
    }
}
// Plaque posée à plat sur le plateau (face intérieure en dessous, rebord vers le haut)
module a_plat(cote) {
    if (cote == "gauche") translate([0, 0, plaque_g[1]]) rotate([0, 90, 0]) children();
    else                  translate([0, 0, -plaque_d[0]]) rotate([0, -90, 0]) children();
}

// Plaques déjà exportées (« - à réimprimer ») remises en place : l'assemblage n'a pas besoin de sources/
function fichier_support(r, c) = str(r == "propre" ? "2. Uchwyt_Rolki_Czysta_Strona_triangle_" : "3. Uchwyt_Rolki_Brudna_Strona_triangle_",
                                     c, r == "sale" && c == "gauche" ? "_moteur" : "", " noir - à réimprimer.stl");
module support_stl(r, c) {
    if (c == "gauche") rotate([0, -90, 0]) translate([0, 0, -plaque_g[1]]) import(fichier_support(r, c));
    else               rotate([0, 90, 0]) translate([0, 0, plaque_d[0]]) import(fichier_support(r, c));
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
        color(noir) translate([-39.2, o_propre[0] - 19.2, o_propre[1] - 19.2]) stl("5__Rolki_Włókniny_-_P3__Prowadnica_Czysta_Strona__113mm_mandrin38 noir.stl");
        color(rouge) for (dx = [0, 156.4 + dx_113]) translate([dx, 0, 0]) stl("5. Rolki Włókniny - P1 (Dysk Czysta Strona x2) rouge.stl");
    }
    // rouleau sale : axe, flasques, docisk, moteur
    groupe_rouleau("sale") {
        color(noir) translate([-39.2, 784.1, 408]) stl("5__Rolki_Włókniny_-_P4__Prowadnica_Brudna_Strona__113mm noir.stl");
        color(rouge) translate([-22.2, 788.9, 406.8]) stl("5__Rolki_Włókniny_-_P6__Docisk_Brudna_Strona__113mm rouge.stl");
        color(rouge) for (dx = [0, 153.4 + dx_113]) translate([dx, 0, 0]) stl("5. Rolki Włókniny - P2 (Dysk Brudna Strona x2) rouge.stl");
        color(rouge) stl("8. Mocowanie Silnik - P1 (Osłona Silnika) rouge.stl");
        color(rouge) stl("8. Mocowanie Silnik - P2 (Mocowanie Silnika) rouge .stl");
        color(rouge) translate([dx_113, 0, 0]) stl("8. Mocowanie Silnik - P3 (Docisk Mocowania) rouge.stl");
        color(noir) for (dx = [-166.6, dx_113]) translate([dx, 0, 0]) {
            stl("10. TPU - P1 (Docisk 1 x2) noir.stl");
            stl("10. TPU - P2 (Docisk 2 x2) noir.stl");
        }
    }
    // tiges du bas, manchons filetés et écrous (côté moteur)
    for (s = [-1, 1]) translate([0, s * y_tige - o_tige[0], z_tige - o_tige[1]]) {
        color(rouge) translate([-34.03, 575.95, 250.75]) stl("6__Prowadnice_Dolne_-_P1_x2_113mm rouge.stl");
        color(rouge) stl("6. Prowadnice Dolne - P2 (Nakrętki x2) rouge.stl");
        color(rouge) stl("6. Prowadnice Dolne - P3 (Gwintowana Nasada x2) rouge.stl");
    }
    // flotteur et fixation sur la vitre (sur la languette de la paroi droite)
    groupe_languette() {
        color(noir) {
            stl("7. Mocowanie Pływaka - P1 (Główne) noir.stl");
            stl("7. Mocowanie Pływaka - P2 (Nasada Gwintowana) noir.stl");
            stl("7. Mocowanie Pływaka - P3 (Nakrętka) noir.stl");
            stl("7. Mocowanie Pływaka - P4 (Dystans Czujnika) noir.stl");
            translate([0, 8.5, 52]) stl("7. Mocowanie Pływaka - P4 (Dystans Czujnika) noir.stl");
        }
        color(rouge) {
            stl("4. Uchwyt Filtra - P2 (Mocowanie Filtra) rouge.stl");
            for (dy = [0, 49.7]) translate([0, dy, 0]) {
                stl("4. Uchwyt Filtra - P3 (Mocowanie Filtra Wkłady x2) rouge.stl");
                stl("4. Uchwyt Filtra - P4 (Mocowanie Filtra Śruby x2) rouge.stl");
                stl("4. Uchwyt Filtra - P7 (Mocowanie Szyba Śruby x2) rouge.stl");
            }
            translate([147.2, 608, 443 - 171]) stl("4. Uchwyt Filtra - P5 (Mocowanie Szyba)_171mm rouge.stl");
            stl("4. Uchwyt Filtra - P9 (Na Szybę 8mm) rouge.stl");
        }
    }
    // butées
    translate([dx_113 + x_logement_butee - 93.0, butee[0] - o_butee[0], butee[1] - o_butee[1]]) {
        color(rouge) stl("4. Uchwyt Filtra - P1 (Odbojnik x2) rouge.stl");
        color(noir) translate([0, o_butee[0] - 722.5, 0]) stl("10. TPU - P3 (Odbojnik x2) noir.stl");  // fichier placé sur la 2e butée
    }
}

module tout() {
    color(noir) bac();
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
