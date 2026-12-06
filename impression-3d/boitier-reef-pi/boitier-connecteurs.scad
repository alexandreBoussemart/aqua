// Boîtier AQUA à imprimer en 3D : façade aux 16 connecteurs aviation GX-12 resserrés (nom au-dessus de chaque trou,
// numéro 1 à 16 à gauche, le même que sur le câble et sur la page ; nombre de broches sur la fiche de soudure et la
// page Câblage › Connecteurs), couvercle vissé, support de
// la carte d'extension GPIO en T, **Raspberry Pi 4 nu à l'intérieur**, à plat au-dessus de la carte en T sur 4 colonnes
// du même support, convertisseur 12 V → 5 V vissé sur le flanc gauche (fentes d'entrée d'air), ventilateur 40 mm
// 12 V en extraction sur le flanc droit, 2 modules 4 relais sur une étagère amovible au-dessus du Pi (posée sur des
// appuis des flancs, calée par le couvercle ; cartes clipsées sur des pions imprimés) ; une seule prise au dos (IN 12 V) ; fixé au meuble par 4 vis à bois Ø 4
// fraisées dans le fond (posées avant les connecteurs et le convertisseur).
// Même liste de connecteurs que la page Câblage › Connecteurs (src/Domain/Connectors.php).
//
// Rendu des STL : make impression-3d  (OpenSCAD dans Docker) → impression-3d/boitier-reef-pi/stl/
// Une pièce à la fois : piece = "boitier" | "couvercle" | "support_gpio" | "etagere_relais" ; "tout" = vue d'ensemble (Pi, convertisseur
// et ventilateur schématiques ; ensemble en couleurs : ensemble.scad) ;
// "plan_facade" / "plan_arriere" / "plan_couvercle" = plans 2D (SVG, DXF).

use <decor.scad>

piece = "tout";

/* [Boîtier] */
profondeur = 113;       // GX-12 (gx_prof) + support de la carte en T + paroi
facade = 3;             // épaisseur de la façade (connecteurs ; filetage des GX-12)
paroi = 3.5;            // côtés et arrière
fond = 3.5;
couvercle = 3.5;
vis_d = 2.4;            // passage des vis de 2 mm
avant_trou = 1.7;       // avant-trou d'une vis de 2 mm autotaraudeuse dans le plastique

/* [Fixation sur le meuble] */
// vis à bois Ø 4 fraisées côté intérieur : hors des GX-12, du convertisseur, de la prise arrière, du support et du ventilateur
vis_fond = [[14, 30], [34, 100], [132, 36], [132, 100]];
vis_fond_d = 4.2;
vis_fond_tete = 8;

/* [Façade : trous GX-12] */
largeur = 146;          // façade : 4 × pas_x + 2 × 9 (intérieur : convertisseur + Pi + ventilateur côte à côte)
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

/* [Couvercle : gravure] */
titre = "Reef-pi";
nom = "Alex";
taille_titre = 13;
taille_nom_couvercle = 7;
poisson_l = 72;         // longueur du poisson-clown (mm)
gravure = 0.8;          // profondeur (face du dessus ; changement de filament à couvercle - gravure pour un fond gravé d'une autre couleur)

/* [Arrière : prise d'alimentation] */
// (u = distance depuis le bord gauche vu de derrière) ; embase jack DC 5,5 × 2,1 type DC-022 (trou de 11 mm)
prise_in = ["IN 12 V", 11, largeur - 20, 22];   // texte, Ø du trou, u, hauteur de l'axe
collerette = 20;                      // dégagement autour (écrou, collerette)

