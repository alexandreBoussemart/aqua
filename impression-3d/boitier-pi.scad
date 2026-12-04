// Boîtier du Raspberry Pi 4 à imprimer en 3D, inspiré du boîtier de l'utilisateur (boitier-reef-pi/boitier pi/ :
// pi4_bottom.stl + TOPrpi4_fan_40mm.stl) : base basse à fentes d'aération dans le fond (mêmes fentes dans l'équerre
// de la plaque, l'air traverse) + couvercle bas, juste au-dessus des USB, **ventilateur 40 mm 12 V vissé dehors**
// sur le dessus (trou Ø 38), **bout USB / Ethernet ouvert** (languettes entre les prises), fente de la nappe GPIO
// 40 fils, rangée de fentes à côté du ventilateur ; assemblés par 4 vis M2. Monté debout sur l'équerre de la plaque :
// 4 vis M2 × 8 passées par l'arrière de l'équerre, vissées dans le fond (avant-trous + plots sous la carte), et
// 4 vis M2 × 14 par les oreilles (couvercle + base) dans les avant-trous de l'équerre.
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
haut_interieur = 17;    // au-dessus de la carte : USB (16 mm) ; le ventilateur est dehors
dessus = 2;
vis_d = 2.4;            // vis de 2 mm
avant_trou = 1.7;

/* [Ventilateur] */
ventilo = 40;           // 40 × 40 × 10 mm, 12 V (prise « OUT 12 V » du boîtier des connecteurs)
ventilo_entraxe = 32;
ventilo_trou = 38;      // ouverture sous le ventilateur (comme le boîtier de référence)
ventilo_vis_d = 3.2;    // vis fournies avec le ventilateur, passées de l'intérieur du couvercle
ventilo_centre = [29.5, 24];  // sur le SoC BCM2711, décalé vers l'USB-C pour laisser 1 mm avant la fente de la nappe
// câble du ventilateur : dehors, vers la prise « OUT 12 V » du boîtier des connecteurs (la nappe occupe tout le GPIO)

/* [Aérations] */
fentes_fond = [for (i = [0 : 7]) 12 + i * 8.5];   // x des fentes du fond (le long de y, de 14 à 42)
fente_fond_y = [14, 42];
fente_fond_l = 4;
fentes_dessus = [for (i = [0 : 5]) 56 + i * 4.5]; // x des fentes du dessus, entre le ventilateur et le bout ouvert
languettes = [18, 35.7];    // y des languettes du bout ouvert : entre les 2 USB, entre l'USB 3.0 et l'Ethernet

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
ports_pi = [[9, 13.25, 16], [27, 13.25, 16], [45.75, 16, 13.5]];                   // x = 85 : USB 2.0, USB 3.0, Ethernet (centre y, largeur, hauteur)
microsd = [28, 15];                                                                    // x = 0, sous la carte
nappe = [[2.5, 46.5], [62.5, pi[1] + jeu]];                                            // fente au-dessus du connecteur GPIO

// oreilles de fixation du couvercle : hors des ports (côté microSD, côté GPIO, coin libre côté USB-C)
oreilles = [[x0 - 4, 8], [x0 - 4, 48], [78, y0 + ext[1] + 4], [78, y0 - 4]];
// vis de fixation sur l'équerre de la plaque (vissées par l'extérieur dans le fond, hors des entretoises et des fentes)
vis_plaque = [[16.25, 7.5], [50.25, 7.5], [16.25, 48.5], [50.25, 48.5]];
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
        // oreilles percées de part en part : vis M2 × 14 couvercle + base, vissées dans l'équerre de la plaque
        for (o = oreilles) translate([o[0], o[1], -1]) cylinder(d = vis_d, h = z_carte + 2);
        for (v = vis_plaque) translate([v[0], v[1], -1]) cylinder(d = avant_trou, h = fond + plot_vis + 0.5);
        translate([0, 0, -1]) linear_extrude(fond + 2) fentes_fond_2d();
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

// fentes oblongues du fond (repère de la carte) ; reprises dans l'équerre de la plaque
module fentes_fond_2d() {
    for (x = fentes_fond) hull() for (y = fente_fond_y) translate([x, y]) circle(d = fente_fond_l);
}

