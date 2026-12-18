// Boîtier MyReefPi v2 : version compacte (≈ 150 × 80 × 102 mm couvercle compris, ≈ 1,2 L au lieu de 2,9).
//
// Les connecteurs sont dans le FOND imprimé : la façade aux 17 GX-12 est imprimée à plat contre le plateau (numéros
// gravés nets, aucun support), le boîtier s'ouvre par l'arrière et le couvercle devient le dos. Posé sur une étagère,
// connecteurs vers l'avant, sans fixation. Trois couches de l'avant vers l'arrière :
//   1. derrière la façade : les embases GX-12 et leurs soudures (gx_prof) ; l'embase GX-16 de l'entrée 12 V est sur
//      le flanc droit, au niveau de l'emplacement libre de la rangée du milieu ;
//   2. le module 8 relais (HW-281, 138 × 56) parallèle à la façade, vissé sur 4 colonnes qui partent de la façade
//      (reliées aux flancs par une nervure), relais et borniers vers l'arrière ;
//   3. une platine amovible (vissée sur 4 appuis des parois haute et basse) qui porte le Raspberry Pi 4 nu, le
//      convertisseur 12 V → 5 V et une demi-plaque à souder (2 × 6 cm) ; on l'enlève (fils en place) pour atteindre
//      les borniers des relais.
// Le ventilateur 40 mm 12 V est vissé sur le couvercle (extraction par l'arrière ; entrées d'air par les fentes du
// dessus et des flancs). Plus de carte d'extension GPIO en T : fils Dupont femelles directement sur le Pi.
// Les fils passent par les 2 bandes libres au-dessus et au-dessous du module relais et de la platine.
//
// Repère du modèle : x vers la droite vu de face, y vers le haut (boîtier posé), z de l'arrière (couvercle, z = 0)
// vers la façade (z = D). p = profondeur comptée depuis la face avant (z = D − p). Chaque pièce est dessinée en
// place et tournée pour l'impression à l'export (piece = …).
//
// Rendu des STL : make impression-3d → impression-3d/boitier-myreefpi-v2/stl/
// piece = "boitier" | "couvercle" | "platine" | "gabarit_percage" | "tout" (ensemble posé, sans le couvercle) |
//         "tout_couvercle" (avec le couvercle et son ventilateur) | "plan_facade" (2D)

piece = "tout";

/* [Boîtier] */
W = 150;                // largeur (x) : module 8 relais (138) + nervures + parois
H = 80;                 // hauteur (y) : 3 rangées de GX-12 ; Pi (56) + fiche USB-C coudée (9) ; parois
D = 99;                 // profondeur sans le couvercle (z) : GX-12, relais, platine, Pi + fils Dupont, ventilateur
paroi = 3;
facade = 3;
couv = 3;               // couvercle (dos)
xi = W / 2 - paroi;     // demi-intérieur
yi = H / 2 - paroi;
function Z(p) = D - p;
vis_d = 2.4;            // passage des vis de 2 mm
avant_trou = 1.7;       // avant-trou d'une vis de 2 mm autotaraudeuse
coin_d = 6.4;           // tubes des vis du couvercle, dans les 4 coins, sur toute la profondeur
coins = [for (sx = [-1, 1], sy = [-1, 1]) [sx * (xi - coin_d / 2), sy * (yi - coin_d / 2)]];

