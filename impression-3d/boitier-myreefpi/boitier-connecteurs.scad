// Boîtier MyReefPi à imprimer en 3D : façade aux 16 connecteurs aviation GX-12 resserrés (nom au-dessus de chaque trou,
// numéro 1 à 16 à gauche, le même que sur le câble et sur la page ; nombre de broches sur la fiche de soudure et la
// page Câblage › Connecteurs), couvercle vissé, support de
// la carte d'extension GPIO en T dans le fond, convertisseur 12 V → 5 V vissé sur le flanc gauche (fentes d'entrée
// d'air), ventilateur 40 mm 12 V en extraction sur le flanc droit ; au-dessus, une étagère amovible (posée sur des
// appuis des flancs, calée par le couvercle) porte le module 8 relais (dans la longueur, contre le fond) et, à côté, le
// **Raspberry Pi 4 nu**, vissé en dernier sur ses plots (rien au-dessus : microSD, nappe et USB-C accessibles
// couvercle ouvert) ; une seule prise au dos (IN 12 V) ; fixé au meuble par 4 vis à bois Ø 4
// fraisées dans le fond (posées avant les connecteurs et le convertisseur).
// Même liste de connecteurs que la page Câblage › Connecteurs (src/Domain/Connectors.php).
//
// Rendu des STL : make impression-3d  (OpenSCAD dans Docker) → impression-3d/boitier-myreefpi/stl/
// Une pièce à la fois : piece = "boitier" | "couvercle" | "support_gpio" | "etagere_relais" ; "tout" = vue d'ensemble (Pi, convertisseur
// et ventilateur schématiques ; ensemble en couleurs : ensemble.scad) ;
// "plan_facade" / "plan_arriere" / "plan_couvercle" = plans 2D (SVG, DXF).

use <decor.scad>

piece = "tout";

/* [Boîtier] */
profondeur = 164;       // GX-12 (gx_prof) + fils des borniers + 2 cartes relais l'une derrière l'autre + paroi
facade = 3;             // épaisseur de la façade (connecteurs ; filetage des GX-12)
paroi = 3.5;            // côtés et arrière
fond = 3.5;
couvercle = 3.5;
vis_d = 2.4;            // passage des vis de 2 mm
avant_trou = 1.7;       // avant-trou d'une vis de 2 mm autotaraudeuse dans le plastique

/* [Fixation sur le meuble] */
// vis à bois Ø 4 fraisées côté intérieur : hors des GX-12, du convertisseur, de la prise arrière, du support et du ventilateur
vis_fond = [[14, 28], [46, 150], [150, 40], [150, 150]];   // B à 46 : hors de l'embase GX-16 au dos
vis_fond_d = 4.2;
vis_fond_tete = 8;

/* [Façade : trous GX-12] */
largeur = 164;          // façade (GX-12 centrés) ; intérieur : une carte relais + la nappe + le Pi + son USB-C côte à côte
marge_v = 3.5;          // bords haut / bas
pas_x = 32;             // entraxe horizontal (16 mm entre 2 fiches pour les doigts, nom en police resserrée)
pas_y = 24;             // entraxe vertical (nom au-dessus, plus de « N broches » dessous)
gx_prof = 28;           // profondeur occupée par une embase GX-12 et ses soudures derrière la façade
diametre_trou = 12.2;   // filetage M12 + jeu
degage = 9;             // rayon libre autour du trou (collerette de l'embase)

/* [Textes] */
relief = 0.6;           // textes en relief (négatif = gravés)
taille_nom = 3.2;
taille_numero = 6;      // numéro du connecteur, à gauche du trou (à reporter sur le câble)
serrage = 0.78;         // police resserrée (largeur des lettres)
police = "DejaVu Sans:style=Bold";

/* [Décor des flancs (decor.scad)] */
decor = true;           // poissons et coraux de l'appli gravés sur les côtés (en creux : rien en saillie, sans support)
decor_gravure = 1;      // profondeur en mm (paroi de 3,5 ; détails laissés en surface)
decor_echelle = 1.05;   // scènes de 120 × 89,5, centrées sur les flancs

/* [Couvercle : gravure] */
titre = "MyReefPi";
nom = "Alex";
taille_titre = 13;
taille_nom_couvercle = 7;
poisson_l = 72;         // longueur du poisson-clown (mm)
gravure = 0.8;          // profondeur (face du dessus ; changement de filament à couvercle - gravure pour un fond gravé d'une autre couleur)

/* [Arrière : prise d'alimentation] */
// (u = distance depuis le bord gauche vu de derrière) ; embase GX-16 2 broches (≈ 10 A ; filetage M16, trou de 16,2) :
// seule embase 2 broches du boîtier, la fiche du 12 V ne peut entrer dans aucun connecteur de la façade (4 ou 7 broches)
prise_in = ["IN 12 V", 16.2, largeur - 25, 22];   // texte, Ø du trou, u, hauteur de l'axe
collerette = 22;                      // dégagement autour (écrou de 19 sur plats, collerette)