module pi_couvercle() {
    difference() {
        union() {
            pave([x0, y0, z_carte], [x0 + ext[0], y0 + ext[1], h_total]);
            translate([0, 0, z_carte]) oreille(3);
        }
        pave([-jeu, -jeu, z_carte - 1], [pi[0] + jeu, pi[1] + jeu, h_total - dessus]);
        for (p = ports_bas) translate([p[0] - p[1] / 2, y0 - 1, z_carte - 1]) cube([p[1], paroi + 2, p[2] + 1]);
        // bout USB / Ethernet ouvert sur toute la hauteur sous le dessus (languettes rajoutées ci-dessous)
        pave([pi[0], -jeu, z_carte - 1], [x0 + ext[0] + 1, pi[1] + jeu, h_total - dessus]);
        // fente de la nappe : la fiche IDC passe, le couvercle s'enlève nappe branchée
        pave([nappe[0][0], nappe[0][1], h_total - dessus - 1], [nappe[1][0], nappe[1][1], h_total + 1]);
        // ventilateur vissé dehors : ouverture et vis
        translate([ventilo_centre[0], ventilo_centre[1], h_total - dessus - 1]) {
            cylinder(d = ventilo_trou, h = dessus + 2, $fn = 96);
            for (sx = [-1, 1], sy = [-1, 1]) translate([sx * ventilo_entraxe / 2, sy * ventilo_entraxe / 2, 0]) cylinder(d = ventilo_vis_d, h = dessus + 2);
        }
        // aérations : fentes du dessus (entre ventilateur et bout ouvert), côté microSD et côté GPIO
        for (x = fentes_dessus) hull() for (y = [8, 40]) translate([x, y, h_total - dessus - 1]) cylinder(d = 2.4, h = dessus + 2);
        for (i = [0 : 4]) translate([x0 - 1, 14 + i * 7, z_carte + 3]) cube([paroi + 2, 3, 10]);
        for (i = [0 : 7]) translate([8 + i * 8, pi[1] + jeu - 1, z_carte + 3]) cube([3, paroi + 2, 9]);
        for (o = oreilles) translate([o[0], o[1], z_carte - 1]) cylinder(d = vis_d, h = 5);
    }
    // languettes entre les prises (tiennent le dessus au bout ouvert)
    for (y = languettes) translate([pi[0] + jeu, y - 1, z_carte]) cube([paroi, 2, h_total - z_carte]);
}

// carte et ventilateur schématiques (vue d'ensemble)
module pi_fantome() {
    color("green") translate([0, 0, z_carte - carte_ep]) cube([pi[0], pi[1], carte_ep]);
    color("silver") for (p = ports_pi) translate([pi[0] - 17.4 + 2.6, p[0] - p[1] / 2, z_carte]) cube([17.4, p[1], p[2]]);
    color("black") translate([7, 50, z_carte]) cube([51, 5, 8.5]);
    pi_ventilo();
}

// ventilateur posé dehors sur le dessus (schématique)
module pi_ventilo() {
    color("DimGray") translate([ventilo_centre[0] - ventilo / 2, ventilo_centre[1] - ventilo / 2, h_total]) cube([ventilo, ventilo, 10]);
}

// ---------------------------------------------------------------- pour plaque.scad (use <boitier-pi.scad>)
function pi_exterieur() = [x0, y0, ext[0], ext[1], h_total];
function pi_vis_plaque() = vis_plaque;
function pi_fentes_fond() = [for (x = fentes_fond) [x, fente_fond_y[0], fente_fond_y[1], fente_fond_l]];
function pi_oreilles() = oreilles;
function pi_connecteur_gpio() = [32.5, 52.5];
function pi_ventilo_epaisseur() = 10;

if (piece == "pi_base") pi_base();
else if (piece == "pi_couvercle") translate([0, 0, h_total]) rotate([180, 0, 0]) translate([0, 0, 0]) pi_couvercle();   // à plat, dessus sur le plateau
else if (piece == "tout") {
    color("SteelBlue") pi_base();
    pi_fantome();
    color("LightSteelBlue", 0.55) translate([0, 0, 25]) pi_couvercle();
}

// le ventilateur pose à plat sur le dessus, sans couvrir la fente de la nappe ni les fentes du dessus
assert(ventilo_centre[1] + ventilo / 2 <= nappe[0][1], "ventilateur sur la fente de la nappe");
assert(ventilo_centre[1] - ventilo / 2 >= y0, "ventilateur hors du dessus côté USB-C");
assert(ventilo_centre[0] + ventilo / 2 < fentes_dessus[0] - 1.2, "ventilateur sur les fentes du dessus");
// languettes entre les prises (USB 13,25 mm de large, Ethernet 16)
for (l = languettes) assert(len([for (p = ports_pi) if (abs(l - p[0]) < p[1] / 2 + 1) 1]) == 0, "languette sur une prise");
// fentes du fond hors des plots de vis et des entretoises
for (x = fentes_fond, v = concat(vis_plaque, trous_pi))
    assert(abs(x - v[0]) >= fente_fond_l / 2 + 3 || v[1] + 3 <= fente_fond_y[0] - fente_fond_l / 2 || v[1] - 3 >= fente_fond_y[1] + fente_fond_l / 2, "fente du fond sur un plot");
