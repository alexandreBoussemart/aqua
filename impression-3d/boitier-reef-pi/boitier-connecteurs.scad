// Boîtier AQUA à imprimer en 3D : façade aux 16 connecteurs aviation GX-12 (nom au-dessus de chaque trou, nombre
// de broches en dessous, numéro 1 à 16 à gauche, le même que sur le câble et sur la page), couvercle vissé, support de
// la carte d'extension GPIO en T, convertisseur 12 V → 5 V vissé à l'intérieur sur le flanc gauche, boîtier du
// Raspberry Pi (boitier-pi.scad) vissé debout contre la paroi arrière, dehors (plus de plaque de montage) ; fixé au
// meuble par 4 vis à bois Ø 4 fraisées dans le fond (posées avant les connecteurs et le convertisseur).
// Même liste de connecteurs que la page Câblage › Connecteurs (src/Domain/Connectors.php).
//
// Rendu des STL : make impression-3d  (OpenSCAD dans Docker) → impression-3d/boitier-reef-pi/stl/
// Une pièce à la fois : piece = "boitier" | "couvercle" | "support_gpio" ; "tout" = vue d'ensemble (Pi compris ;
// ensemble en couleurs : ensemble.scad) ;
// "plan_facade" / "plan_arriere" / "plan_couvercle" = plans 2D (SVG, DXF).

use <decor.scad>
use <boitier-pi.scad>   // pi_base(), pi_couvercle(), pi_oreilles()… (montage du Pi contre la paroi arrière)

piece = "tout";

/* [Boîtier] */
profondeur = 120;
facade = 2;             // épaisseur de la façade (connecteurs)
paroi = 3.5;            // côtés et arrière
fond = 3.5;
couvercle = 3.5;
vis_d = 2.4;            // passage des vis de 2 mm
avant_trou = 1.7;       // avant-trou d'une vis de 2 mm autotaraudeuse dans le plastique

/* [Fixation sur le meuble] */
// vis à bois Ø 4 fraisées côté intérieur : hors des GX-12, du convertisseur, des prises arrière, du support et des plots
vis_fond = [[14, 30], [40, 100], [161, 36], [161, 106]];
vis_fond_d = 4.2;
vis_fond_tete = 8;

/* [Façade : trous GX-12] */
largeur = 175;          // façade (plateau 180 × 180)
marge_v = 3.5;          // bords haut / bas
pas_x = 38;             // entraxe horizontal (écrou, clé et nom)
pas_y = 27.5;             // entraxe vertical
diametre_trou = 12.2;   // filetage M12 + jeu
degage = 9;             // rayon libre autour du trou (collerette de l'embase)

/* [Textes] */
relief = 0.6;           // textes en relief (négatif = gravés)
taille_nom = 3.2;
taille_broches = 2.0;
taille_numero = 6;      // numéro du connecteur, à gauche du trou (à reporter sur le câble)
serrage = 0.78;         // police resserrée (largeur des lettres)
police = "DejaVu Sans:style=Bold";

/* [Décor des flancs (decor.scad)] */
decor = true;           // poissons et coraux de l'appli gravés sur les côtés (en creux : rien en saillie, sans support)
decor_gravure = 1;      // profondeur en mm (paroi de 3,5 ; détails laissés en surface)

/* [Couvercle : gravure] */
titre = "Reef-pi";
nom = "Alex";
taille_titre = 13;
taille_nom_couvercle = 7;
poisson_l = 72;         // longueur du poisson-clown (mm)
gravure = 0.8;          // profondeur (face du dessus ; changement de filament à couvercle - gravure pour un fond gravé d'une autre couleur)

/* [Arrière : passages] */
// (u = distance depuis le bord gauche vu de derrière)
nappe = [68, 16];       // fente de la nappe 40 fils : la fiche IDC femelle (≈ 56 × 9, 13 avec le serre-câble) passe à plat
                        // ou de chant, avec du jeu
nappe_u = largeur / 2;  // au droit du connecteur de la carte en T (support_x) et du connecteur GPIO du Pi
nappe_z = 17.5;         // sous le boîtier du Pi : la nappe sort du couvercle du Pi, fait demi-tour dessous et entre ici ;
                        // dedans elle remonte entre la paroi et la carte en T