/* [Raspberry Pi 4 nu, à plat au-dessus de la carte en T] */
// composants vers le haut, bord du GPIO vers l'arrière (connecteur GPIO au droit de celui de la carte en T : la nappe
// monte de la carte et redescend dans le Pi, boucle courte), USB-C vers la façade, entre 2 colonnes et 2 rangées de
// GX-12 ; microSD à gauche (accessible couvercle ouvert), USB / Ethernet à droite (inutilisés, Wi-Fi)
pi = [85, 56];
trous_pi = [[3.5, 3.5], [61.5, 3.5], [3.5, 52.5], [61.5, 52.5]];   // plan officiel (repère : x bord microSD, y bord USB-C)
pi_z = 48.5;            // dessous de la carte (colonnes du support) : fiche USB-C entre les rangées 3 et 4 de GX-12
colonne_d = 9;          // colonnes du Pi sur le support GPIO (vis M2 × 6), pied Ø colonne_d + 6
coin_d = 10;            // tubes des vis du couvercle, dans les coins
plot_support_d = 9;     // plots du fond sous les vis du support GPIO
alim5_plot_d = 10;      // plots du convertisseur

/* [Ventilateur 40 × 40 × 10 mm 12 V, flanc droit, extraction] */
ventilo = 40;
ventilo_entraxe = 32;
ventilo_centre = [75, 52];     // (y, z) sur le flanc droit, à côté des prises USB / Ethernet du Pi, sous l'étagère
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

/* [2 modules 4 relais 5 V (75 × 55, trous Ø 3,1 aux coins), sur une étagère amovible au-dessus du Pi] */
// étagère (plaque ajourée à la forme de l'intérieur) posée sur 2 appuis des flancs (dessous à 45°), calée par
// 4 butées qui touchent le couvercle fermé : pas de loquet, elle se sort par le haut avec ses relais (accès au Pi).
// Cartes relais vers le haut, clipsées sur 4 pions imprimés chacune ; borniers vers les flancs, entrées IN au milieu
relais = [55, 75, 17];         // carte : largeur (x), longueur (y, borniers sur ce bord), hauteur relais + carte
trous_relais = [[3, 3], [52, 3], [3, 72], [52, 72]];   // repère de la carte, à vérifier (entraxe 49 × 69)
relais_x = [16, 75];           // bord gauche de chaque carte (x)
relais_y = 33;                 // bord avant (y) : derrière les GX-12
etagere_ep = 2.5;
etagere_z = 77;                // dessus des appuis = dessous de l'étagère
appui = 3;                     // largeur des appuis (dessous à 45°)
butees = [[9, 45], [9, 90], [largeur - 9, 45], [largeur - 9, 90]];   // butées Ø 6 sous le couvercle, hors des cartes
entretoise_relais = 4;         // sous la carte : soudures des broches
pion_relais_d = 2.9;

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
marge = (largeur - colonnes * pas_x) / 2;         // bords gauche / droit : 9 mm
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
support_p = longueur_carte + 3;   // jusqu'au pied des colonnes avant du Pi
// vis du support dans le fond : sur les bords, hors de l'ajourage central et des colonnes du Pi
vis_support = [for (sx = [-1, 1], y = [support_p * 0.42, 58]) [sx * (support_l / 2 - 5), y]];
// support tourné de 180° : barre (nappe) vers l'arrière du boîtier ; placé pour que le Pi tienne entre le convertisseur
// et le ventilateur
support_x = 74.5;
support_y = profondeur - paroi - recul_carte;
pi_y0 = support_y - 71.5;   // Y du bord USB-C du Pi : colonnes avant juste derrière les vis du support
function dans_boitier(p) = [support_x - p[0], support_y - p[1]];

// Pi : repère de sa carte (x bord microSD, y bord USB-C, z dessus de la carte) → boîtier ; connecteur GPIO
// (x = 32,5) au droit du support
pi_x0 = support_x - 32.5;
function sur_pi(p) = [pi_x0 + p[0], pi_y0 + p[1], pi_z + 1.5 + (len(p) > 2 ? p[2] : 0)];
// colonnes : repère du support (tourné de 180°)
colonnes_pi = [for (t = trous_pi) let(q = sur_pi(t)) [support_x - q[0], support_y - q[1]]];
alim5_trous = [for (s = [-1, 1]) [alim5_y + s * alim5_entraxe / 2, alim5_z]];   // (y, z) sur le flanc gauche

