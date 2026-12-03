// Boîtier du Raspberry Pi 4 à imprimer en 3D, dans l'esprit des boîtiers Pi 4 de Thingiverse : base (entretoises,
// accès microSD) + couvercle coupé au ras de la carte (découpes des ports, ventilateur 40 mm 12 V au-dessus du SoC,
// fente de la nappe GPIO 40 fils, aérations), assemblés par 4 vis M2. Monté debout sur l'équerre de la plaque :
// 4 vis M2 × 8 passées par l'arrière de l'équerre, vissées dans le fond (avant-trous + plots sous la carte).
// Cotes du Pi 4 : plan mécanique officiel (carte 85 × 56, trous à 3,5 mm des bords, entraxe 58 × 49).
//
// Rendu des STL : make impression-3d → impression-3d/boitier-reef-pi/pi_base.stl, pi_couvercle.stl
// piece = "pi_base" | "pi_couvercle" | "tout" (vue d'ensemble).

piece = "tout";

/* [Boîtier] */
jeu = 1;                // carte → parois
paroi = 2;
fond = 2.5;             // assez épais pour fraiser les vis de fixation sur la plaque
entretoise_pi = 4;      // sous la carte (soudures, microSD)
carte_ep = 1.5;
haut_interieur = 22;    // au-dessus de la carte : USB (16 mm), ventilateur (10 mm) au-dessus d'un petit dissipateur
dessus = 2;
vis_d = 2.4;            // vis de 2 mm
avant_trou = 1.7;

/* [Ventilateur] */
ventilo = 40;           // 40 × 40 × 10 mm, 12 V (prise « OUT 12 V » du boîtier des connecteurs)
ventilo_entraxe = 32;
ventilo_vis_d = 3.2;    // vis fournies avec le ventilateur (M3 / M2,5)
ventilo_centre = [29.5, 24];  // sur le SoC BCM2711, décalé vers l'USB-C pour laisser 1 mm avant la fente de la nappe
fil_ventilo_d = 5;      // passage du câble du ventilateur (alimenté en 12 V par le boîtier des connecteurs : la nappe occupe tout le connecteur GPIO)

$fn = 48;

// ---------------------------------------------------------------- repère de la carte : x = 0 bord microSD, y = 0 bord USB-C
pi = [85, 56];
trous_pi = [[3.5, 3.5], [61.5, 3.5], [3.5, 52.5], [61.5, 52.5]];
z_carte = fond + entretoise_pi + carte_ep;   // dessus de la carte
x0 = -jeu - paroi; y0 = -jeu - paroi;      // coin extérieur
ext = [pi[0] + 2 * (jeu + paroi), pi[1] + 2 * (jeu + paroi)];
h_total = z_carte + haut_interieur + dessus;

// découpes (centre le long de la paroi, largeur, hauteur au-dessus de la carte, descente sous la carte)
ports_bas = [[11.2, 12, 8, 3], [26, 11, 8, 3], [39.5, 11, 8, 3], [54, 8, 8, 3]];   // y = 0 : USB-C, micro-HDMI 0 et 1, audio
ports_droite = [[9, 15, 17.5], [27, 15, 17.5], [45.75, 17, 14.5]];                  // x = 85 : USB 2.0, USB 3.0, Ethernet
microsd = [28, 15];                                                                    // x = 0, sous la carte
nappe = [[2.5, 46.5], [62.5, pi[1] + jeu]];                                            // fente au-dessus du connecteur GPIO

// oreilles de fixation du couvercle : hors des ports (côté microSD, côté GPIO, coin libre côté USB-C)
oreilles = [[x0 - 4, 8], [x0 - 4, 48], [78, y0 + ext[1] + 4], [78, y0 - 4]];
// vis de fixation sur l'équerre de la plaque (vissées par l'extérieur dans le fond, entre les entretoises)
vis_plaque = [[18, 14], [48, 14], [18, 42], [48, 42]];
plot_vis = 2;           // plots intérieurs sous les vis (2,5 mm libres sous la carte)

module pave(a, b) { translate(a) cube(b - a); }

// point de la paroi le plus proche d'une oreille (raccord)
function raccord(o) = o[0] < x0 ? [x0 + 1, o[1]] : (o[1] > y0 + ext[1] ? [o[0], y0 + ext[1] - 1] : [o[0], y0 + 1]);

module oreille(h) {
    for (o = oreilles) hull() {
        translate([o[0], o[1], 0]) cylinder(d = 8, h = h);
        translate([raccord(o)[0], raccord(o)[1], 0]) cylinder(d = 8, h = h);
    }
}