/* [Raspberry Pi 4 nu, sur l'étagère à côté des relais, posé en dernier] */
// composants vers le haut, en long (85 mm suivant la profondeur) ; connecteur GPIO vers les relais (la nappe descend
// par une fente de l'étagère jusqu'à la carte en T), USB-C vers le flanc droit (câble coudé qui descend par une fente),
// microSD vers la façade, USB / Ethernet vers l'arrière (inutilisés, Wi-Fi) ; vissé sur 4 plots (vis de 2 mm autotaraudeuses)
pi = [85, 56];
trous_pi = [[3.5, 3.5], [61.5, 3.5], [3.5, 52.5], [61.5, 52.5]];   // plan officiel (repère : x bord microSD, y bord USB-C)
pi_y0 = 70;             // bord microSD (y)
usb_c_jeu = 9;          // bord USB-C du Pi → flanc droit : fiche coudée
nappe_jeu = 8.5;        // carte relais → bord GPIO du Pi : fente de la nappe (fiche IDC 40 broches)
entretoise_pi = 4;      // sous le Pi : soudures, support de microSD
coin_d = 10;            // tubes des vis du couvercle, dans les coins
plot_support_d = 9;     // plots du fond sous les vis du support GPIO
alim5_plot_d = 10;      // plots du convertisseur

/* [Ventilateur 40 × 40 × 10 mm 12 V, flanc droit, extraction] */
ventilo = 40;
ventilo_entraxe = 32;
ventilo_centre = [110, 52];    // (y, z) sur le flanc droit, sous l'étagère et le Pi
ventilo_vis_d = 3.4;           // vis fournies avec le ventilateur, passées de l'extérieur

/* [Convertisseur 12 V → 5 V 5 A (Greluma, 58,3 × 25 × 20,5, 2 trous Ø 4 à 51 mm)] */
// vissé à l'intérieur du flanc gauche (pattes contre 2 plots, en long suivant la profondeur), sous des fentes d'aération
alim5_dim = [44, 25, 20.5];    // corps (long, large, haut)
alim5_long = 58.3;             // pattes comprises
alim5_entraxe = 51;            // mesuré 50 : rattrapé par le jeu des trous Ø 4
alim5_y = 67;                  // centre (profondeur)
alim5_z = 58;                  // centre (hauteur) : sous l'étagère des relais
alim5_plot = 4;                // plots (Ø alim5_plot_d) (vis M2 × 6 + rondelle : 2 de patte, 4 dans le plot)
fentes_alim = [for (i = [0 : 7]) 50 + i * 5];   // y des fentes verticales d'entrée d'air du flanc gauche (air aspiré par
                                                // le ventilateur : convertisseur puis Pi puis flanc droit)
fentes_alim_z = [48, 68];
fentes_pi = [for (i = [0 : 10]) 85 + i * 5];   // y des fentes du flanc droit au niveau du Pi (entrée d'air : descend
fentes_pi_z = [83, 96];                         // par l'ajourage de l'étagère sous le Pi jusqu'au ventilateur)

/* [Module 8 relais de l'utilisateur (« 8 Relay Module » HW-281, relais FL-3FF-S-Z 12 V, 138 × 56), sur l'étagère amovible] */
// étagère (plaque ajourée à la forme de l'intérieur) posée sur 2 appuis des flancs (dessous à 45°), calée par
// 4 butées qui touchent le couvercle fermé : pas de loquet, elle se sort par le haut avec les relais et le Pi.
// Carte dans la longueur (suivant la profondeur), relais vers le haut, contre le fond (entre les 2 arcs des tubes des
// coins arrière, demande de l'utilisateur), vissée sur 4 plots (vis de 2 mm autotaraudeuses) ; borniers K1-K8 vers le
// flanc gauche (fils par une fente le long du flanc), K1 côté façade ; broches GND IN1-IN8 VCC et JD-VCC côté Pi
// (fils par une fente à droite de la carte). 138 mm > 129 de profondeur d'étagère : la carte dépasse de 9 mm devant
// l'étagère (languette sous ses 2 plots avant), au-dessus de l'arrière des 2 GX-12 du haut à gauche (POMPE OSMO,
// ÉCL. REFUGE) : ils doivent tenir en gx_arriere_max derrière la façade, soudures et fils compris (au lieu de gx_prof).
relais8 = [56, 138, 17];       // carte : largeur (x, borniers sur le bord gauche), longueur (y), hauteur relais + carte
trous_relais8 = [[2.5, 3], [53.5, 3], [2.5, 135], [53.5, 135]];   // Ø 3,1 aux coins, entraxe 51 × 132 (mesuré par l'utilisateur)
relais8_x = 12;                // bord gauche (x) : tube du coin arrière gauche (Ø 10 en 6,5) à 0,5 près
relais8_y = profondeur - paroi - 0.5 - relais8[1];   // bord avant (y) : arrière contre le fond (0,5 de jeu)
gx_arriere_max = 18;           // arrière des 2 GX-12 du haut à gauche sous l'avant de la carte (à mesurer)
// emplacement des 2 anciens modules 4 relais (75 × 55, remplacés le 2026-12-16) : garde la fente de la nappe et le
// support GPIO au même endroit (boîtier inchangé)
relais = [75, 55, 17];
relais_x = 12;
etagere_ep = 2.5;
etagere_z = 77;                // dessus des appuis = dessous de l'étagère
etagere_y = 31.5;              // bord avant de l'étagère : derrière les GX-12
appui = 3;                     // largeur des appuis (dessous à 45°)
butees = [[79, 45], [79, 150], [largeur - 8, 45], [largeur - 8, 140]];   // butées Ø 6 sous le couvercle (à gauche : entre la carte et la nappe, hors des fils des borniers)
entretoise_relais = 4;         // sous la carte : soudures des broches