// goutte pointe en bas (plan y-z) sur le flanc gauche, extrudée de x0 vers l'intérieur (+x) : plots sans support
module goutte_gauche(d, y, z, x0, e) translate([x0, y, z]) rotate([90, 0, 90]) linear_extrude(e) hull() {
    circle(d = d);
    translate([0, -d / 2 * sqrt(2)]) circle(d = 0.01);
}

// ---------------------------------------------------------------- pièces
// flanc gauche : u de l'arrière vers la façade ; flanc droit : u de la façade vers l'arrière (v = hauteur)
module decor_flancs() {
    k = profondeur / 120;   // scènes dessinées pour un flanc de 120 mm
    translate([0, profondeur, 0]) rotate([0, 0, -90]) rotate([90, 0, 0]) gravure_decor(decor_gravure) { scale(k) scene_gauche(0); scale(k) scene_gauche(1); }
    translate([largeur, 0, 0]) rotate([0, 0, 90]) rotate([90, 0, 0]) gravure_decor(decor_gravure) { scale(k) scene_droite(0); scale(k) scene_droite(1); }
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
            // appuis de l'étagère des relais sur les 2 flancs (dessous à 45°), jusqu'aux tubes des coins arrière
            for (sx = [0, 1]) translate([sx == 0 ? paroi : largeur - paroi, relais_y - 1, 0]) mirror([sx, 0, 0])
                rotate([90, 0, 0]) mirror([0, 0, 1]) linear_extrude(profondeur - paroi - (relais_y - 1))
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
    }
}

