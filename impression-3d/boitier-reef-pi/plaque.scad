// Plaque de montage AQUA, une seule pièce de 178 × 178 mm (plateau 180 × 180) : boîtier des connecteurs à l'avant,
// derrière lui le boîtier du Pi 4 **debout** sur une équerre (couvercle et ventilateur, vissé dehors, tournés vers le
// boîtier des connecteurs, nappe GPIO en face de sa fente ; fentes du fond reprises dans l'équerre), le convertisseur 12 V → 5 V 5 A (Greluma, 58,3 × 25 × 20,5 mm, 2 trous
// de 4 mm à 51 mm) et l'équerre du connecteur d'alimentation 12 V.
// Vis de 2 mm autotaraudeuses (avant-trous) ; plaque fixée à son support par 4 vis Ø 4 fraisées.
//
// Rendu des STL : make impression-3d → impression-3d/boitier-reef-pi/stl/6. Plaque noir.stl
// piece = "plaque" | "tout" (ensemble monté : stl/assemblage.stl, assemblage.3mf en couleurs).

use <boitier-connecteurs.scad>
use <boitier-pi.scad>
use <decor.scad>

piece = "tout";

/* [Plaque] */
largeur = 178;          // ≤ 180 (plateau)
profondeur = 178;
ep = 4;
avant_trou = 1.7;       // vis de 2 mm autotaraudeuses
vis_d = 2.4;
fixation_d = 4.2;       // vis de fixation de la plaque (bois, Ø 4), têtes fraisées
fixation_tete = 8.5;
trous_fixation = [[6, 6], [largeur - 6, 6], [6, profondeur - 6], [largeur - 6, profondeur - 6]];

/* [Placement] */
cx_origine = [1.5, 0];  // coin avant gauche du boîtier des connecteurs (façade au bord de la plaque)
// Pi debout : repère de la carte (x bord microSD, y bord USB-C, z fond du boîtier) → plaque
// (pi_x − x, pi_dos − z, pi_z − y) : connecteur GPIO en bas, USB-C / HDMI en haut, USB / Ethernet vers la gauche
pi_x = 104;             // connecteur GPIO (x = 32,5 de la carte) en face de la fente de la nappe
pi_dos = 173;           // fond du boîtier du Pi contre l'équerre
pi_z = 69;              // oreilles du bas à 2 mm de la plaque
equerre_ep = 5;
decor_gravure = 1;      // décor récifal gravé au dos de l'équerre du Pi (0 = sans)
alim5 = [146.5, 136];   // centre du convertisseur, posé en long suivant x (entraxe des trous suivant x)
alim5_dim = [44, 25, 20.5];      // corps (long, large, haut)
alim5_long = 58.3;               // pattes comprises
alim5_entraxe = 51;
jack12 = [146.5, profondeur - 3];   // équerre du connecteur 12 V (face arrière), derrière le convertisseur
jack_d = 11;            // embase jack DC 5,5 × 2,1 / 2,5 type DC-022 (11 mm) ; 8 mm pour le modèle DC-099
jack_h = 15;            // hauteur de l'axe au-dessus de la plaque

/* [Couleurs de l'ensemble monté (filaments)] */
noir = "#1E1E1E";
rouge = "#C81E1E";

$fn = 48;

function sur_pi(p) = [pi_x - p[0], pi_dos, pi_z - p[1]];
module pose_pi() { translate([pi_x, pi_dos, pi_z]) rotate([0, 180, 0]) rotate([90, 0, 0]) children(); }

module coins_arrondis(b) { offset(r = 4) offset(delta = -4) square(b); }

module avant_trous_2d() {
    for (v = connecteurs_vis_fond()) translate(cx_origine + v) circle(d = avant_trou);
    for (s = [-1, 1]) translate([alim5[0] + s * alim5_entraxe / 2, alim5[1]]) circle(d = avant_trou);
}

module fixations() {
    for (t = trous_fixation) translate([t[0], t[1], -1]) {
        cylinder(d = fixation_d, h = ep + 2);
        translate([0, 0, ep + 1 - (fixation_tete - fixation_d) / 2]) cylinder(d1 = fixation_d, d2 = fixation_tete, h = (fixation_tete - fixation_d) / 2 + 0.01);
    }
}