module pi_base() {
    difference() {
        union() {
            pave([x0, y0, 0], [x0 + ext[0], y0 + ext[1], z_carte]);
            oreille(z_carte);
        }
        pave([-jeu, -jeu, fond], [pi[0] + jeu, pi[1] + jeu, z_carte + 1]);
        // microSD (sous la carte), ports du bord USB-C (les fiches descendent sous le dessus de la carte)
        translate([x0 - 1, microsd[0] - microsd[1] / 2, fond + 0.5]) cube([paroi + 2, microsd[1], z_carte]);
        for (p = ports_bas) translate([p[0] - p[1] / 2, y0 - 1, z_carte - p[3]]) cube([p[1], paroi + 2, p[3] + 1]);
        for (o = oreilles) translate([o[0], o[1], z_carte - 6]) cylinder(d = avant_trou, h = 7);
        for (v = vis_plaque) translate([v[0], v[1], -1]) cylinder(d = avant_trou, h = fond + plot_vis + 0.5);
    }
    for (v = vis_plaque) translate([v[0], v[1], 0]) difference() {
        cylinder(d = 6, h = fond + plot_vis);
        translate([0, 0, -1]) cylinder(d = avant_trou, h = fond + plot_vis + 0.5);
    }
    // entretoises de la carte (vis M2 × 6 par-dessus)
    for (t = trous_pi) translate([t[0], t[1], 0]) difference() {
        cylinder(d = 6, h = fond + entretoise_pi);
        translate([0, 0, fond + 0.6]) cylinder(d = avant_trou, h = entretoise_pi);
    }
}

module grille(d) {
    // trous hexagonaux dans un disque, centre plein (moyeu du ventilateur)
    intersection() {
        circle(d = d);
        difference() {
            for (i = [-6 : 6], j = [-6 : 6]) translate([i * 4.6 + (j % 2) * 2.3, j * 4]) circle(d = 3.8, $fn = 6);
            circle(d = 8);
        }
    }
}

module pi_couvercle() {
    difference() {
        union() {
            pave([x0, y0, z_carte], [x0 + ext[0], y0 + ext[1], h_total]);
            translate([0, 0, z_carte]) oreille(3);
        }
        pave([-jeu, -jeu, z_carte - 1], [pi[0] + jeu, pi[1] + jeu, h_total - dessus]);
        for (p = ports_bas) translate([p[0] - p[1] / 2, y0 - 1, z_carte - 1]) cube([p[1], paroi + 2, p[2] + 1]);
        for (p = ports_droite) translate([pi[0] - 1, p[0] - p[1] / 2, z_carte - 1]) cube([jeu + paroi + 2, p[1], p[2] + 1]);
        // fente de la nappe : la fiche IDC passe, le couvercle s'enlève nappe branchée
        pave([nappe[0][0], nappe[0][1], h_total - dessus - 1], [nappe[1][0], nappe[1][1], h_total + 1]);
        // ventilateur : grille, vis
        translate([ventilo_centre[0], ventilo_centre[1], h_total - dessus - 1]) {
            linear_extrude(dessus + 2) grille(ventilo - 2);
            for (sx = [-1, 1], sy = [-1, 1]) translate([sx * ventilo_entraxe / 2, sy * ventilo_entraxe / 2, 0]) cylinder(d = ventilo_vis_d, h = dessus + 2);
        }
        // aérations : fentes côté microSD et côté GPIO
        for (i = [0 : 4]) translate([x0 - 1, 14 + i * 7, z_carte + 5]) cube([paroi + 2, 3, 12]);
        for (i = [0 : 7]) translate([8 + i * 8, pi[1] + jeu - 1, z_carte + 5]) cube([3, paroi + 2, 10]);
        // câble du ventilateur
        translate([70, y0 - 1, h_total - dessus - 6]) rotate([-90, 0, 0]) cylinder(d = fil_ventilo_d, h = paroi + 2);
        for (o = oreilles) translate([o[0], o[1], z_carte - 1]) cylinder(d = vis_d, h = 5);
    }
    // butées du ventilateur (le ventilateur se visse sous le dessus)
    translate([ventilo_centre[0], ventilo_centre[1], h_total - dessus - 1.5]) difference() {
        linear_extrude(1.5) difference() { square(ventilo + 3, center = true); square(ventilo + 0.6, center = true); }
    }
}

// carte et ventilateur schématiques (vue d'ensemble)
module pi_fantome() {
    color("green") translate([0, 0, z_carte - carte_ep]) cube([pi[0], pi[1], carte_ep]);
    color("silver") for (p = ports_droite) translate([pi[0] - 21 + 2.5, p[0] - p[1] / 2 + 1, z_carte]) cube([21, p[1] - 2, p[2] - 1.5]);
    color("black") translate([7, 50, z_carte]) cube([51, 5, 8.5]);
    color("DimGray") translate([ventilo_centre[0] - ventilo / 2, ventilo_centre[1] - ventilo / 2, h_total - dessus - 10]) cube([ventilo, ventilo, 10]);
}

// ---------------------------------------------------------------- pour plaque.scad (use <boitier-pi.scad>)
function pi_exterieur() = [x0, y0, ext[0], ext[1], h_total];
function pi_vis_plaque() = vis_plaque;
function pi_oreilles() = oreilles;
function pi_connecteur_gpio() = [32.5, 52.5];

if (piece == "pi_base") pi_base();
else if (piece == "pi_couvercle") translate([0, 0, h_total]) rotate([180, 0, 0]) translate([0, 0, 0]) pi_couvercle();   // à plat, dessus sur le plateau
else if (piece == "tout") {
    color("SteelBlue") pi_base();
    pi_fantome();
    color("LightSteelBlue", 0.55) translate([0, 0, 25]) pi_couvercle();
}

// le cadre du ventilateur ne doit pas mordre sur la fente de la nappe ni sur les parois
assert(ventilo_centre[1] + (ventilo + 3) / 2 <= nappe[0][1], "ventilateur sur la fente de la nappe");
assert(ventilo_centre[1] - (ventilo + 3) / 2 >= -jeu, "ventilateur dans la paroi côté USB-C");