// prises en colonne côté gauche vu de derrière : [texte, Ø du trou, hauteur de l'axe] ; embases jack DC 5,5 × 2,1
// (IN : type DC-022, trou de 11 ; OUT : à visser, filetage 12 mm, collerette Ø 20 dehors, corps 18 mm dedans)
prises = [["IN 12 V", 11, 22], ["OUT 12 V", 12.2, 57], ["OUT 5 V", 12.2, 92]];
prises_u = 155;
collerette = 20;

/* [Raspberry Pi (boitier-pi.scad) debout contre la paroi arrière, dehors] */
// fond du boîtier du Pi contre la paroi, ventilateur vers l'extérieur, connecteur GPIO en bas, USB-C en haut,
// USB / Ethernet vers la droite vu de derrière (côté gauche vu de face), microSD vers la gauche
pi_x = largeur / 2 - 32.5;   // X du bord microSD de la carte : connecteur GPIO (x = 32,5 sur la carte) au droit de la fente
pi_haut = 90.5;              // hauteur du bord USB-C de la carte
pi_plot = 5;                 // plots intérieurs des 4 vis des oreilles (M2 × 20 : oreilles 12 + paroi 3,5 + 4,5 dans le plot)
pi_plot_d = 7;

/* [Convertisseur 12 V → 5 V 5 A (Greluma, 58,3 × 25 × 20,5, 2 trous Ø 4 à 51 mm)] */
// vissé à l'intérieur du flanc gauche (pattes contre 2 plots, en long suivant la profondeur), sous des fentes d'aération
alim5_dim = [44, 25, 20.5];    // corps (long, large, haut)
alim5_long = 58.3;             // pattes comprises
alim5_entraxe = 51;            // mesuré 50 : rattrapé par le jeu des trous Ø 4
alim5_y = 67;                  // centre (profondeur)
alim5_z = 70;                  // centre (hauteur)
alim5_plot = 4;                // plots Ø 8 (vis M2 × 6 + rondelle : 2 de patte, 4 dans le plot)
fentes_alim = [for (i = [0 : 7]) 50 + i * 5];   // y des fentes verticales d'aération du flanc gauche
fentes_alim_z = [60, 80];

/* [Carte GPIO en T (« GPIO Extension Board », mesurée sur photo quadrillée, échelle prise sur le pas de 2,54 des broches)] */
longueur_carte = 72;    // du bord arrière (connecteur de nappe) au bout du pied
largeur_barre = 60;     // largeur de la barre du T
profondeur_barre = 13.7;   // bord arrière → bord avant de la barre
largeur_pied = 20.5;
connecteur_p = 9;       // connecteur gris (et ses soudures dessous) depuis le bord arrière : rien dessous
entraxe_trous = 14.4;   // les 2 seuls trous, au bout du pied
trous_bord = 2.8;       // bout du pied → centre des trous
entretoise_d = 7;       // entretoises des 2 vis
trou_vis_carte = 2;     // trou des vis dans les entretoises (demande de l'utilisateur : Ø 2)
entretoise = 25;        // hauteur sous la carte : broches mâles + fiches Dupont femelles
recul_carte = 6;        // paroi arrière → bord arrière de la carte

// 4 rangées de 4 (plateau 180 × 180) : 1 = appareils 12 V commutés · 2 = nourrisseur, détecteur 12 V, rallonges (5 V) ·
// 3 = sondes de température et I²C (3,3 V), niveau osmolateur · 4 = contacts secs. Paires GX-12 standard partout
// (embase mâle). Numéro gravé = rang dans cette liste (1 à 4 en haut) = ordre de Connectors::CONNECTORS (testé).
rangees = [
    [["POMPE OSMO", 2], ["ÉCL. REFUGE", 2], ["FILTRE", 4], ["DOSEUSES", 4]],
    [["NOURRISSEUR", 2], ["FUITE", 4], ["RALLONGE 1", 7], ["RALLONGE 2", 4]],
    [["T° EAU", 3], ["T° AIR", 3], ["pH ORP SAL", 4], ["NIVEAU OSMO", 3]],
    [["CUVE OSMO", 2], ["BAILLING", 4], ["ÉCUMEUR", 2], ["REFUGE HAUT", 2]],
];

$fn = 64;
colonnes = max([for (r = rangees) len(r)]);
marge = (largeur - colonnes * pas_x) / 2;         // bords gauche / droit : 11,5 mm
hauteur = len(rangees) * pas_y + 2 * marge_v;     // corps sans le couvercle : 117 mm