/* [Carte GPIO en T (« GPIO Extension Board », mesurée sur photo quadrillée, échelle prise sur le pas de 2,54 des broches)] */
longueur_carte = 72;    // du bord arrière (connecteur de nappe) au bout du pied
largeur_barre = 60;     // largeur de la barre du T
profondeur_barre = 13.7;   // bord arrière → bord avant de la barre
largeur_pied = 20.5;
connecteur_p = 9;       // connecteur gris (et ses soudures dessous) depuis le bord arrière : rien dessous
entraxe_trous = 14.4;   // les 2 seuls trous, au bout du pied
trous_bord = 2.8;       // bout du pied → centre des trous
entretoise_d = 8;       // entretoises des 2 vis (au plus 8,1 : pied de la carte)
trou_vis_carte = 2;     // trou des vis dans les entretoises (demande de l'utilisateur : Ø 2)
entretoise = 25;        // hauteur sous la carte : broches mâles + fiches Dupont femelles
recul_carte = 3;        // paroi arrière → bord arrière de la carte

/* [Plaque à souder (pastilles), devant la carte en T, au même niveau] */
// bornier de masse, résistance 4,7 kΩ du 1-Wire, répartition + 5 V / + 12 V… : plaque standard 4 × 6 cm en travers,
// 4 trous aux coins (à mesurer : `plaque_trous`), vissée par 4 vis de 2 mm autotaraudeuses sur 4 colonnes du fond
plaque = [60, 40];              // x (en travers), y
plaque_trous = [56, 36];        // entraxe des trous des coins
plaque_y = 38;                  // bord avant : 7 mm derrière les soudures des GX-12
colonne_d = 8;                  // comme les entretoises de la carte en T

// 4 rangées de 4 (plateau 180 × 180) : 1 = appareils 12 V commutés · 2 = nourrisseur, détecteur 12 V, rallonges (5 V) ·
// 3 = sondes de température, nourrisseur des coraux (12 V), niveau osmolateur · 4 = contacts secs. Paires GX-12 standard partout
// (embase mâle), toutes en 4 broches sauf RALLONGE 1 et 2 (7) : deux références. Numéro gravé = rang dans cette liste (1 à 4 en haut) = ordre de Connectors::CONNECTORS (testé).
rangees = [
    [["POMPE OSMO", 4], ["ÉCL. REFUGE", 4], ["FILTRE", 4], ["DOSEUSES", 4]],
    [["NOURRISSEUR", 4], ["FUITE", 4], ["RALLONGE 1", 7], ["RALLONGE 2", 7]],
    [["T° EAU", 4], ["T° AIR", 4], ["CORAUX", 4], ["NIVEAU OSMO", 4]],
    [["CUVE OSMO", 4], ["BAILLING", 4], ["ÉCUMEUR", 4], ["REFUGE HAUT", 4]],
];

$fn = 64;
colonnes = max([for (r = rangees) len(r)]);
marge = (largeur - colonnes * pas_x) / 2;         // bords gauche / droit : 18 mm
hauteur = len(rangees) * pas_y + 2 * marge_v;     // corps sans le couvercle : 103 mm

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
    translate([prise_in[2], prise_in[3]]) trou_goutte(prise_in[1]);
}

