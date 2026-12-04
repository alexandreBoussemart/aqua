// Boîtier AQUA à imprimer en 3D : façade aux 16 connecteurs aviation GX-12 (nom au-dessus de chaque trou, nombre
// de broches en dessous, numéro 1 à 16 à gauche, le même que sur le câble et sur la page), couvercle vissé, support de la carte d'extension GPIO en T, fixation sur la plaque par 4 vis
// de 2 mm fraisées dans le fond (posées avant les connecteurs).
// Même liste de connecteurs que la page Câblage › Connecteurs (src/Domain/Connectors.php).
//
// Rendu des STL : make impression-3d  (OpenSCAD dans Docker) → impression-3d/boitier-reef-pi/stl/
// Une pièce à la fois : piece = "boitier" | "couvercle" | "support_gpio" ; "tout" = vue d'ensemble ;
// "plan_facade" / "plan_arriere" / "plan_couvercle" = plans 2D (SVG, DXF).

use <decor.scad>

piece = "tout";

/* [Boîtier] */
profondeur = 120;
facade = 2;             // épaisseur de la façade (connecteurs)
paroi = 2.4;            // côtés et arrière
fond = 2.4;
couvercle = 2;
vis_d = 2.4;            // passage des vis de 2 mm
avant_trou = 1.7;       // avant-trou d'une vis de 2 mm autotaraudeuse dans le plastique

/* [Fixation sur la plaque] */
vis_fond = [[14, 36], [161, 36], [14, 106], [161, 106]];   // vis de 2 mm fraisées côté intérieur (hors connecteurs et support)

/* [Façade : trous GX-12] */
largeur = 175;          // façade (plateau 180 × 180, plaque de montage inchangée)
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
decor_gravure = 1;      // profondeur en mm (paroi de 2,4 ; détails laissés en surface)

/* [Couvercle : gravure] */
titre = "Reef-pi";
nom = "Alex";
taille_titre = 13;
taille_nom_couvercle = 7;
poisson_l = 72;         // longueur du poisson-clown (mm)
gravure = 0.8;          // profondeur ; changement de filament à cette hauteur pour un poisson orange à bandes blanches

/* [Arrière : passages] */
// (u = distance depuis le bord gauche vu de derrière ; décalés vers le Pi et le convertisseur de la plaque)
nappe = [68, 16];       // fente de la nappe 40 fils : la fiche IDC femelle (≈ 56 × 9, 13 avec le serre-câble) passe à plat
                        // ou de chant, avec du jeu
nappe_u = 97;           // entre le connecteur GPIO du Pi (debout derrière le boîtier) et celui de la carte en T : nappe droite
nappe_z = 17.5;         // à la hauteur du connecteur GPIO du Pi debout (sous son ventilateur) : la nappe passe à plat,
                        // sans monter devant le ventilateur ; dedans elle remonte entre la paroi et la carte en T
passe_fil_d = 12.5;     // presse-étoupe PG7 : alimentations 12 V et 5 V, au-dessus du convertisseur
passe_fil_u = [20, 45]; // IN 12 V, IN 5 V
passe_fil_z = 40;
jack_out_d = 12.2;      // embase jack DC 5,5 × 2,1 à visser (filetage 12 mm, collerette Ø 20 à l'extérieur, corps 18 mm)
jack_out_u = [20, 45];  // OUT 12 V (ventilateur du Pi), OUT 5 V (Raspberry), au-dessus des presse-étoupes IN
jack_out_z = 80;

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
    for (u = passe_fil_u) translate([u, passe_fil_z]) trou_goutte(passe_fil_d);
    for (u = jack_out_u) translate([u, jack_out_z]) trou_goutte(jack_out_d);
}