// ---------------------------------------------------------------- façade (2D : x vers la droite, y vers le haut)
function centre(i, j) = [
    marge + (colonnes - len(rangees[i])) * pas_x / 2 + (j + 0.5) * pas_x,
    hauteur - marge_v - (i + 0.5) * pas_y
];

// trou rond terminé en goutte tronquée : imprimable debout sans support, caché par la collerette
module trou_goutte(d) {
    r = d / 2;
    hull() {
        circle(r = r);
        translate([0, r + 1]) square([max(0.1, 2 * (r * sqrt(2) - r - 1)), 0.01], center = true);
    }
}

module texte(t, taille, v) {
    scale([serrage, 1]) text(t, size = taille, font = police, halign = "center", valign = v);
}

module facade_trous() {
    for (i = [0 : len(rangees) - 1], j = [0 : len(rangees[i]) - 1]) translate(centre(i, j)) trou_goutte(diametre_trou);
}

module facade_textes() {
    for (i = [0 : len(rangees) - 1], j = [0 : len(rangees[i]) - 1]) {
        c = centre(i, j);
        translate([c[0], c[1] + degage + 0.6]) texte(rangees[i][j][0], taille_nom, "bottom");
        translate([c[0], c[1] - degage - 0.6]) texte(str(rangees[i][j][1], " broches"), taille_broches, "top");
        numero = i * colonnes + j + 1;
        translate([c[0] - degage - 0.8, c[1]]) scale([serrage, 1])
            text(str(numero), size = taille_numero, font = police, halign = "right", valign = "center");
    }
}

// 2D de la façade → face avant du boîtier (y = 0), lisible de face ; extrusion vers l'extérieur (−y)
module sur_facade(e) { rotate([90, 0, 0]) linear_extrude(e) children(); }
// 2D de l'arrière (u de gauche à droite vu de derrière) → face arrière ; extrusion vers l'extérieur (+y)
module sur_arriere(e) { translate([largeur, profondeur, 0]) rotate([90, 0, 180]) linear_extrude(e) children(); }

module arriere_trous() {
    translate([nappe_u, nappe_z]) square(nappe, center = true);
    for (p = prises) translate([prises_u, p[2]]) trou_goutte(p[1]);
}

// textes hors de l'empreinte du boîtier du Pi (posé à plat contre la paroi) : étiquette de la nappe sous la fente
module arriere_textes() {
    translate([nappe_u, nappe_z - nappe[1] / 2 - 1.5]) texte("NAPPE GPIO (Pi)", taille_nom, "top");
    for (p = prises) translate([prises_u, p[2] + collerette / 2 + 1.5]) texte(p[0], taille_nom, "bottom");
}

// ---------------------------------------------------------------- couvercle (2D, vu de dessus, façade en bas)
// poisson-clown de l'appli (svg/ : formes extraites de public/build/img/clownfish.svg) ; zones gravées = corps et
// nageoires ; bandes, cercle de l'œil et contour de la pectorale restent à la surface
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

module logo() {
    translate([largeur / 2, profondeur * 0.64]) poisson();
    translate([largeur / 2, profondeur * 0.2]) text(titre, size = taille_titre, font = police, halign = "center", valign = "baseline");
    translate([largeur / 2, profondeur * 0.2 - 6]) text(nom, size = taille_nom_couvercle, font = police, halign = "center", valign = "top");
}

// ---------------------------------------------------------------- positions
coins = [
    [paroi + 3, facade + 3], [largeur - paroi - 3, facade + 3],
    [paroi + 3, profondeur - paroi - 3], [largeur - paroi - 3, profondeur - paroi - 3],
];

// carte GPIO (repère du support : x centré, y = 0 au bord arrière de la carte, vers l'avant)
trous_carte = [for (sx = [-1, 1]) [sx * entraxe_trous / 2, longueur_carte - trous_bord]];
// appuis sous les bouts de la barre, devant le connecteur gris (bande de 4,7 mm entre le connecteur et le bord avant)
appuis_carte = [for (sx = [-1, 1]) [sx * (largeur_barre / 2 - 3), (connecteur_p + 0.5 + profondeur_barre) / 2]];
support_l = largeur_barre + 6;
support_p = longueur_carte + 2;
// vis du support dans le fond : sur les bords, hors de l'ajourage central
vis_support = [for (sx = [-1, 1], y = [support_p * 0.42, support_p - 7]) [sx * (support_l / 2 - 5), y]];
// support tourné de 180° : barre (nappe) vers l'arrière du boîtier
support_x = largeur / 2;
support_y = profondeur - paroi - recul_carte;
function dans_boitier(p) = [support_x - p[0], support_y - p[1]];