// étagère des relais (imprimée à plat, pions et butées vers le haut, dans le sens du montage) : forme de l'intérieur
// du boîtier au-dessus des GX-12 (se centre entre les parois et les tubes des coins), ajourée sous les cartes, fentes
// pour les fils des borniers (côtés) et des entrées (milieu)
module etagere_relais() {
    j = 0.4; ep = etagere_ep;
    linear_extrude(ep) difference() {
        translate([paroi + j, relais_y - 1]) square([largeur - 2 * paroi - 2 * j, profondeur - paroi - j - (relais_y - 1)]);
        for (c = coins) translate(c) circle(d = coin_d + 2 * j);
        for (x = relais_x) translate([x + 8, relais_y + 8]) offset(r = 3) square([relais[0] - 16, relais[1] - 16]);
        for (x = [paroi + appui + 1.5, largeur - paroi - appui - 1.5 - 6]) translate([x, relais_y + 19]) offset(r = 2) square([6, 31]);
        translate([relais_x[0] + relais[0] - 1, relais_y + 12]) offset(r = 1) square([relais_x[1] - relais_x[0] - relais[0] + 2, relais[1] - 24]);
    }
    for (x = relais_x, t = trous_relais) translate([x + t[0], relais_y + t[1], 0]) pion_relais();
    h = hauteur - etagere_z - 0.5;   // jusqu'au couvercle, 0,5 de jeu
    for (b = butees) translate([b[0], b[1], 0]) { cylinder(d = 6, h = h); cylinder(d1 = 10, d2 = 6, h = ep + 2); }
}
// pion à clipser : entretoise, tige fendue, ergot conique
module pion_relais() {
    e = etagere_ep + entretoise_relais;
    difference() {
        union() {
            cylinder(d1 = 8, d2 = 6, h = e);
            cylinder(d = pion_relais_d, h = e + 1.6 + 0.2);
            translate([0, 0, e + 1.8]) cylinder(d1 = pion_relais_d + 0.6, d2 = 2, h = 1.6, $fn = 24);
        }
        translate([-0.4, -3, e - 1]) cube([0.8, 6, 6]);
    }
}
// relais schématiques (vue d'ensemble seulement), dans le repère de l'étagère
module relais_fantome() {
    for (x = relais_x) translate([x, relais_y, etagere_ep + entretoise_relais]) {
        color("RoyalBlue") cube([relais[0], relais[1], 1.6]);
        color("DodgerBlue") translate([4, 8, 1.6]) cube([relais[0] - 22, relais[1] - 16, relais[2] - 1.6]);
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
            // colonnes du Pi (tenues en haut par la carte du Pi, une fois vissée)
            for (c = colonnes_pi) translate([c[0], c[1], 0]) {
                cylinder(d = colonne_d, h = pi_z - (fond + 4));
                cylinder(d1 = colonne_d + 6, d2 = colonne_d, h = 7);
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
        for (c = colonnes_pi) translate([c[0], c[1], pi_z - (fond + 4) - 7]) cylinder(d = avant_trou, h = 8);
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
    translate([pi_x0, pi_y0, pi_z]) {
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
module carte_fantome() {
    color("red", 0.8) linear_extrude(1.6) {
        translate([-largeur_barre / 2, 0]) square([largeur_barre, profondeur_barre]);
        translate([-largeur_pied / 2, 0]) square([largeur_pied, longueur_carte]);
    }
}

assert(largeur_barre / 2 - 3 + 2.75 <= largeur_barre / 2, "appui hors de la barre");
assert(entraxe_trous / 2 + entretoise_d / 2 <= largeur_pied / 2 + 1, "entretoise trop large pour le pied");

// Pi au-dessus de la carte en T : connecteur GPIO au droit de celui de la carte, bord arrière devant le connecteur de
// la carte (la nappe y monte), dessous au-dessus du connecteur de la carte et de sa fiche
gx_r = 7;   // rayon du corps d'une embase GX-12 derrière la façade
assert(sur_pi([pi[0], pi[1]])[1] <= support_y - connecteur_p - 4, "Pi au-dessus du connecteur de la carte en T (passage de la nappe)");
assert(pi_z >= fond + 4 + 3 + entretoise + 1.6 + 10, "Pi trop bas au-dessus de la carte en T");
// colonnes hors de la carte (barre et pied) et des vis du support
for (c = colonnes_pi) {
    assert(abs(c[0]) - colonne_d / 2 >= largeur_pied / 2 + 1 && (c[1] - colonne_d / 2 >= profondeur_barre + 0.4 || abs(c[0]) - colonne_d / 2 >= largeur_barre / 2), "colonne du Pi sur la carte en T");
    for (v = vis_support) assert(norm(c - v) >= (colonne_d + 6) / 2 + 2.5, "colonne du Pi sur une vis du support");
    assert(c[1] + (colonne_d + 6) / 2 <= support_p + 1, "colonne du Pi hors du support");
}
// fiche USB-C (x = 11,2 ; ≈ 12 de large, 6,5 d'épaisseur, centrée 1,6 au-dessus de la carte) entre 2 colonnes ou entre
// 2 rangées de GX-12
let(u = sur_pi([11.2, 0, 1.6]), cols = [for (j = [0 : colonnes - 1]) centre(0, j)[0]], rangs = [for (i = [0 : len(rangees) - 1]) centre(i, 0)[1]]) {
    assert(min([for (x = cols) abs(u[0] - x)]) >= gx_r + 6 || min([for (z = rangs) abs(u[2] - z)]) >= gx_r + 3.25 + 1, "USB-C du Pi en face d'une embase GX-12");
}
// support (plaque, colonnes) derrière les GX-12
assert(support_y - support_p >= facade + gx_prof, "support de la carte en T sur les GX-12");
// Pi entre le convertisseur et le ventilateur
assert(pi_x0 - 2.5 >= paroi + alim5_plot + alim5_dim[2] + 10, "Pi contre le convertisseur (accès à la microSD)");
assert(pi_x0 + pi[0] + 2.5 + 1 <= largeur - paroi - 10 || pi_z + 1.5 + 16 <= ventilo_centre[1] - ventilo / 2, "Pi contre le ventilateur");
assert(ventilo_centre[1] + ventilo / 2 <= hauteur && ventilo_centre[0] + ventilo / 2 <= profondeur - paroi - 7, "ventilateur hors du flanc droit");
for (v = vis_fond) assert(v[0] + vis_fond_tete / 2 < largeur - paroi - 10 || abs(v[1] - ventilo_centre[0]) > ventilo / 2 + 4, "vis du fond sous le ventilateur");
// convertisseur : entre les GX-12 et la paroi arrière (prise IN 12 V en dessous)
assert(alim5_y - alim5_long / 2 >= facade + gx_prof + 3 && alim5_y + alim5_long / 2 <= profondeur - paroi - 3, "convertisseur sur les GX-12");
assert(alim5_z - alim5_dim[1] / 2 >= prise_in[3] + collerette / 2 + 5, "convertisseur sur la prise IN 12 V");
// vis du fond hors du convertisseur, de la prise et des GX-12 (tournevis vertical)
for (v = vis_fond) assert(v[0] - vis_fond_tete / 2 >= paroi + alim5_plot + alim5_dim[2] + 2 || v[1] + vis_fond_tete / 2 <= alim5_y - alim5_long / 2, "vis du fond sous le convertisseur");
assert(min(fentes_alim) - 1.25 > alim5_trous[0][0] + alim5_plot_d / 2 + 1 && max(fentes_alim) + 1.25 < alim5_trous[1][0] - alim5_plot_d / 2 - 1, "fente d'aération sur un plot");

// étagère des relais : derrière les GX-12, au-dessus du convertisseur, du ventilateur et du Pi, sous le couvercle
assert(relais_y - 1 >= facade + gx_prof && relais_y + relais[1] <= profondeur - paroi - 1, "relais sur les GX-12 ou la paroi arrière");
assert(relais_x[0] >= paroi + 10 && relais_x[1] + relais[0] <= largeur - paroi - 10 && relais_x[1] >= relais_x[0] + relais[0] + 2, "relais trop près des flancs (borniers) ou l'un sur l'autre");
assert(etagere_z - appui >= alim5_z + alim5_dim[1] / 2 + 3, "étagère sur le convertisseur");
assert(etagere_z - appui >= ventilo_centre[1] + ventilo / 2 + 1, "appui de l'étagère sur le ventilateur");
assert(etagere_z >= pi_z + 1.5 + 16 + 8, "étagère trop près du Pi (nappe)");
assert(etagere_z + etagere_ep + entretoise_relais + relais[2] <= hauteur - 2, "relais contre le couvercle");
for (x = relais_x, c = coins) assert(c[0] < x - coin_d / 2 - 1 || c[0] > x + relais[0] + coin_d / 2 + 1 || c[1] < relais_y - coin_d / 2 - 1 || c[1] > relais_y + relais[1] + coin_d / 2 + 1, "relais sur un tube des coins");
for (b = butees, x = relais_x) assert(b[0] + 3 < x - 1 || b[0] - 3 > x + relais[0] + 1, "butée sur une carte relais");
for (t = alim5_trous) assert(t[1] + alim5_plot_d / 2 * sqrt(2) < etagere_z - appui, "plot du convertisseur sous l'appui");

// ---------------------------------------------------------------- sortie
if (piece == "boitier") boitier();
else if (piece == "couvercle") couvercle_piece();
else if (piece == "support_gpio") support_gpio();
else if (piece == "etagere_relais") etagere_relais();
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
}

// ---------------------------------------------------------------- pour ensemble.scad (use <boitier-connecteurs.scad>)
function connecteurs_dimensions() = [largeur, profondeur, hauteur];
// position du support de la carte GPIO dans le boîtier (tourné de 180°)
function connecteurs_support() = [support_x, support_y, fond + 4];
// étagère des relais (posée sur ses appuis)
function connecteurs_relais() = [0, 0, etagere_z];