/* [Façade : 17 GX-12] */
pas = [22, 22];         // entraxe (au lieu de 32 × 24) : 6 mm entre 2 collerettes, numéro seul au-dessus du trou
diametre_trou = 12.2;   // filetage M12 + jeu
collerette_r = 8;       // collerette / écrou d'une embase (face avant)
gx_r = 8.1;             // écrou et corps d'une embase derrière la façade
gx_prof = 28;           // embase + soudures derrière la façade
taille_numero = 4;
gravure_num = 0.6;
police = "DejaVu Sans:style=Bold";
serrage = 0.85;
// Même ordre que src/Domain/Connectors::CONNECTORS (numéros 1 à 16 inchangés : ceux des câbles) + 17 = sondes I²C
// (pH / ORP / salinité, connecteur GpioWiring::PROBE_CONNECTOR). Rangée du milieu : 5 connecteurs, l'emplacement
// de droite reste libre pour l'embase GX-16 du flanc droit.
rangees = [
    [["POMPE OSMO", 4], ["ÉCL. REFUGE", 4], ["FILTRE", 4], ["DOSEUSES", 4], ["NOURRISSEUR", 4], ["FUITE", 4]],
    [["RALLONGE 1", 7], ["RALLONGE 2", 7], ["T° EAU", 4], ["T° AIR", 4], ["CORAUX", 4]],
    [["NIVEAU OSMO", 4], ["CUVE OSMO", 4], ["BAILLING", 4], ["ÉCUMEUR", 4], ["REFUGE HAUT", 4], ["SONDES I2C", 4]],
];
colonnes = 6;
function gx(i, j) = [(j - (colonnes - 1) / 2) * pas[0], ((len(rangees) - 1) / 2 - i) * pas[1]];
function avant(i) = i == 0 ? 0 : len(rangees[i - 1]) + avant(i - 1);
gx_centres = [for (i = [0 : len(rangees) - 1], j = [0 : len(rangees[i]) - 1]) gx(i, j)];

/* [Entrée 12 V : GX-16 2 broches sur le flanc droit] */
gx16_trou = 16.2;
gx16_r = 11;            // écrou (19 sur plats) et collerette
gx16_prof = 28;         // embase + soudures derrière le flanc
gx16_y = gx(1, 5)[1];   // au niveau de l'emplacement libre de la rangée du milieu
gx16_p = facade + gx16_r + 3;

/* [Module 8 relais HW-281 (138 × 56, trous Ø 3,1 à 51 × 132, mesuré)] */
relais8 = [138, 56, 17];       // x, y, hauteur (carte + relais)
trous_relais8 = [for (sx = [-1, 1], sy = [-1, 1]) [sx * 66, sy * 25.5]];
p_relais = 38;                 // dessous de la carte (côté façade) : 7 mm derrière les soudures des GX-12
colonne_relais_d = 5.5;
// broches IN1-IN8 / VCC / JD-VCC sur le petit côté gauche : fils Dupont pliés vers la bande du haut, sous la platine
dupont = 20;                   // broche + boîtier Dupont au-dessus de la carte

/* [Platine amovible] */
p_platine = 63;                // face avant de la platine (posée sur les appuis)
platine_ep = 2.5;
appuis_x = [-50, 50];          // appuis sur les parois haute et basse, une vis de 2 mm chacun
appui = [12, 6, 6];            // largeur (x), saillie (y), épaisseur sous la platine (+ chanfrein à 45° de la saillie)
jeu = 0.4;

/* [Raspberry Pi 4 nu, sur la platine] */
// prises USB / Ethernet contre le flanc gauche (inutilisées, Wi-Fi), microSD vers le convertisseur, USB-C en bas
// (fiche coudée dans la bande du bas), connecteur GPIO en haut (fils Dupont)
pi = [85, 56];
trous_pi = [[3.5, 3.5], [61.5, 3.5], [3.5, 52.5], [61.5, 52.5]];   // plan officiel (x depuis le bord microSD, y depuis le bord USB-C)
pi_usb_deborde = 2.5;
pi_xsd = -xi + 1 + pi_usb_deborde + pi[0];   // bord microSD (x)
pi_yc = -yi + 0.5 + 9;                       // bord USB-C (y) : 9 mm pour la fiche coudée
entretoise_pi = 3;
pi_p = p_platine + platine_ep + entretoise_pi;   // face avant de la carte du Pi
// repère de la carte (vue de dessus normale : x bord microSD → USB, y bord USB-C → GPIO, z composants) → modèle :
// on voit le dessus du Pi depuis l'arrière, donc x de la carte = −x du modèle et composants vers −z
function sur_pi(q) = [pi_xsd - q[0], pi_yc + q[1]];

/* [Convertisseur 12 V → 5 V 5 A (58,3 × 25 × 20,5, 2 pattes Ø 4 à 51 mm)] */
alim5 = [25, 58.3, 20.5];
alim5_x = pi_xsd + 6.5;        // bord gauche (6,5 mm devant la microSD)
alim5_entraxe = 51;
alim5_plot = 2;                // plots sous les pattes (vis M2 × 8 + rondelle)