module arriere_textes() {
    translate([nappe_u, nappe_z + nappe[1] / 2 + 2]) texte("NAPPE GPIO (Pi)", taille_nom, "bottom");
    translate([passe_fil_u[0], passe_fil_z + passe_fil_d / 2 + 3]) texte("IN 12 V", taille_nom, "bottom");
    translate([passe_fil_u[1], passe_fil_z + passe_fil_d / 2 + 3]) texte("IN 5 V", taille_nom, "bottom");
    translate([jack_out_u[0], jack_out_z + 10 + 1.5]) texte("OUT 12 V", taille_nom, "bottom");
    translate([jack_out_u[1], jack_out_z + 10 + 1.5]) texte("OUT 5 V", taille_nom, "bottom");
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
            cylinder(d = vis_d, h = fond + 2);
            translate([0, 0, fond + 1 - 1.2]) cylinder(d1 = vis_d, d2 = 4.4, h = 1.21);   // fraisure côté intérieur
        }
    }
}

module couvercle_piece() {
    jeu = 0.3;
    difference() {
        union() {
            cube([largeur, profondeur, couvercle]);
            // rebord de centrage qui entre dans le boîtier
            translate([0, 0, couvercle]) difference() {
                translate([paroi + jeu, facade + jeu]) cube([largeur - 2 * paroi - 2 * jeu, profondeur - facade - paroi - 2 * jeu, 3]);
                translate([paroi + jeu + 1.2, facade + jeu + 1.2, -1])
                    cube([largeur - 2 * paroi - 2 * jeu - 2.4, profondeur - facade - paroi - 2 * jeu - 2.4, 5]);
                for (c = coins) translate([c[0], c[1], -1]) cylinder(d = 7 + 2 * jeu + 1, h = 5);
            }
        }
        // gravure sur la face extérieure (z = 0, contre le plateau), en miroir : le couvercle est retourné au montage
        translate([largeur, 0, -0.01]) mirror([1, 0, 0]) linear_extrude(gravure + 0.01) logo();
        for (c = coins) translate([c[0], c[1], -1]) {
            cylinder(d = vis_d, h = couvercle + 5);
            cylinder(d1 = 4.4, d2 = vis_d, h = 1.2 + 1); // fraisure (tête fraisée, face extérieure)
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

// carte en T schématique (vue d'ensemble seulement)
module carte_fantome() {
    color("red", 0.8) linear_extrude(1.6) {
        translate([-largeur_barre / 2, 0]) square([largeur_barre, profondeur_barre]);
        translate([-largeur_pied / 2, 0]) square([largeur_pied, longueur_carte]);
    }
}

assert(largeur_barre / 2 - 3 + 2.75 <= largeur_barre / 2, "appui hors de la barre");
assert(entraxe_trous / 2 + entretoise_d / 2 <= largeur_pied / 2 + 1, "entretoise trop large pour le pied");

// la nappe va droit du connecteur de la carte à la fente : la fente couvre la largeur de la nappe (51 mm) au droit
// du connecteur (centré sur support_x), à 3 mm près
assert(abs((largeur - nappe_u) - support_x) + 51 / 2 <= nappe[0] / 2 + 3, "fente de la nappe décalée du connecteur de la carte");
assert(nappe_u - nappe[0] / 2 > max(jack_out_u) + 10 + 3, "fente de la nappe sur un passage (collerette Ø 20 des jacks OUT)");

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
    color("LightSteelBlue", 0.6) translate([largeur, 0, hauteur + couvercle + 40]) rotate([0, 180, 0]) couvercle_piece();
}

// ---------------------------------------------------------------- pour plaque.scad (use <boitier-connecteurs.scad>)
function connecteurs_dimensions() = [largeur, profondeur, hauteur];
// vis de fixation dans le fond, repère du boîtier (x = 0 bord gauche, y = 0 face avant)
function connecteurs_vis_fond() = vis_fond;
// centre de la fente de la nappe (x dans le repère du boîtier, hauteur)
function connecteurs_nappe() = [largeur - nappe_u, nappe_z, nappe[0], nappe[1]];
// position du support de la carte GPIO dans le boîtier (tourné de 180°)
function connecteurs_support() = [support_x, support_y, fond + 4];