module arriere_textes() {
    translate([prise_in[2], prise_in[3] + collerette / 2 + 1.5]) texte(prise_in[0], taille_nom, "bottom");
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
support_p = longueur_carte + 3;
// vis du support dans le fond : sur les bords, hors de l'ajourage central
vis_support = [for (sx = [-1, 1], y = [support_p * 0.42, 58]) [sx * (support_l / 2 - 5), y]];
// support tourné de 180° : barre (nappe) vers l'arrière du boîtier, connecteur sous la fente de la nappe de l'étagère
support_x = relais_x + relais[0] + nappe_jeu / 2;
support_y = profondeur - paroi - recul_carte;
function dans_boitier(p) = [support_x - p[0], support_y - p[1]];

// Pi : repère de sa carte (x bord microSD, y bord USB-C, z dessus de la carte) → boîtier, tourné de 90° :
// x de la carte suivant la profondeur, bord USB-C côté flanc droit, bord GPIO côté relais
pi_xd = largeur - paroi - usb_c_jeu;        // bord USB-C (x)
pi_xg = pi_xd - pi[1];                      // bord GPIO (x)
pi_z = etagere_z + etagere_ep + entretoise_pi;   // dessous de la carte
function sur_pi(p) = [pi_xd - p[1], pi_y0 + p[0], pi_z + 1.5 + (len(p) > 2 ? p[2] : 0)];
// fentes de l'étagère (x0, y0, x1, y1) : nappe (fiche IDC 40 broches ≈ 56 × 7 : elle passe), câble USB-C
fente_nappe = [relais_x + relais[0] + 0.5, pi_y0 + 2, pi_xg - 0.6, pi_y0 + 62];
fente_borniers = [paroi + appui + 1, etagere_y + 4, relais8_x - 0.6, profondeur - paroi - coin_d - 2];   // fils des borniers K1-K8, le long du flanc gauche
fente_entrees = [relais8_x + relais8[0] + 1, relais8_y + 40, relais8_x + relais8[0] + 6, profondeur - paroi - 8];   // GND IN1-IN8 VCC, JD-VCC
fente_usb = [pi_xd + 0.6, sur_pi([11.2, 0])[1] - 9, largeur - paroi - appui - 0.6, sur_pi([11.2, 0])[1] + 9];
alim5_trous = [for (s = [-1, 1]) [alim5_y + s * alim5_entraxe / 2, alim5_z]];   // (y, z) sur le flanc gauche

// goutte pointe en bas (plan y-z) sur le flanc gauche, extrudée de x0 vers l'intérieur (+x) : plots sans support
module goutte_gauche(d, y, z, x0, e) translate([x0, y, z]) rotate([90, 0, 90]) linear_extrude(e) hull() {
    circle(d = d);
    translate([0, -d / 2 * sqrt(2)]) circle(d = 0.01);
}

plaque_x = support_x - plaque[0] / 2;                          // centrée sous l'axe de la carte en T
plaque_z = fond + 4 + 3 + entretoise;                          // dessous de la plaque = dessous de la carte en T
colonnes_plaque = [for (sx = [-1, 1], sy = [-1, 1])
    [support_x + sx * plaque_trous[0] / 2, plaque_y + plaque[1] / 2 + sy * plaque_trous[1] / 2]];

// ---------------------------------------------------------------- pièces
// flanc gauche : u de l'arrière vers la façade ; flanc droit : u de la façade vers l'arrière (v = hauteur)
module decor_flancs() {
    k = decor_echelle;   // scènes dessinées pour un flanc de 120 mm, centrées
    u = (profondeur - 120 * k) / 2;
    translate([0, profondeur, 0]) rotate([0, 0, -90]) rotate([90, 0, 0]) gravure_decor(decor_gravure) { translate([u, 0]) scale(k) scene_gauche(0); translate([u, 0]) scale(k) scene_gauche(1); }
    translate([largeur, 0, 0]) rotate([0, 0, 90]) rotate([90, 0, 0]) gravure_decor(decor_gravure) { translate([u, 0]) scale(k) scene_droite(0); translate([u, 0]) scale(k) scene_droite(1); }
}

module boitier() {
    difference() {
        union() {
            difference() {
                cube([largeur, profondeur, hauteur]);
                translate([paroi, facade, fond]) cube([largeur - 2 * paroi, profondeur - facade - paroi, hauteur]);
            }
            for (c = coins) translate([c[0], c[1], 0]) cylinder(d = coin_d, h = hauteur);
            for (p = vis_support) let(q = dans_boitier(p)) translate([q[0], q[1], 0]) cylinder(d = plot_support_d, h = fond + 4);
            // colonnes de la plaque à souder (pied évasé, comme les entretoises de la carte en T)
            for (c = colonnes_plaque) translate([c[0], c[1], 0]) {
                cylinder(d = colonne_d, h = plaque_z);
                cylinder(d1 = colonne_d + 4, d2 = colonne_d, h = fond + 3);
            }
            // appuis de l'étagère sur les 2 flancs (dessous à 45°), jusqu'aux tubes des coins arrière
            for (sx = [0, 1]) translate([sx == 0 ? paroi : largeur - paroi, etagere_y, 0]) mirror([sx, 0, 0])
                rotate([90, 0, 0]) mirror([0, 0, 1]) linear_extrude(profondeur - paroi - etagere_y)
                    polygon([[-0.01, etagere_z - appui - 0.01], [appui, etagere_z], [-0.01, etagere_z]]);
            // plots du convertisseur, sur la face intérieure du flanc gauche
            for (t = alim5_trous) goutte_gauche(alim5_plot_d, t[0], t[1], paroi - 0.01, alim5_plot);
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
        for (c = colonnes_plaque) translate([c[0], c[1], plaque_z - 10]) cylinder(d = avant_trou, h = 11);
        for (v = vis_fond) translate([v[0], v[1], -1]) {
            cylinder(d = vis_fond_d, h = fond + 2);
            fr = (vis_fond_tete - vis_fond_d) / 2;
            translate([0, 0, fond + 1 - fr]) cylinder(d1 = vis_fond_d, d2 = vis_fond_tete, h = fr + 0.01);   // fraisure côté intérieur
        }
        // ventilateur (flanc droit) : grille de fentes verticales dans un cercle de Ø 37, 4 trous de vis
        translate([largeur - paroi - 1, 0, 0]) intersection() {
            for (k = [-6 : 6]) hull() for (dz = [-20, 20]) translate([0, ventilo_centre[0] + k * 3, ventilo_centre[1] + dz]) rotate([0, 90, 0]) cylinder(d = 1.8, h = paroi + 2, $fn = 12);
            translate([0, ventilo_centre[0], ventilo_centre[1]]) rotate([0, 90, 0]) cylinder(d = 37, h = paroi + 2);
        }
        for (sy = [-1, 1], sz = [-1, 1]) translate([largeur - paroi - 1, ventilo_centre[0] + sy * ventilo_entraxe / 2, ventilo_centre[1] + sz * ventilo_entraxe / 2])
            rotate([0, 90, 0]) cylinder(d = ventilo_vis_d, h = paroi + 2);
        // convertisseur : avant-trous (1 mm dans la paroi, rien ne débouche sur le décor) et fentes d'aération verticales
        for (t = alim5_trous) translate([paroi - 1, t[0], t[1]]) rotate([0, 90, 0]) cylinder(d = avant_trou, h = alim5_plot + 1.5);
        for (y = fentes_alim) hull() for (z = fentes_alim_z) translate([-1, y, z]) rotate([0, 90, 0]) cylinder(d = 2.5, h = paroi + 2);
        // fentes verticales du flanc droit au niveau du Pi (entrée d'air)
        for (y = fentes_pi) hull() for (z = fentes_pi_z) translate([largeur - paroi - 1, y, z]) rotate([0, 90, 0]) cylinder(d = 2.5, h = paroi + 2);
    }
}

// étagère des relais et du Pi (imprimée à plat, plots et butées vers le haut, dans le sens du montage) : forme de
// l'intérieur du boîtier derrière les GX-12 (se centre entre les parois et les tubes des coins), ajourée sous les
// cartes ; fentes pour les fils des borniers (devant et derrière, ouvertes sur le bord), des entrées (entre les cartes),
// la nappe (entre les relais et le Pi) et le câble USB-C (côté flanc droit)
module etagere_relais() {
    j = 0.4; ep = etagere_ep;
    module fente(f) translate([f[0], f[1]]) offset(r = 1) offset(delta = -1) square([f[2] - f[0], f[3] - f[1]]);
    linear_extrude(ep) difference() {
        union() {
            translate([paroi + j, etagere_y]) square([largeur - 2 * paroi - 2 * j, profondeur - paroi - j - etagere_y]);
            // languette sous l'avant de la carte 8 relais (qui dépasse devant l'étagère)
            translate([relais8_x - 1, relais8_y - 1]) offset(r = 2) offset(delta = -2) square([relais8[0] + 2, etagere_y - relais8_y + 6]);
        }
        for (c = coins) translate(c) circle(d = coin_d + 2 * j);
        translate([relais8_x + 8, relais8_y + 8]) offset(r = 3) square([relais8[0] - 16, relais8[1] - 16]);
        translate([pi_xg + 8, pi_y0 + 8]) offset(r = 3) square([pi[1] - 16, pi[0] - 16]);
        translate([pi_xg - 3, etagere_y + 8]) offset(r = 3) square([pi[1] + 2, pi_y0 - etagere_y - 16]);   // devant le Pi (microSD)
        // fils des borniers (le long du flanc gauche) et des entrées (à droite de la carte)
        fente(fente_borniers);
        fente(fente_entrees);
        fente(fente_nappe);
        fente(fente_usb);
    }
    for (t = trous_relais8) translate([relais8_x + t[0], relais8_y + t[1], 0]) plot_vis(entretoise_relais, 6);
    for (t = trous_pi) let(q = sur_pi(t)) translate([q[0], q[1], 0]) plot_vis(entretoise_pi, 7);
    h = hauteur - etagere_z - 0.5;   // jusqu'au couvercle, 0,5 de jeu
    for (b = butees) translate([b[0], b[1], 0]) { cylinder(d = 6, h = h); cylinder(d1 = 8, d2 = 6, h = ep + 2); }
}
// plot à vis sous une carte : pied évasé (Ø pied → 6), dessus à etagere_ep + entretoise, avant-trou de vis de 2 mm
// autotaraudeuse sur toute la hauteur (M2 × 6 : 1,6 de carte, ≈ 4,4 dans le plot)
module plot_vis(entretoise, pied) {
    e = etagere_ep + entretoise;
    difference() {
        cylinder(d1 = pied, d2 = 6, h = e);
        translate([0, 0, -1]) cylinder(d = avant_trou, h = e + 2, $fn = 16);
    }
}
// relais schématiques (vue d'ensemble seulement), dans le repère de l'étagère
module relais_fantome() {
    translate([relais8_x, relais8_y, etagere_ep + entretoise_relais]) {
        color("RoyalBlue") cube([relais8[0], relais8[1], 1.6]);
        color("DodgerBlue") translate([12, 3, 1.6]) cube([19, relais8[1] - 6, relais8[2] - 1.6]);          // relais
        color("MediumBlue") translate([1, 3, 1.6]) cube([8, relais8[1] - 6, 10]);                          // borniers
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

// Pi 4 schématique (vue d'ensemble seulement) : carte, USB / Ethernet (dépassent de 2,5 mm), connecteur GPIO, USB-C
module pi_fantome() {
    translate([pi_xd, pi_y0, pi_z]) rotate([0, 0, 90]) {
        color("green") difference() {
            cube([pi[0], pi[1], 1.5]);
            for (t = trous_pi) translate([t[0], t[1], -1]) cylinder(d = 2.7, h = 4);
        }
        color("silver") for (p = [[9, 13.25, 16], [27, 13.25, 16], [45.75, 16, 13.5]]) translate([pi[0] - 17.4 + 2.5, p[0] - p[1] / 2, 1.5]) cube([17.4, p[1], p[2]]);
        color("black") translate([7, 50, 1.5]) cube([51, 5, 8.5]);
        color("silver") translate([11.2 - 4.5, -1, 1.5]) cube([9, 7.5, 3.2]);
    }
}
module ventilo_fantome() {
    color("DimGray") translate([largeur - paroi - 10, ventilo_centre[0] - ventilo / 2, ventilo_centre[1] - ventilo / 2]) cube([10, ventilo, ventilo]);
}

// carte en T schématique (vue d'ensemble seulement)
// gabarit de perçage de la plaque à souder : cadre posé sur la plaque (logement de 1,2 mm au jeu de 0,3), 4 trous
// guides Ø 2,6 (foret de 2,5) au droit des colonnes, fenêtre au milieu, encoche pour sortir la plaque, flèche
// « FAÇADE » gravée. Imprimé logement vers le haut (face d'usage sur le plateau, texte en miroir) : sans support ;
// à l'usage, on le retourne sur la plaque.
module gabarit_percage() {
    ep = 5; rebord = 4; jeu = 0.3; prof = 1.2;
    ext = [plaque[0] + 2 * (rebord + jeu), plaque[1] + 2 * (rebord + jeu)];
    o = [rebord + jeu, rebord + jeu];   // coin de la plaque dans le gabarit
    difference() {
        linear_extrude(ep + prof) offset(r = 3) offset(delta = -3) square(ext);
        // logement de la plaque (coins dégagés pour les angles vifs de la plaque)
        translate([o[0] - jeu, o[1] - jeu, ep]) cube([plaque[0] + 2 * jeu, plaque[1] + 2 * jeu, prof + 1]);
        for (cx = [0, 1], cy = [0, 1]) translate([o[0] + cx * plaque[0], o[1] + cy * plaque[1], ep]) cylinder(d = 2, h = prof + 1, $fn = 16);
        // trous guides
        for (c = colonnes_plaque) translate([o[0] + c[0] - plaque_x, o[1] + c[1] - plaque_y, -1]) cylinder(d = 2.6, h = ep + prof + 2, $fn = 24);
        // fenêtre
        translate([ext[0] / 2, ext[1] / 2, -1]) linear_extrude(ep + prof + 2) offset(r = 3) square([plaque[0] - 22, plaque[1] - 18], center = true);
        // encoche pour soulever la plaque (bord long, côté façade)
        translate([ext[0] / 2, 0, ep]) cylinder(d = 16, h = prof + 1);
        // marquage sur la face d'usage (dessous à l'impression, donc en miroir) : côté façade en bas
        translate([0, 0, -0.01]) linear_extrude(0.6) mirror([1, 0]) translate([-ext[0] / 2, 0]) {
            translate([0, 2.6]) text("FACADE", size = 2.6, font = police, halign = "center", valign = "bottom");
            translate([0, ext[1] - 2.3]) text("Ø 2,5", size = 2.4, font = police, halign = "center", valign = "top");
        }
    }
}

module plaque_fantome() {
    color("Peru", 0.85) translate([plaque_x, plaque_y, plaque_z]) difference() {
        cube([plaque[0], plaque[1], 1.6]);
        for (c = colonnes_plaque) translate([c[0] - plaque_x, c[1] - plaque_y, -1]) cylinder(d = 2.2, h = 4);
    }
}

module carte_fantome() {
    color("red", 0.8) linear_extrude(1.6) {
        translate([-largeur_barre / 2, 0]) square([largeur_barre, profondeur_barre]);
        translate([-largeur_pied / 2, 0]) square([largeur_pied, longueur_carte]);
    }
}

assert(largeur_barre / 2 - 3 + 2.75 <= largeur_barre / 2, "appui hors de la barre");
assert(entraxe_trous / 2 + entretoise_d / 2 <= largeur_pied / 2 + 1, "entretoise trop large pour le pied");

gx_r = 7;   // rayon du corps d'une embase GX-12 derrière la façade
// support (plaque) derrière les GX-12, hors du convertisseur et du ventilateur
assert(support_y - support_p >= facade + gx_prof, "support de la carte en T sur les GX-12");
// plaque à souder : derrière les GX-12, devant le support de la carte en T, hors du convertisseur, du ventilateur et
// des vis du fond
assert(plaque_y >= facade + gx_prof + 5, "plaque à souder sur les soudures des GX-12");
assert(plaque_y + plaque[1] <= support_y - support_p - 3, "plaque à souder sur le support de la carte en T");
for (c = colonnes_plaque) assert(c[1] + (colonne_d + 4) / 2 <= support_y - support_p - 0.5, "pied de colonne sous le support");
assert(plaque_x >= paroi + alim5_plot + alim5_dim[2] + 3 && plaque_x + plaque[0] <= largeur - paroi - 10 - 3, "plaque à souder contre le convertisseur ou le ventilateur");
for (v = vis_fond) assert(v[0] + vis_fond_tete / 2 + 3 < plaque_x || v[0] - vis_fond_tete / 2 - 3 > plaque_x + plaque[0]
    || v[1] + vis_fond_tete / 2 + 3 < plaque_y || v[1] - vis_fond_tete / 2 - 3 > plaque_y + plaque[1], "vis du fond sous la plaque à souder");
assert(plaque_z + 1.6 + 10 < etagere_z, "plaque à souder sous l'étagère");
assert(support_x - support_l / 2 >= paroi + alim5_plot + alim5_dim[2] + 3, "support de la carte en T contre le convertisseur");
assert(support_x + support_l / 2 <= largeur - paroi - 10 - 3, "support de la carte en T contre le ventilateur");
assert(ventilo_centre[1] + ventilo / 2 <= hauteur && ventilo_centre[0] + ventilo / 2 <= profondeur - paroi - 7, "ventilateur hors du flanc droit");
for (v = vis_fond) assert(v[0] + vis_fond_tete / 2 < largeur - paroi - 10 || abs(v[1] - ventilo_centre[0]) > ventilo / 2 + 4, "vis du fond sous le ventilateur");
// vis du fond hors du support de la carte en T et de la prise IN 12 V (tournevis vertical, boîtier vide)
for (v = vis_fond) let(q = [support_x - support_l / 2, support_y - support_p, support_x + support_l / 2, support_y])
    assert(v[0] + vis_fond_tete / 2 + 1 < q[0] || v[0] - vis_fond_tete / 2 - 1 > q[2] || v[1] + vis_fond_tete / 2 + 1 < q[1] || v[1] - vis_fond_tete / 2 - 1 > q[3], "vis du fond sous le support de la carte en T");
for (v = vis_fond) assert(abs(v[0] - (largeur - prise_in[2])) >= collerette / 2 + vis_fond_tete / 2 || v[1] < profondeur - paroi - 25, "vis du fond contre la prise IN 12 V");
assert(largeur - prise_in[2] - collerette / 2 >= coins[2][0] + coin_d / 2 + 1, "écrou de la GX-16 contre le tube du coin arrière");
assert(prise_in[3] - collerette / 2 >= fond + 3, "GX-16 trop bas");
for (v = vis_fond, c = coins) assert(norm(v - c) >= coin_d / 2 + vis_fond_tete / 2 + 1, "vis du fond contre un tube des coins");
// convertisseur : entre les GX-12 et la paroi arrière (prise IN 12 V en dessous)
assert(alim5_y - alim5_long / 2 >= facade + gx_prof + 3 && alim5_y + alim5_long / 2 <= profondeur - paroi - 3, "convertisseur sur les GX-12");
assert(alim5_z - alim5_dim[1] / 2 >= prise_in[3] + collerette / 2 + 5, "convertisseur sur la prise IN 12 V");
// vis du fond hors du convertisseur, de la prise et des GX-12 (tournevis vertical)
for (v = vis_fond) assert(v[0] - vis_fond_tete / 2 >= paroi + alim5_plot + alim5_dim[2] + 2 || v[1] + vis_fond_tete / 2 <= alim5_y - alim5_long / 2, "vis du fond sous le convertisseur");
assert(min(fentes_alim) - 1.25 > alim5_trous[0][0] + alim5_plot_d / 2 + 1 && max(fentes_alim) + 1.25 < alim5_trous[1][0] - alim5_plot_d / 2 - 1, "fente d'aération sur un plot");
// fentes du Pi : hors de la grille et des vis du ventilateur, au-dessus de l'appui de l'étagère, sous le couvercle
assert(min(fentes_pi_z) - 1.25 > etagere_z + 1 && max(fentes_pi_z) + 1.25 < hauteur - 2, "fentes du Pi hors de la bande libre du flanc droit");
assert(min(fentes_pi) - 1.25 > etagere_y + 3 && max(fentes_pi) + 1.25 < profondeur - paroi - coin_d, "fentes du Pi sur la façade ou un tube des coins");

// étagère : derrière les GX-12, au-dessus du convertisseur, du ventilateur et de la carte en T, sous le couvercle
assert(etagere_y >= facade + gx_prof, "étagère sur les GX-12");
assert(etagere_z - appui >= alim5_z + alim5_dim[1] / 2 + 3, "étagère sur le convertisseur");
assert(etagere_z - appui >= ventilo_centre[1] + ventilo / 2 + 1, "appui de l'étagère sur le ventilateur");
assert(etagere_z >= fond + 4 + 3 + entretoise + 1.6 + 9 + 10, "étagère trop près de la carte en T (fiche de la nappe)");
for (t = alim5_trous) assert(t[1] + alim5_plot_d / 2 * sqrt(2) < etagere_z - appui, "plot du convertisseur sous l'appui");
// module 8 relais : contre le fond, hors des tubes des coins, fils des borniers le long du flanc gauche
assert(relais8_y + relais8[1] <= profondeur - paroi - 0.4, "carte 8 relais dans la paroi du fond");
assert(relais8_y >= facade + gx_arriere_max + 1, "carte 8 relais sur l'arrière des GX-12 du haut");
assert(etagere_z + etagere_ep + entretoise_relais + relais8[2] <= hauteur - 2, "relais contre le couvercle");
for (c = coins) assert(c[0] < relais8_x - coin_d / 2 - 0.4 || c[0] > relais8_x + relais8[0] + coin_d / 2 + 0.4 || c[1] < relais8_y - coin_d / 2 - 0.4 || c[1] > relais8_y + relais8[1] + coin_d / 2 + 0.4, "relais sur un tube des coins");
assert(fente_borniers[2] - fente_borniers[0] >= 3.5, "pas de place pour les fils des borniers");
assert(fente_entrees[2] <= fente_nappe[0] - 3, "fente des entrées contre la fente de la nappe");
// Pi : à côté des relais (fente de la nappe entre les deux), USB-C vers le flanc droit, rien au-dessus
assert(pi_xg >= relais_x + relais[0] + nappe_jeu - 0.01 && pi_xg >= relais8_x + relais8[0] + 10, "Pi contre les relais (fente de la nappe)");
assert(fente_nappe[2] - fente_nappe[0] >= 7 && fente_nappe[3] - fente_nappe[1] >= 58, "fente trop petite pour la fiche de la nappe");
assert(pi_z + 1.5 + 16 <= hauteur - 1, "prises USB du Pi contre le couvercle");
assert(pi_y0 - 3 >= etagere_y && pi_y0 + pi[0] + 2.5 <= profondeur - paroi - 1, "Pi hors de l'étagère");
for (c = coins) assert(c[0] < pi_xg - coin_d / 2 - 0.4 || c[0] > pi_xd + coin_d / 2 + 0.4 || c[1] < pi_y0 - coin_d / 2 - 0.4 || c[1] > pi_y0 + pi[0] + 2.5 + coin_d / 2 + 0.4, "Pi sur un tube des coins");
assert(fente_usb[2] - fente_usb[0] >= 4, "fente du câble USB-C trop étroite");
for (t = trous_pi) let(q = sur_pi(t)) assert(q[0] - 3.5 >= fente_nappe[2], "plot du Pi sur la fente de la nappe");
// butées : hors des cartes, du Pi et des fentes, sur l'étagère
for (b = butees) {
    assert(b[0] - 4 >= paroi + 0.4 && b[0] + 4 <= largeur - paroi - 0.4, "butée hors de l'étagère");
    assert(b[0] + 3 < relais8_x - 0.5 || b[0] - 3 > relais8_x + relais8[0] + 0.5 || b[1] + 3 < relais8_y || b[1] - 3 > relais8_y + relais8[1], "butée sur la carte relais");
    assert(b[0] + 3 < pi_xg - 0.5 || b[0] - 3 > pi_xd + 0.5 || b[1] + 3 < pi_y0 - 3 || b[1] - 3 > pi_y0 + pi[0] + 3, "butée sur le Pi");
    for (f = [fente_nappe, fente_usb, fente_borniers, fente_entrees]) assert(b[0] + 4 < f[0] || b[0] - 4 > f[2] || b[1] + 4 < f[1] || b[1] - 4 > f[3], "butée sur une fente");
}

// ---------------------------------------------------------------- sortie
if (piece == "boitier") boitier();
else if (piece == "couvercle") couvercle_piece();
else if (piece == "support_gpio") support_gpio();
else if (piece == "etagere_relais") etagere_relais();
else if (piece == "gabarit_percage") gabarit_percage();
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
    translate([0, 0, etagere_z]) { color("Gold") etagere_relais(); relais_fantome(); }
    alim5_fantome();
    pi_fantome();
    ventilo_fantome();
    plaque_fantome();
}

// ---------------------------------------------------------------- pour ensemble.scad (use <boitier-connecteurs.scad>)
function connecteurs_dimensions() = [largeur, profondeur, hauteur];
// position du support de la carte GPIO dans le boîtier (tourné de 180°)
function connecteurs_support() = [support_x, support_y, fond + 4];
// étagère des relais (posée sur ses appuis)
function connecteurs_relais() = [0, 0, etagere_z];