/* [Demi-plaque à souder 2 × 6 cm (plaque 4 × 6 coupée en long)] */
plaque = [20, 60];
plaque_x = alim5_x + alim5[0] + 2;
// trous : les 2 d'origine (bord gauche, 2 mm des bouts) + 2 à percer (bord droit, plus près du milieu : tubes des coins)
plaque_trous = [[2, 2], [2, 58], [18, 8], [18, 52]];
plaque_col = 4;                // colonnes Ø 6 sous la plaque

/* [Ventilateur 40 × 40 × 10 mm 12 V, sur le couvercle] */
ventilo = [40, 10];
ventilo_entraxe = 32;
ventilo_c = [47, 0];
ventilo_vis_d = 3.4;

/* [Fentes d'entrée d'air] */
fentes_p = [41, 58];           // couche des relais, sous la platine

/* [Gravure du dessus] */
titre = "MyReefPi";
poisson_l = 38;

$fn = 48;

// ---------------------------------------------------------------- 2D
module texte(t, taille, h = "center", v = "center") {
    scale([serrage, 1]) text(t, size = taille, font = police, halign = h, valign = v);
}
module facade_trous() for (c = gx_centres) translate(c) circle(d = diametre_trou);
module facade_numeros() {
    for (i = [0 : len(rangees) - 1], j = [0 : len(rangees[i]) - 1])
        translate(gx(i, j) + [0, collerette_r + 0.6]) texte(str(avant(i) + j + 1), taille_numero, "center", "bottom");
}
module poisson() {
    k = poisson_l / 140;
    module forme(f) scale(k) import(str("svg/poisson-", f, ".svg"), dpi = 25.4);
    oeil = [115 * k, (84 - 38) * k];
    translate([-70 * k, -42 * k]) difference() {
        forme("silhouette");
        intersection() { forme("bandes"); offset(r = -0.8) forme("corps"); }
        translate(oeil) difference() { circle(r = 5.4 * k); circle(r = 3.2 * k); }
        difference() { forme("pectorale"); offset(r = -0.7) forme("pectorale"); }
    }
}

// 2D sur une face, lisible boîtier posé : dessus (vu d'en haut, façade en bas ; s → x, t → profondeur p),
// flanc droit (vu de droite ; s → profondeur p, t → y). Extrusion vers l'intérieur de e.
module sur_dessus(e) translate([0, H / 2 + 0.01, D]) multmatrix([[1, 0, 0, 0], [0, 0, -1, 0], [0, -1, 0, 0]]) linear_extrude(e) children();
module sur_flanc_droit(e) translate([W / 2 + 0.01, 0, D]) multmatrix([[0, 0, -1, 0], [0, 1, 0, 0], [-1, 0, 0, 0]]) linear_extrude(e) children();

// ---------------------------------------------------------------- boîtier
module fente_z(x, y, axe) {   // fente traversante allongée suivant z (verticale à l'impression), sur la couche des relais
    hull() for (p = fentes_p) translate([x, y, Z(p)])
        rotate(axe == "x" ? [0, 90, 0] : [90, 0, 0]) cylinder(d = 2.5, h = paroi + 2, center = true, $fn = 12);
}