// Pi : repère de sa carte (x bord microSD, y bord USB-C, z fond du boîtier du Pi) → boîtier (X, Y, Z) =
// (pi_x + x, profondeur + z, pi_haut − y) ; déterminant +1 (pas de miroir)
function sur_pi(p) = [pi_x + p[0], profondeur + (len(p) > 2 ? p[2] : 0), pi_haut - p[1]];
module pose_pi() multmatrix([[1, 0, 0, pi_x], [0, 0, 1, profondeur], [0, -1, 0, pi_haut], [0, 0, 0, 1]]) children();
pi_e = pi_exterieur();   // [x0, y0, long, large, haut] dans le repère de la carte
pi_X = [min(pi_x + pi_e[0], min([for (o = pi_oreilles()) pi_x + o[0] - 4])),
        max(pi_x + pi_e[0] + pi_e[2], max([for (o = pi_oreilles()) pi_x + o[0] + 4]))];
pi_Z = [min(pi_haut - pi_e[1] - pi_e[3], min([for (o = pi_oreilles()) pi_haut - o[1] - 4])),
        max(pi_haut - pi_e[1], max([for (o = pi_oreilles()) pi_haut - o[1] + 4]))];
alim5_trous = [for (s = [-1, 1]) [alim5_y + s * alim5_entraxe / 2, alim5_z]];   // (y, z) sur le flanc gauche

// goutte pointe en bas (plan x-z), extrudée de y0 vers l'avant (−y) sur e : plots horizontaux sans support
module goutte_arriere(d, x, z, y0, e) translate([x, y0, z]) rotate([90, 0, 0]) linear_extrude(e) hull() {
    circle(d = d);
    translate([0, -d / 2 * sqrt(2)]) circle(d = 0.01);
}
// idem sur le flanc gauche, extrudée de x0 vers l'intérieur (+x)
module goutte_gauche(d, y, z, x0, e) translate([x0, y, z]) rotate([90, 0, 90]) linear_extrude(e) hull() {
    circle(d = d);
    translate([0, -d / 2 * sqrt(2)]) circle(d = 0.01);
}

// ---------------------------------------------------------------- pièces
// flanc gauche : u de l'arrière vers la façade ; flanc droit : u de la façade vers l'arrière (v = hauteur)
module decor_flancs() {
    translate([0, profondeur, 0]) rotate([0, 0, -90]) rotate([90, 0, 0]) gravure_decor(decor_gravure) { scene_gauche(0); scene_gauche(1); }
    translate([largeur, 0, 0]) rotate([0, 0, 90]) rotate([90, 0, 0]) gravure_decor(decor_gravure) { scene_droite(0); scene_droite(1); }
}

module boitier() {
    difference() {
        union() {
            difference() {
                cube([largeur, profondeur, hauteur]);
                translate([paroi, facade, fond]) cube([largeur - 2 * paroi, profondeur - facade - paroi, hauteur]);
            }
            for (c = coins) translate([c[0], c[1], 0]) cylinder(d = 7, h = hauteur);
            for (p = vis_support) let(q = dans_boitier(p)) translate([q[0], q[1], 0]) cylinder(d = 6.5, h = fond + 4);
            // plots des 4 vis du boîtier du Pi, sur la face intérieure de la paroi arrière
            for (o = pi_oreilles()) let(q = sur_pi(o)) goutte_arriere(pi_plot_d, q[0], q[2], profondeur - paroi + 0.01, pi_plot);
            // plots du convertisseur, sur la face intérieure du flanc gauche
            for (t = alim5_trous) goutte_gauche(8, t[0], t[1], paroi - 0.01, alim5_plot);
            if (relief > 0) {
                sur_facade(relief) facade_textes();
                sur_arriere(relief) arriere_textes();
            }
        }
        if (decor) decor_flancs();
        translate([0, facade + 1, 0]) sur_facade(facade + 2) facade_trous();
        translate([0, -paroi - 1, 0]) sur_arriere(paroi + 2) arriere_trous();
        if (relief < 0) {
            translate([0, -relief, 0]) sur_facade(-relief + 0.01) facade_textes();
            translate([0, relief, 0]) sur_arriere(-relief + 0.01) arriere_textes();
        }
        for (c = coins) translate([c[0], c[1], hauteur - 12]) cylinder(d = avant_trou, h = 13);
        for (p = vis_support) let(q = dans_boitier(p)) translate([q[0], q[1], 1.2]) cylinder(d = avant_trou, h = fond + 4);
        for (v = vis_fond) translate([v[0], v[1], -1]) {
            cylinder(d = vis_fond_d, h = fond + 2);
            fr = (vis_fond_tete - vis_fond_d) / 2;
            translate([0, 0, fond + 1 - fr]) cylinder(d1 = vis_fond_d, d2 = vis_fond_tete, h = fr + 0.01);   // fraisure côté intérieur
        }
        // vis des oreilles du Pi : avant-trous à travers la paroi et les plots
        for (o = pi_oreilles()) let(q = sur_pi(o)) translate([q[0], profondeur + 1, q[2]]) rotate([90, 0, 0])
            cylinder(d = avant_trou, h = paroi + pi_plot + 2);
        // convertisseur : avant-trous (1 mm dans la paroi, rien ne débouche sur le décor) et fentes d'aération verticales
        for (t = alim5_trous) translate([paroi - 1, t[0], t[1]]) rotate([0, 90, 0]) cylinder(d = avant_trou, h = alim5_plot + 1.5);
        for (y = fentes_alim) hull() for (z = fentes_alim_z) translate([-1, y, z]) rotate([0, 90, 0]) cylinder(d = 2.5, h = paroi + 2);
    }
}