// équerre du Pi : paroi au bord arrière, avant-trous des 4 oreilles du boîtier (vis par devant), fentes d'aération
module equerre_pi() {
    e = pi_exterieur();                       // [x0, y0, long, large, haut]
    x1 = pi_x - (e[0] + e[2]) - 4;            // côté USB / Ethernet
    x2 = pi_x - e[0] + 12;                    // côté microSD (oreilles comprises)
    // jusqu'au bord USB-C, oreilles du couvercle comprises (Ø 8 : sinon celle du haut est dans le vide)
    h = max(pi_z - e[1] + 2, max([for (o = pi_oreilles()) pi_z - o[1] + 4 + 2]));
    difference() {
        union() {
            translate([x1, pi_dos, 0]) cube([x2 - x1, equerre_ep, h]);
            // jambes de force : grande côté microSD, basse côté USB (sous la prise Ethernet)
            translate([x2 - 3, 0, 0]) rotate([90, 0, 90]) linear_extrude(3)
                polygon([[pi_dos + 0.01, 0], [pi_dos - 16, 0], [pi_dos + 0.01, h * 0.75]]);
            translate([x1, 0, 0]) rotate([90, 0, 90]) linear_extrude(3)
                polygon([[pi_dos + 0.01, 0], [pi_dos - 16, 0], [pi_dos + 0.01, 13]]);
        }
        // seule fixation du boîtier du Pi : avant-trous des oreilles (vis M2 × 14 : couvercle 3 + base 8, 3 mm dans l'équerre)
        for (o = pi_oreilles()) let(q = sur_pi(o)) translate([q[0], pi_dos - 1, q[2]]) rotate([-90, 0, 0])
            cylinder(d = avant_trou, h = equerre_ep + 2);
        // fentes du fond du boîtier du Pi, reprises dans l'équerre : l'air soufflé par le ventilateur ressort derrière
        for (f = pi_fentes_fond()) hull() for (y = [f[1], f[2]]) let(q = sur_pi([f[0], y]))
            translate([q[0], pi_dos - 1, q[2]]) rotate([-90, 0, 0]) cylinder(d = f[3], h = equerre_ep + 2);
        // décor gravé au dos (u de droite à gauche vu de derrière), autour des vis des oreilles
        if (decor_gravure > 0) let(trous = [for (o = pi_oreilles()) let(q = sur_pi(o)) [x2 - q[0], q[2]]])
            translate([x2, pi_dos + equerre_ep, 0]) rotate([0, 0, 180]) rotate([90, 0, 0])
                gravure_decor(decor_gravure) { scene_equerre(x2 - x1, h, trous, 0); scene_equerre(x2 - x1, h, trous, 1); }
    }
}

module support_jack() {
    l = 22; e = 3; h = jack_h + jack_d / 2 + 5;
    translate([jack12[0], jack12[1], 0]) difference() {
        union() {
            translate([-l / 2, 0, 0]) cube([l, e, h]);
            for (sx = [-1, 1]) translate([sx * (l / 2 - 1.5) - 1.5, 0, 0])
                rotate([90, 0, 90]) linear_extrude(3) polygon([[0, 0], [-7, 0], [0, h * 0.7]]);
        }
        translate([0, -1, jack_h]) rotate([-90, 0, 0]) cylinder(d = jack_d, h = e + 2);
    }
    translate([jack12[0], jack12[1] - 13, 0]) linear_extrude(0.6) text("12 V", size = 4, font = "DejaVu Sans:style=Bold", halign = "center");
}

module plaque() {
    difference() {
        linear_extrude(ep) difference() { coins_arrondis([largeur, profondeur]); avant_trous_2d(); }
        fixations();
    }
    translate([0, 0, ep]) {
        equerre_pi();
        support_jack();
        translate([alim5[0] - alim5_long / 2 - 2, alim5[1], 0]) rotate(90) linear_extrude(0.6)
            text("5 V", size = 5, font = "DejaVu Sans:style=Bold", halign = "center");
    }
}

// convertisseur schématique
module alim5_fantome() {
    color("Gainsboro") translate([alim5[0], alim5[1], ep]) {
        translate([-alim5_long / 2, -alim5_dim[1] / 2, 0]) cube([alim5_long, alim5_dim[1], 2]);
        translate([-alim5_dim[0] / 2, -alim5_dim[1] / 2, 0]) cube([alim5_dim[0], alim5_dim[1], alim5_dim[2]]);
    }
}

if (piece == "plaque") plaque();
else {
    color(noir) plaque();
    // une pièce par objet (3MF : un objet et une couleur par pièce)
    color(noir) translate([cx_origine[0], cx_origine[1], ep]) boitier();
    color(rouge) translate([cx_origine[0], cx_origine[1], ep]) translate(connecteurs_support()) rotate(180) support_gpio();
    color(rouge) translate([cx_origine[0], cx_origine[1], ep]) translate([connecteurs_dimensions()[0], 0, connecteurs_dimensions()[2] + 2]) rotate([0, 180, 0]) couvercle_piece();
    color(noir) translate([0, 0, ep]) pose_pi() pi_base();
    color(rouge) translate([0, 0, ep]) pose_pi() pi_couvercle();
    translate([0, 0, ep]) pose_pi() pi_ventilo();
    alim5_fantome();
}

// nappe GPIO : le connecteur du Pi debout (50,8 mm de broches) est en face de la fente du boîtier des connecteurs,
// en largeur et en hauteur (nappe droite, sous le ventilateur du couvercle)
let(n = connecteurs_nappe(), g = sur_pi(pi_connecteur_gpio()), fx = cx_origine[0] + n[0], fz = n[1]) {
    assert(abs(g[0] - fx) + 50.8 / 2 <= n[2] / 2, "connecteur GPIO du Pi pas en face de la fente de la nappe (largeur)");
    assert(abs(g[2] - fz) + 2.5 <= n[3] / 2, "connecteur GPIO du Pi pas en face de la fente de la nappe (hauteur)");
    echo(gpio_pi = g, fente = [fx, fz]);
}