module boitier() {
    difference() {
        union() {
            difference() {
                translate([-W / 2, -H / 2, 0]) cube([W, H, D]);
                translate([-xi, -yi, -1]) cube([2 * xi, 2 * yi, D - facade + 1]);
            }
            for (c = coins) translate([c[0], c[1], 0]) cylinder(d = coin_d, h = D);
            // colonnes du module relais (depuis la façade), reliées au flanc par une nervure
            for (t = trous_relais8) {
                translate([t[0], t[1], Z(p_relais)]) cylinder(d = colonne_relais_d, h = p_relais);
                translate([t[0] > 0 ? t[0] : -xi - 0.01, t[1] - 1.25, Z(p_relais)]) cube([xi - abs(t[0]) + 0.01, 2.5, p_relais]);
            }
            // appuis de la platine (parois haute et basse) : dessous à 45° côté façade (imprimés façade en bas)
            for (x = appuis_x, sy = [-1, 1]) translate([x - appui[0] / 2, 0, 0]) rotate([90, 0, 90]) linear_extrude(appui[0])
                polygon([[sy * yi, Z(p_platine)], [sy * (yi - appui[1]), Z(p_platine)], [sy * (yi - appui[1]), Z(p_platine - appui[2])],
                         [sy * yi, Z(p_platine - appui[2] - appui[1])]]);
        }
        // façade : trous et numéros gravés
        translate([0, 0, D - facade - 1]) linear_extrude(facade + 2) facade_trous();
        translate([0, 0, D - gravure_num]) linear_extrude(gravure_num + 0.01) facade_numeros();
        // GX-16 du flanc droit (trou en goutte, pointe vers l'arrière = haut à l'impression) et son étiquette
        translate([xi - 1, gx16_y, Z(gx16_p)]) rotate([0, 90, 0]) linear_extrude(paroi + 2) hull() {
            circle(d = gx16_trou);
            translate([gx16_trou / 2 * sqrt(2), 0]) circle(d = 0.01);   // 2D +x = −z du modèle
        }
        sur_flanc_droit(0.6) translate([gx16_p, gx16_y - gx16_r - 1.5]) texte("IN 12 V", 4, "center", "top");
        // vis du couvercle, des relais et de la platine
        for (c = coins) translate([c[0], c[1], -1]) cylinder(d = avant_trou, h = 13, $fn = 16);
        for (t = trous_relais8) translate([t[0], t[1], Z(p_relais) - 1]) cylinder(d = avant_trou, h = 9, $fn = 16);
        for (x = appuis_x, sy = [-1, 1]) translate([x, sy * (yi - appui[1] / 2), Z(p_platine) - 1]) cylinder(d = avant_trou, h = 9, $fn = 16);
        // entrées d'air : flancs et dessus, au niveau des relais
        for (y = [-20 : 5 : 20]) { fente_z(-W / 2 + paroi / 2, y, "x"); fente_z(W / 2 - paroi / 2, y, "x"); }
        for (x = [-42 : 6 : 42]) fente_z(x, H / 2 - paroi / 2, "y");
        // dessus : poisson-clown et titre gravés (seul décor)
        sur_dessus(0.6) {
            // « MyReefPi » : 50 mm de large ; poisson de 38 mm à gauche, 8 mm d'écart
            translate([-28, 80]) poisson();
            translate([24, 80]) texte(titre, 8);
        }
    }
}

// ---------------------------------------------------------------- platine (dessinée en place)
module plot_vis(h, pied) difference() {
    cylinder(d1 = pied, d2 = 6, h = h);
    translate([0, 0, -1]) cylinder(d = avant_trou, h = h + 2, $fn = 16);
}
module platine() {
    z0 = Z(p_platine + platine_ep);   // face arrière (côté composants)
    translate([0, 0, z0]) {
        linear_extrude(platine_ep) difference() {
            union() {
                square([2 * (xi - jeu), 2 * (yi - appui[1] - jeu) - 2 * 0.2], center = true);
                for (x = appuis_x) translate([x, 0]) square([appui[0], 2 * (yi - jeu)], center = true);
            }
            for (c = coins) translate(c) circle(d = coin_d + 2 * jeu);
            for (x = appuis_x, sy = [-1, 1]) translate([x, sy * (yi - appui[1] / 2)]) circle(d = vis_d, $fn = 16);
            // ajourage : sous le Pi, sous ses prises USB, sous le convertisseur
            let(a = sur_pi([10, 9]), b = sur_pi([56, 46])) translate([b[0], a[1]]) offset(r = 3) offset(delta = -3) square([a[0] - b[0], b[1] - a[1]]);
            let(a = sur_pi([66, 9]), b = sur_pi([83, 46])) translate([b[0], a[1]]) offset(r = 3) offset(delta = -3) square([a[0] - b[0], b[1] - a[1]]);
            translate([alim5_x + 4, -alim5_entraxe / 2 + 7]) offset(r = 3) offset(delta = -3) square([alim5[0] - 8, alim5_entraxe - 14]);
        }
        // plots (vers l'arrière, −z)
        mirror([0, 0, 1]) {
            for (t = trous_pi) let(q = sur_pi(t)) translate([q[0], q[1], 0]) plot_vis(entretoise_pi, 7);
            for (sy = [-1, 1]) translate([alim5_x + alim5[0] / 2, sy * alim5_entraxe / 2, 0]) plot_vis(alim5_plot, 8);
            for (t = plaque_trous) translate([plaque_x + t[0], -plaque[1] / 2 + t[1], 0]) plot_vis(plaque_col, 8);
        }
    }
}