module couvercle_piece() {
    // plaque simple sans rebord (vissée aux 4 coins), imprimée face gravée vers le haut, dans le sens du montage
    difference() {
        cube([largeur, profondeur, couvercle]);
        // gravure sur la face extérieure (dessus)
        translate([0, 0, couvercle - gravure]) linear_extrude(gravure + 0.01) logo();
        for (c = coins) translate([c[0], c[1], -1]) {
            cylinder(d = vis_d, h = couvercle + 2);
            translate([0, 0, 1 + couvercle - 1.2]) cylinder(d1 = vis_d, d2 = 4.4, h = 1.21);   // fraisure (tête fraisée, dessus)
        }
    }
}

module support_gpio() {
    ep = 3;
    difference() {
        union() {
            translate([-support_l / 2, 0, 0]) linear_extrude(ep) offset(r = 3) offset(delta = -3) square([support_l, support_p]);
            for (t = trous_carte) translate([t[0], t[1], 0]) {
                cylinder(d = entretoise_d, h = ep + entretoise);
                cylinder(d1 = entretoise_d + 4, d2 = entretoise_d, h = ep + 3);
            }
            // appuis sous les bouts de la barre (sans vis), d'un seul morceau : reprennent l'effort quand on enfiche
            // la nappe. Devant le connecteur gris (ni ses soudures ni ses débords) ; petit rebord de centrage devant le
            // bord avant de la barre, plus bas que le dessus de la carte
            for (a = appuis_carte) translate([a[0], 0, 0]) rotate([90, 0, 90]) translate([0, 0, -2.75])
                linear_extrude(5.5) polygon([
                    [connecteur_p + 0.5 - 2, 0], [profondeur_barre + 2.6, 0], [profondeur_barre + 2.6, ep + entretoise + 1.2],
                    [profondeur_barre + 0.6, ep + entretoise + 1.2], [profondeur_barre + 0.6, ep + entretoise],
                    [connecteur_p + 0.5, ep + entretoise], [connecteur_p + 0.5, ep + 3]]);
        }
        for (t = trous_carte) translate([t[0], t[1], ep + entretoise - 10]) cylinder(d = trou_vis_carte, h = 11);
        for (v = vis_support) translate([v[0], v[1], -1]) cylinder(d = vis_d, h = ep + 2);
        // ajourage central (matière, passage des fils)
        translate([0, support_p / 2 - 1, -1]) linear_extrude(ep + 2) offset(r = 3) square([support_l - 30, support_p - 34], center = true);
    }
}

// convertisseur schématique (vue d'ensemble seulement) : pattes contre les plots, corps vers l'intérieur
module alim5_fantome() {
    color("Gainsboro") translate([paroi + alim5_plot, alim5_y, alim5_z]) {
        translate([0, -alim5_long / 2, -alim5_dim[1] / 2]) cube([2, alim5_long, alim5_dim[1]]);
        translate([0, -alim5_dim[0] / 2, -alim5_dim[1] / 2]) cube([alim5_dim[2], alim5_dim[0], alim5_dim[1]]);
    }
}