// ---------------------------------------------------------------- couvercle (dos), avec le ventilateur
module couvercle() {
    translate([0, 0, -couv]) difference() {
        translate([-W / 2, -H / 2, 0]) linear_extrude(couv) offset(r = 1) offset(delta = -1) square([W, H]);
        for (c = coins) translate([c[0], c[1], -1]) {
            cylinder(d = vis_d, h = couv + 2, $fn = 16);
            cylinder(d1 = 4.4, d2 = vis_d, h = 1 + 1.2);   // fraisure côté extérieur (z bas)
        }
        // grille du ventilateur : anneaux et rayons
        translate([ventilo_c[0], ventilo_c[1], -1]) linear_extrude(couv + 2) difference() {
            circle(d = 37);
            for (r = [7, 12.5]) difference() { circle(r = r + 1); circle(r = r - 1); }
            for (a = [0 : 60 : 300]) rotate(a) translate([0, -1]) square([20, 2]);
            circle(r = 4);
        }
        for (sx = [-1, 1], sy = [-1, 1]) translate([ventilo_c[0] + sx * ventilo_entraxe / 2, ventilo_c[1] + sy * ventilo_entraxe / 2, -1])
            cylinder(d = ventilo_vis_d, h = couv + 2, $fn = 16);
    }
}

// gabarit de perçage des 2 trous à ajouter sur la demi-plaque : posé sur la plaque, calé par les 2 trous d'origine
// (2 pions Ø 2,2), 2 trous guides Ø 2,6 (foret de 2,5)
module gabarit_percage() {
    ep = 3;
    difference() {
        union() {
            linear_extrude(ep) offset(r = 2) square(plaque);
            for (t = [plaque_trous[0], plaque_trous[1]]) translate([t[0], t[1], -2]) cylinder(d = 2.2, h = 2.01, $fn = 16);
        }
        for (t = [plaque_trous[2], plaque_trous[3]]) translate([t[0], t[1], -1]) cylinder(d = 2.6, h = ep + 2, $fn = 24);
        translate([plaque[0] / 2, plaque[1] / 2, ep - 0.6]) linear_extrude(1) rotate(90) texte("Ø 2,5", 3.5);
    }
}

// ---------------------------------------------------------------- fantômes (vues seulement)
module relais_fantome() translate([-relais8[0] / 2, -relais8[1] / 2, Z(p_relais) - relais8[2]]) {
    color("RoyalBlue") translate([0, 0, relais8[2] - 1.6]) cube([relais8[0], relais8[1], 1.6]);
    color("DodgerBlue") translate([10, 18, 0]) cube([relais8[0] - 20, 19, relais8[2] - 1.6]);     // relais
    color("MediumBlue") translate([10, relais8[1] - 9, 5]) cube([relais8[0] - 20, 8, relais8[2] - 6.6]);   // borniers (bord du haut)
    color("Black") translate([2, 14, relais8[2] - 1.6 - 8.5]) cube([5, 28, 8.5]);                   // broches IN (bord gauche)
}
module pi_fantome() {
    z = Z(pi_p);
    translate([pi_xsd, pi_yc, z]) mirror([1, 0, 0]) mirror([0, 0, 1]) {   // repère de la carte → modèle
        color("green") difference() {
            cube([pi[0], pi[1], 1.5]);
            for (t = trous_pi) translate([t[0], t[1], -1]) cylinder(d = 2.7, h = 4);
        }
        color("silver") for (p = [[9, 13.25, 16], [27, 13.25, 16], [45.75, 16, 13.5]]) translate([pi[0] - 17.4 + 2.5, p[0] - p[1] / 2, 1.5]) cube([17.4, p[1], p[2]]);
        color("black") translate([7, 50, 1.5]) cube([51, 5, 8.5]);
        color("DimGray") translate([7, 49, 10]) cube([51, 7, 14]);                                  // fiches Dupont
        color("silver") translate([11.2 - 4.5, -1, 1.5]) cube([9, 7.5, 3.2]);
        color("DimGray") translate([11.2 - 6, -9, 1.5]) cube([12, 9, 7]);                           // fiche USB-C coudée
    }
}
module alim5_fantome() color("Gainsboro") translate([alim5_x, -alim5[1] / 2, Z(p_platine + platine_ep + alim5_plot) - alim5[2]]) {
    translate([0, 0, alim5[2] - 2]) cube([alim5[0], alim5[1], 2]);
    translate([0, (alim5[1] - 44) / 2, 0]) cube([alim5[0], 44, alim5[2]]);
}
module plaque_fantome() color("Peru") translate([plaque_x, -plaque[1] / 2, Z(p_platine + platine_ep + plaque_col) - 1.6]) {
    cube([plaque[0], plaque[1], 1.6]);
    color("ForestGreen") translate([3, 6, -10]) cube([7, plaque[1] - 12, 10]);   // bornier
}
module ventilo_fantome() color("DimGray") translate([ventilo_c[0] - ventilo[0] / 2, ventilo_c[1] - ventilo[0] / 2, 0]) cube([ventilo[0], ventilo[0], ventilo[1]]);
module gx_fantomes() {
    color("Silver") for (c = gx_centres) translate([c[0], c[1], Z(facade + gx_prof)]) cylinder(r = 6, h = gx_prof);
    color("Silver") translate([xi - gx16_prof, gx16_y, Z(gx16_p)]) rotate([0, 90, 0]) cylinder(r = 8, h = gx16_prof);
}

// ---------------------------------------------------------------- vérifications
p_alim5_haut = p_platine + platine_ep + alim5_plot + alim5[2];
p_pi_haut = pi_p + 1.5 + max(16, 8.5 + 14);          // prises USB ou fiches Dupont du connecteur GPIO
p_plaque_haut = p_platine + platine_ep + plaque_col + 1.6 + 10;
function hors(a, b, r) = norm(a - b) >= r;
// point k à au moins r du rectangle [x0, y0, x1, y1]
function rect_hors(k, q, r) = norm([max(q[0] - k[0], 0, k[0] - q[2]), max(q[1] - k[1], 0, k[1] - q[3])]) >= r;
// façade : embases dans l'intérieur, loin des tubes, des colonnes et des nervures des relais
for (c = gx_centres) {
    assert(abs(c[0]) + gx_r <= xi && abs(c[1]) + gx_r <= yi, "GX-12 contre une paroi");
    assert(abs(c[1]) + collerette_r + 0.6 + taille_numero + 0.5 <= H / 2, "numéro hors de la façade");
    for (k = coins) assert(hors(c, k, gx_r + coin_d / 2 + 0.5), "GX-12 contre un tube des coins");
    for (t = trous_relais8) {
        assert(hors(c, t, gx_r + colonne_relais_d / 2 + 0.3), "GX-12 contre une colonne des relais");
        assert(abs(c[1] - t[1]) >= gx_r + 1.25 || abs(c[0]) + gx_r <= abs(t[0]), "GX-12 contre une nervure");
    }
}
for (i = [0 : len(rangees) - 2]) assert(pas[1] - 2 * collerette_r >= taille_numero + 1, "pas de place pour le numéro");
// GX-16 : sur l'emplacement libre, hors des GX-12, des nervures, de la façade et du module relais
for (c = gx_centres) assert(abs(c[1] - gx16_y) >= gx_r + gx16_r || c[0] + gx_r <= xi - gx16_prof - 1, "GX-16 contre une GX-12");
for (t = trous_relais8) assert(abs(t[1] - gx16_y) >= gx16_r + 1.25 + 0.5, "GX-16 contre une nervure des relais");
assert(gx16_p - gx16_r >= facade + 1 && gx16_p + gx16_r <= p_relais - 2, "GX-16 hors de la couche des connecteurs");
// relais : derrière les soudures, dans l'intérieur, hors des tubes et sous la platine
assert(p_relais >= facade + gx_prof + 5, "module relais sur les soudures des GX-12");
assert(relais8[0] / 2 <= xi && relais8[1] / 2 <= yi - coin_d, "module relais contre une paroi ou un tube");
assert(p_relais + relais8[2] <= p_platine - 2, "relais contre la platine");
assert(p_relais + 1.6 + dupont <= p_platine - 3, "fils Dupont des relais contre la platine");
assert(relais8[1] / 2 <= yi - appui[1] - 2, "module relais contre les appuis de la platine");
// Pi : dans l'intérieur, hors des tubes, fiche USB-C dans la bande du bas, microSD dégagée
assert(pi_xsd - pi[0] - pi_usb_deborde >= -xi + 0.5, "prises USB du Pi dans le flanc gauche");
assert(pi_yc - 9 >= -yi && pi_yc + pi[1] <= yi - coin_d / 2 - 1, "Pi trop haut ou fiche USB-C dans la paroi");
for (k = coins) assert(rect_hors(k, [pi_xsd - pi[0] - pi_usb_deborde, pi_yc, pi_xsd, pi_yc + pi[1]], coin_d / 2 + 0.3), "Pi sur un tube des coins");
for (k = coins) assert(rect_hors(k, [-relais8[0] / 2, -relais8[1] / 2, relais8[0] / 2, relais8[1] / 2], coin_d / 2 + 0.3), "module relais sur un tube des coins");
for (k = coins) assert(rect_hors(k, [plaque_x, -plaque[1] / 2, plaque_x + plaque[0], plaque[1] / 2], coin_d / 2 + 0.3), "demi-plaque sur un tube des coins");
assert(alim5_x - pi_xsd >= 6, "microSD inaccessible");
// convertisseur et plaque : dans la largeur, hors des tubes et des vis de la platine
assert(plaque_x + plaque[0] <= xi - 1, "demi-plaque contre le flanc droit");
for (t = plaque_trous, k = coins) assert(hors([plaque_x + t[0], -plaque[1] / 2 + t[1]], k, 4 + coin_d / 2 + 0.3), "colonne de la plaque contre un tube");
assert(alim5[1] / 2 <= yi - appui[1] - jeu, "convertisseur sur les vis de la platine");
// ventilateur du couvercle : au-dessus du convertisseur et de la plaque, loin du Pi et des tubes
assert(D - ventilo[1] >= p_alim5_haut + 0.5 && D - ventilo[1] >= p_plaque_haut + 0.5, "ventilateur sur le convertisseur ou la plaque");
assert(ventilo_c[0] - ventilo[0] / 2 >= pi_xsd + 3, "ventilateur au-dessus du Pi");
assert(D >= p_pi_haut + 4, "fils Dupont du Pi contre le couvercle");
for (k = coins) assert(abs(k[0] - ventilo_c[0]) >= ventilo[0] / 2 + coin_d / 2 || abs(k[1] - ventilo_c[1]) >= ventilo[0] / 2 + coin_d / 2, "ventilateur contre un tube");
// fentes d'air : derrière les nervures, devant la platine (hors des appuis : boucle des fentes du dessus)
assert(min(fentes_p) - 1.25 >= p_relais + 1 && max(fentes_p) + 1.25 <= p_platine - 1, "fentes hors de la couche des relais");
// plateau 180 × 180 × 180
assert(W <= 180 && H <= 180 && D <= 180, "plus grand que le plateau");
echo(str("Boîtier v2 : ", W, " × ", H, " × ", D + couv, " mm couvercle compris, ", round(W * H * (D + couv) / 1e4) / 100, " L"));