// carte en T schématique (vue d'ensemble seulement)
module carte_fantome() {
    color("red", 0.8) linear_extrude(1.6) {
        translate([-largeur_barre / 2, 0]) square([largeur_barre, profondeur_barre]);
        translate([-largeur_pied / 2, 0]) square([largeur_pied, longueur_carte]);
    }
}

assert(largeur_barre / 2 - 3 + 2.75 <= largeur_barre / 2, "appui hors de la barre");
assert(entraxe_trous / 2 + entretoise_d / 2 <= largeur_pied / 2 + 1, "entretoise trop large pour le pied");

// la nappe va droit du connecteur de la carte à la fente, et du connecteur GPIO du Pi à la fente : la fente couvre
// la largeur de la nappe (51 mm) au droit des deux connecteurs, à 3 mm près
assert(abs((largeur - nappe_u) - support_x) + 51 / 2 <= nappe[0] / 2 + 3, "fente de la nappe décalée du connecteur de la carte");
assert(abs(sur_pi(pi_connecteur_gpio())[0] - (largeur - nappe_u)) + 51 / 2 <= nappe[0] / 2 + 3, "connecteur GPIO du Pi pas au droit de la fente");
assert(nappe_u + nappe[0] / 2 < prises_u - collerette / 2 - 3, "fente de la nappe sur une prise");
// le boîtier du Pi (oreilles comprises) tient sur la paroi arrière, au-dessus de la fente, à côté des prises
assert(pi_X[0] >= 0 && pi_X[1] <= largeur && pi_Z[0] >= 0 && pi_Z[1] <= hauteur, "boîtier du Pi hors de la paroi arrière");
assert(pi_haut - pi_e[1] - pi_e[3] >= nappe_z + nappe[1] / 2 + 3, "boîtier du Pi sur la fente de la nappe");
assert(pi_X[0] >= largeur - prises_u + collerette / 2 + 3, "boîtier du Pi sur les prises");
for (o = pi_oreilles()) let(q = sur_pi(o)) assert(abs(q[0] - (largeur - nappe_u)) >= nappe[0] / 2 + 4 + 1 || q[2] - 4 >= nappe_z + nappe[1] / 2 + 1, "oreille du Pi sur la fente");
// convertisseur : entre les GX-12 (≈ 35 mm de profondeur derrière la façade) et les prises arrière (corps de 18 mm)
assert(alim5_y - alim5_long / 2 >= facade + 33 && alim5_y + alim5_long / 2 <= profondeur - paroi - 18 - 1.5, "convertisseur sur les GX-12 ou les prises");
assert(min(fentes_alim) - 1.25 > alim5_trous[0][0] + 4 + 1 && max(fentes_alim) + 1.25 < alim5_trous[1][0] - 4 - 1, "fente d'aération sur un plot");
assert(abs(sur_pi(pi_connecteur_gpio())[0] - support_x) < 0.01, "connecteur GPIO du Pi décalé du support");

// ---------------------------------------------------------------- sortie
if (piece == "boitier") boitier();
else if (piece == "couvercle") couvercle_piece();
else if (piece == "support_gpio") support_gpio();
else if (piece == "plan_facade") difference() { square([largeur, hauteur]); facade_trous(); facade_textes(); }   // 2D : vérification, découpe laser
else if (piece == "plan_arriere") difference() { square([largeur, hauteur]); arriere_trous(); arriere_textes(); }
else if (piece == "plan_couvercle") difference() { square([largeur, profondeur]); logo(); }
else {
    color("SteelBlue") boitier();
    translate([support_x, support_y, fond + 4]) rotate([0, 0, 180]) {
        color("Gold") support_gpio();
        translate([0, 0, 3 + entretoise]) carte_fantome();
    }
    color("LightSteelBlue", 0.6) translate([0, 0, hauteur + 40]) couvercle_piece();
    alim5_fantome();
    pose_pi() { color("DarkSlateGray") pi_base(); color("IndianRed") pi_couvercle(); pi_ventilo(); }
}

// ---------------------------------------------------------------- pour ensemble.scad (use <boitier-connecteurs.scad>)
function connecteurs_dimensions() = [largeur, profondeur, hauteur];
// position du support de la carte GPIO dans le boîtier (tourné de 180°)
function connecteurs_support() = [support_x, support_y, fond + 4];