// ---------------------------------------------------------------- sortie
module interieur() {
    relais_fantome();
    pi_fantome();
    alim5_fantome();
    plaque_fantome();
    gx_fantomes();
}
module pose() rotate([90, 0, 0]) children();   // boîtier posé : façade vers −y, dessus vers +z

if (piece == "boitier") translate([0, 0, D]) rotate([180, 0, 0]) boitier();          // façade sur le plateau
else if (piece == "couvercle") rotate([180, 0, 0]) couvercle();                       // face extérieure en haut
else if (piece == "platine") translate([0, 0, Z(p_platine)]) rotate([180, 0, 0]) platine();   // face avant sur le plateau, plots en haut
else if (piece == "gabarit_percage") translate([0, 0, 3]) rotate([180, 0, 0]) gabarit_percage();   // pions en haut
else if (piece == "plan_facade") difference() { translate([-W / 2, -H / 2]) square([W, H]); facade_trous(); facade_numeros(); }
else if (piece == "tout_couvercle") pose() {
    color("#1E1E1E") boitier();
    color("#C81E1E") couvercle();
    color("#C81E1E") platine();
    ventilo_fantome();
    interieur();
}
else pose() {
    color("#1E1E1E") boitier();
    color("#C81E1E") platine();
    interieur();
}

// pour ensemble.scad
function v2_dimensions() = [W, H, D];
