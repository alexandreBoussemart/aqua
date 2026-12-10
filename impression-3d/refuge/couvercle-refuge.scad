// Couvercle du refuge (d'après le modèle SketchUp de l'utilisateur, sources/couvercle refuge.skp), éclairage LED
// ventilé et boîtier de soudure.
//
// Refuge : 181 × 161 à l'extérieur du rebord du haut (rebord de 10 mm tout autour). Un couvercle d'une pièce qui
// l'entoure ferait 188 × 168 : trop grand pour le plateau de 180. Il est donc en 5 pièces :
// - corps de 179 × 162 × 23, monté à l'envers de l'impression : le fond est le DESSUS, le ruban LED se colle dessous ;
// - 4 pieds d'angle rouges (cornières), séparés : ils emboîtent les coins du corps (2 vis chacun), descendent de
//   11 mm autour des coins du rebord du refuge et se posent dessus par un bloc d'angle. Comme sur le modèle d'origine,
//   le dessus est à 34 mm au-dessus du rebord et le bas du corps à 11 mm : espace d'air et passage des tuyaux tout
//   autour, sauf aux angles.
// Plexi (coins coupés à 45°) : posé sur des rebords tout autour, 10 mm sous le fond, et tenu par un cadre imprimé
// vissé sur 4 colonnes d'angle : le cadre cache la tranche du plexi, sans colle (plexi démontable pour le nettoyer).
// Ventilation : un ventilateur de 60 × 60 × 10 au centre du dessus extrait l'air chaud de l'espace des LED (entre le
// fond et le plexi) à travers une grille du fond ; l'air frais entre par des fentes dans les parois, dans ce même
// espace. Le ventilateur est pris sous un capot-grille rouge vissé par 4 vis passées de l'intérieur (côté LED).
// Dessus (face contre le plateau d'impression) : coraux, poissons (au trait) et « REFUGE » gravés en miroir (lus à
// l'endroit une fois le couvercle retourné).
// Boîtier de soudure (comme ceux du filtre à rouleau et de l'osmolateur) : posé sur le dessus, au-dessus du trou des
// fils (Ø 10, vers l'espace des LED), tenu par 2 vis passées de l'intérieur (côté LED) dans 2 plots de sa cavité. Les fils du ruban et du
// ventilateur (en parallèle : il tourne avec l'éclairage) se soudent sur une embase GX-12 4 broches vissée dans le
// capuchon (connecteur « Éclairage refuge » : broche 1 = −12 V, 2 = +12 V) ; cavité remplie de silicone.
//
// Repère d'impression du corps : fond sur le plateau, z = 0 = face du dessus.
// Vue de dessus une fois monté (u vers la droite, v vers le haut) : x = L − u, y = v.
// Repère monté (ensemble, pied) : coin extérieur du rebord du refuge en (0, 0), haut du rebord à z = 0.
// Visserie (demande de l'utilisateur : des vis au lieu des clips) : vis de 2 mm autotaraudeuses à tête fraisée
// (avant-trous Ø 1,7, passages Ø 2,4 fraisés) : capot 4 × M2 × 10, boîtier 2 × M2 × 10, cadre 4 × M2 × 8,
// pieds 4 × M2 × 10 (branche du flanc) et 4 × M2 × 12 (branche du bout).
// Rendu des STL : make impression-3d → refuge/stl/
// piece = "corps" | "pieds" | "pied" | "cadre" | "capot" | "boitier" | "capuchon" | "tout"

use <../osmolateur/osmolateur.scad>        // poisson(l), arrondi(r)
use <../boitier-reef-pi/decor.scad>        // coraux, poissons, gravure_decor(p)

piece = "tout";
$fn = 48;

/* [Refuge] */
refuge = [181, 161];    // extérieur du rebord du haut
jeu_refuge = 0.5;       // entre les pieds et le rebord

/* [Corps] */
L = 179;                // longueur (x) : tient sur le plateau de 180
W = refuge[1] + 1;      // largeur (y) : 0,5 de jeu de chaque côté, les pieds l'emboîtent à ras
ep = 3;                 // fond et parois
h_paroi = 23;
z_bas = 11;             // bas du corps au-dessus du rebord du refuge (dessus à 34, comme le modèle d'origine)
r_ext = 3;              // arrondi des angles extérieurs
int = [L - 2 * ep, W - 2 * ep];   // intérieur entre les parois
coin = 26;              // longueur des branches des pieds le long du corps

/* [Pieds] */
pied_ep = 3;
pied_bas = 11;          // les pieds descendent de 11 mm autour du rebord du refuge
bloc = 18;              // bloc d'angle posé sur le rebord (triangle de 18 mm), porte le corps
vis_pied = [[13, 9], [13, 13]];   // vis des branches : [distance au bout du corps, profondeur sous le dessus] (flanc, bout)

/* [Plexi et cadre] */
plexi_ep = 4;
plexi_dz = 10;          // face du plexi côté LED à 10 mm du fond
rebord = 3;             // largeur des rebords (dessous à 45°)
jeu_plexi = 0.5;
plexi = [int[0] - 2 * jeu_plexi, int[1] - 2 * jeu_plexi];
cadre_l = 7;            // largeur du cadre (cache la tranche du plexi et les rebords)
cadre_ep = 3;
jeu_cadre = 0.3;
colonne = 16;           // colonnes d'angle (triangle de 16 mm) sous le cadre : vis du cadre et des pieds
vis_cadre = 3.5;        // vis du cadre : à 3,5 mm des parois, dans chaque angle (fraisure hors du chanfrein du cadre)
coupe_plexi = 17;       // coins du plexi coupés à 45° (17 mm sur chaque bord) : place des colonnes
z_plexi = ep + plexi_dz;                // dessus des rebords = face du plexi côté LED
z_cadre = z_plexi + plexi_ep;           // face du cadre contre le plexi

/* [Ventilation] */
vent = [60, 10];        // ventilateur 60 × 60 × 10 (étiquette vers le haut : il souffle vers le capot)
jeu_vent = 2;           // jeu du ventilateur sous le capot, en largeur et en hauteur (demande de l'utilisateur)
vent_uv = [101, 81];    // centre, vue de dessus
grille_r = [11, 27.5];  // grille : moyeu plein, bord de l'ouverture
capot_paroi = 2.4;
capot_dessus = 2;
vis_capot_xy = 34.5;    // vis du capot aux 4 coins, hors du ventilateur
fente = [3, 3.5];       // fentes d'entrée d'air dans les parois (largeur, hauteur droite), haut en pointe à 45°
fente_z = 4.5;
fente_pas = 9;

/* [Vis de 2 mm autotaraudeuses, tête fraisée] */
avant_trou = 1.7;
vis_passe = 2.4;
fraisure = 4.4;         // Ø de la fraisure (tête M2 ≈ 3,8)

/* [Gravure] */
grav = 0.6;
trait_grav = 1.2;      // largeur des traits gravés du décor

/* [Boîtier de soudure] */
boite = [36, 60, 28];   // x, y, hauteur (posé sur le dessus)
boite_uv = [25, W / 2]; // centre, vue de dessus
paroi_b = 2.4;
fond_b = 3;
trou_fils = 10;         // fils du ruban et du ventilateur, vers l'espace des LED (y = +10 dans le boîtier)
fils_y = 10;
vis_boite_y = [-22, 22];  // vis du boîtier (plots Ø 7 dans la cavité)
plot_b = [7, 5];        // plots des vis du boîtier : Ø, hauteur au-dessus du fond
gx_trou = 12.2;         // embase GX-12 : filetage M12 + jeu
gx_y = -4;
gx_bossage = [22, 1];
gx_derriere = 22;       // écrou, corps, cosses et départ des fils sous le capuchon
jeu = 0.25;

cav_b = [boite[0] - 2 * paroi_b, boite[1] - 2 * paroi_b];
capot_int = vent[0] + jeu_vent;
capot_ext = capot_int + 2 * capot_paroi;
function lid_xy(uv) = [L - uv[0], uv[1]];

// ---------------------------------------------------------------- outils
module rect_arrondi(s, r) arrondi(r) square(s);
// frustum : rectangle s0 (centré sur le couvercle) à z0, rectangle s1 à z1
module tronc(s0, z0, s1, z1) hull() {
    translate([(L - s0[0]) / 2, (W - s0[1]) / 2, z0]) cube([s0[0], s0[1], 0.01]);
    translate([(L - s1[0]) / 2, (W - s1[1]) / 2, z1 - 0.01]) cube([s1[0], s1[1], 0.01]);
}
// les 4 angles du couvercle, à partir de l'angle (0, 0)
module aux_angles() for (mx = [0, 1], my = [0, 1]) translate([mx * L, my * W, 0]) mirror([mx, 0, 0]) mirror([0, my, 0]) children();
// passage de vis fraisé : traverse de z = 0 à e (vers +z), fraisure côté z = 0
module passage_fraise(e) {
    translate([0, 0, -1]) cylinder(d = vis_passe, h = e + 2, $fn = 20);
    f = (fraisure - vis_passe) / 2;
    translate([0, 0, -0.01]) cylinder(d1 = fraisure + 0.02, d2 = vis_passe, h = f + 0.01, $fn = 24);
}
module aux_coins_capot() for (sx = [-1, 1], sy = [-1, 1]) translate([sx * vis_capot_xy, sy * vis_capot_xy]) children();

// grille ronde (2D, centrée) : ouvertures en anneaux, moyeu plein, rayons courbes comme les pales
module grille_2d(r0, r1) {
    difference() {
        circle(r = r1, $fn = 96);
        circle(r = r0, $fn = 64);
        for (r = [r0 + (r1 - r0) / 3, r0 + 2 * (r1 - r0) / 3]) difference() { circle(r = r + 1, $fn = 96); circle(r = r - 1, $fn = 96); }
        for (a = [0 : 45 : 359]) rotate(a) for (i = [0 : 5]) hull() {
            rotate(i * 4) translate([r0 - 1 + i * (r1 - r0 + 2) / 6, 0]) circle(d = 2.4, $fn = 12);
            rotate((i + 1) * 4) translate([r0 - 1 + (i + 1) * (r1 - r0 + 2) / 6, 0]) circle(d = 2.4, $fn = 12);
        }
    }
}

// ---------------------------------------------------------------- décor du dessus (vue de dessus, u × v = 191 × 167)
// hors du boîtier (u 7-43, v 51-111) et du capot du ventilateur (u 52-150, v 32-130 avec les bossages)
module decor(couche) {
    k = 0.22;
    // récif bas le long du bord (5 mm), sous le boîtier et le capot
    translate([0, 5]) {
        if (couche == 0) {
            translate([6, 0]) gorgone(k);
            translate([32, 0]) algue(k);
            translate([48, 0]) acropora(k);
            translate([66, 0]) tubes(k);
            translate([83, 0]) gorgone(k);
            translate([106, 0]) anemone(k * 1.2);
            translate([144, 0]) algue(k);
            translate([158, 0]) acropora(k * 0.9);
        }
        translate([124, 0]) cerveau(k * 0.75, couche);
    }
    // poissons : à droite du capot et au-dessus du boîtier
    translate([152, 86]) poisson_clown(22, couche);
    translate([152, 50]) chelmon(22, couche);
    translate([8, 120]) chirurgien_bleu(34, couche);
    bulles([[166, 106, 2.6], [169, 112, 3.2], [166, 118, 2.2], [169, 123, 2], [46, 138, 2.4], [50, 145, 3]], couche);
}
module refuge_texte() translate([101, 143]) scale([0.9, 1]) text("REFUGE", size = 15, font = "DejaVu Sans:style=Bold", halign = "center", valign = "center");
// gravure au trait (1,2 mm) : sur la face contre le plateau, le plafond de chaque trait est un pont de 1,2 mm au plus
// (une silhouette gravée en plein ferait des ponts de 30 mm) ; « REFUGE » en plein (traits de 2,5 mm)
module decor_trait() {
    difference() { decor(0); offset(r = -trait_grav) decor(0); }
    refuge_texte();
}

// ---------------------------------------------------------------- corps (repère d'impression)
module corps() {
    bxy = lid_xy(boite_uv);
    vxy = lid_xy(vent_uv);
    difference() {
        // fond et parois ; arête du plateau chanfreinée (0,5 mm, pas de patte d'éléphant)
        hull() {
            linear_extrude(0.01) offset(delta = -0.5) rect_arrondi([L, W], r_ext);
            translate([0, 0, 0.5]) linear_extrude(h_paroi - 0.5) rect_arrondi([L, W], r_ext);
        }
        // intérieur
        translate([ep, ep, ep]) cube([int[0], int[1], h_paroi]);
        // fentes d'entrée d'air, dans l'espace des LED (entre le fond et le plexi), hors des pieds
        for (x = [coin + 4 : fente_pas : L - coin - 4]) for (y = [-1, W - ep - 1]) translate([x, y, fente_z]) fente_3d(ep + 2, [0, 1, 0]);
        for (y = [coin + 4 : fente_pas : W - coin - 4]) for (x = [-1, L - ep - 1]) translate([x, y, fente_z]) fente_3d(ep + 2, [1, 0, 0]);
        // trou des fils du boîtier de soudure, passages fraisés (côté LED) des vis du boîtier et du capot
        translate([bxy[0], bxy[1] + fils_y, -1]) cylinder(d = trou_fils, h = ep + 2);
        for (y = vis_boite_y) translate([bxy[0], bxy[1] + y, ep]) mirror([0, 0, 1]) passage_fraise(ep);
        translate([vxy[0], vxy[1], -1]) linear_extrude(ep + 2) mirror([1, 0]) grille_2d(grille_r[0], grille_r[1]);
        translate([vxy[0], vxy[1], ep]) aux_coins_capot() mirror([0, 0, 1]) passage_fraise(ep);
        // avant-trous des vis des pieds dans les parois (suite dans les colonnes)
        aux_angles() {
            translate([vis_pied[0][0], -1, vis_pied[0][1]]) rotate([-90, 0, 0]) cylinder(d = avant_trou, h = ep + 2, $fn = 16);
            translate([-1, vis_pied[1][0], vis_pied[1][1]]) rotate([0, 90, 0]) cylinder(d = avant_trou, h = ep + 2, $fn = 16);
        }
        // décor gravé sur le dessus (face contre le plateau), en miroir
        translate([L, 0, -0.01]) mirror([1, 0, 0]) linear_extrude(grav + 0.01) decor_trait();
    }
    // congé à 45° entre le fond et les parois (2 mm)
    difference() {
        translate([ep - 0.01, ep - 0.01, ep - 0.01]) cube([int[0] + 0.02, int[1] + 0.02, 2]);
        tronc([int[0] - 4, int[1] - 4], ep - 0.02, [int[0] + 0.04, int[1] + 0.04], ep + 2.01);
    }
    // colonnes d'angle (du fond au cadre) : avant-trous des vis du cadre (vertical) et des pieds (horizontaux)
    difference() {
        aux_angles() translate([0, 0, ep - 0.01]) linear_extrude(z_cadre - ep + 0.01)
            polygon([[ep - 0.01, ep - 0.01], [ep + colonne, ep - 0.01], [ep - 0.01, ep + colonne]]);
        aux_angles() {
            translate([ep + vis_cadre, ep + vis_cadre, z_cadre - 6.5]) cylinder(d = avant_trou, h = 7, $fn = 16);
            translate([vis_pied[0][0], -1, vis_pied[0][1]]) rotate([-90, 0, 0]) cylinder(d = avant_trou, h = ep + 6.5, $fn = 16);
            translate([-1, vis_pied[1][0], vis_pied[1][1]]) rotate([0, 90, 0]) cylinder(d = avant_trou, h = ep + 6.5, $fn = 16);
        }
    }
    // rebords du plexi : dessus à 10 mm du fond, dessous à 45° (sans support)
    difference() {
        translate([ep - 0.01, ep - 0.01, z_plexi - rebord]) cube([int[0] + 0.02, int[1] + 0.02, rebord]);
        tronc([int[0] + 0.04, int[1] + 0.04], z_plexi - rebord - 0.01, [int[0] - 2 * rebord, int[1] - 2 * rebord], z_plexi);
        translate([ep + rebord, ep + rebord, z_plexi - rebord - 1]) cube([int[0] - 2 * rebord, int[1] - 2 * rebord, rebord + 2]);
    }
}

// ---------------------------------------------------------------- pied d'angle (repère monté)
// Coin extérieur du rebord du refuge en (0, 0), rebord en x > 0, y > 0, son dessus à z = 0. Le corps est en
// x ≥ cx (cx = 1 : 179 centré sur 181), y ≥ −0,5, z de 11 à 34. Cornière en L de 3 mm de z = −11 à 34 (branches de
// 26 mm), cale de 1,5 mm contre le bout du corps (côté x), bloc d'angle de 0 à 11 (posé sur le rebord, porte le
// corps), 2 vis fraisées (branche y et branche x avec la cale) dans les colonnes d'angle du corps. Imprimé couché
// sur la face extérieure de la branche y.
cx = (refuge[0] - L) / 2;               // bout du corps par rapport à l'extérieur du rebord
cy = -(W - refuge[1]) / 2;              // flanc du corps
xi = -jeu_refuge;                       // face intérieure de la branche x (contre le rebord)
yi = cy - 0.2;                          // face intérieure de la branche y (contre le corps)
z_haut = z_bas + h_paroi;
module pied() {
    difference() {
        union() {
            // cornière
            translate([0, 0, -pied_bas]) linear_extrude(pied_bas + z_haut) difference() {
                translate([xi - pied_ep, yi - pied_ep]) rect_arrondi([coin + pied_ep, coin + pied_ep], 3);
                translate([xi, yi]) square(coin + pied_ep + 1);
            }
            // cale contre le bout du corps
            translate([xi - 0.01, yi - 0.01, z_bas]) cube([cx - xi + 0.01 - 0.2, coin + 0.01, h_paroi]);
            // bloc d'angle : posé sur le rebord, porte le corps
            linear_extrude(z_bas) polygon([[xi - 0.01, yi - 0.01], [xi + bloc, yi - 0.01], [xi - 0.01, yi + bloc]]);
        }
        // vis fraisées : branche y (flanc du corps), branche x et cale (bout du corps)
        translate([cx + vis_pied[0][0], yi - pied_ep, z_haut - vis_pied[0][1]]) rotate([-90, 0, 0]) passage_fraise(pied_ep + 0.5);
        translate([xi - pied_ep, cy + vis_pied[1][0], z_haut - vis_pied[1][1]]) rotate([0, 90, 0]) passage_fraise(cx - xi + pied_ep + 0.5);
        // entrée chanfreinée sur le rebord (bas, côté intérieur)
        hull() {
            translate([xi, yi, -pied_bas + 1]) cube([coin, coin, 0.01]);
            translate([xi - 1, yi - 1, -pied_bas - 0.01]) cube([coin + 1, coin + 1, 0.01]);
        }
        // bulles gravées sur la face extérieure de la branche y (face sur le plateau)
        for (b = [[8, 6, 4], [13, 12, 3], [9, 17, 2.4]]) translate([cx + b[0], yi - pied_ep - 0.01, -pied_bas + 2 + b[1]]) rotate([-90, 0, 0]) cylinder(d = b[2], h = 0.6, $fn = 24);
    }
}

// fente verticale à travers une paroi (normale n = x ou y), haut en pointe à 45° (sans support)
module fente_3d(e, n) {
    module profil() hull() { translate([-fente[0] / 2, 0]) square([fente[0], fente[1]]); translate([0, fente[1] + fente[0] / 2]) circle(d = 0.01); }
    if (n[0] == 1) translate([0, 0, 0]) rotate([90, 0, 90]) linear_extrude(e) profil();
    else translate([0, e, 0]) rotate([90, 0, 0]) linear_extrude(e) profil();
}

// ---------------------------------------------------------------- cadre du plexi (imprimé à plat)
// anneau de 7 mm qui appuie le plexi sur les rebords et cache sa tranche ; vissé dans les angles sur les colonnes
// du corps (4 vis fraisées côté vu) ; arête intérieure chanfreinée côté vu
cadre_ext = [int[0] - 2 * jeu_cadre, int[1] - 2 * jeu_cadre];
module cadre() translate([-(L - cadre_ext[0]) / 2, -(W - cadre_ext[1]) / 2, 0]) cadre_place();
// dans le repère du couvercle (x, y), face vue à z = 0
module cadre_place() {
    ext = cadre_ext;
    difference() {
        translate([(L - ext[0]) / 2, (W - ext[1]) / 2, 0]) cube([ext[0], ext[1], cadre_ep]);
        // ouverture, chanfrein de 1,5 mm côté vu (face au plateau = face vue une fois monté)
        tronc([ext[0] - 2 * cadre_l + 3, ext[1] - 2 * cadre_l + 3], -0.01, [ext[0] - 2 * cadre_l, ext[1] - 2 * cadre_l], 1.5);
        translate([(L - ext[0]) / 2 + cadre_l, (W - ext[1]) / 2 + cadre_l, -1]) cube([ext[0] - 2 * cadre_l, ext[1] - 2 * cadre_l, cadre_ep + 2]);
        // vis dans les angles, fraisées côté vu
        aux_angles() translate([ep + vis_cadre, ep + vis_cadre, 0]) passage_fraise(cadre_ep);
    }
}

// ---------------------------------------------------------------- capot du ventilateur (posé sur le dessus, z = 0)
// carré de 66,8 au-dessus du ventilateur (1 mm de jeu de chaque côté, 2 mm au-dessus), grille de soufflage, poisson-clown gravé sur le moyeu ; 4 bossages aux coins
// (hors du ventilateur) avec avant-trous : 4 vis fraisées passées de l'intérieur du couvercle (côté LED) ; le
// ventilateur est pris entre le couvercle et le capot. Imprimé dessus sur le plateau.
module capot() {
    h = vent[1] + jeu_vent;
    difference() {
        union() {
            translate([-capot_ext / 2, -capot_ext / 2, 0]) linear_extrude(h + capot_dessus) rect_arrondi([capot_ext, capot_ext], 4);
            aux_coins_capot() cylinder(d = 9.6, h = h + capot_dessus);
        }
        translate([-capot_int / 2, -capot_int / 2, -1]) cube([capot_int, capot_int, h + 1]);
        translate([0, 0, h - 1]) linear_extrude(capot_dessus + 2) grille_2d(grille_r[0], grille_r[1]);
        translate([0, 0, h + capot_dessus - grav]) linear_extrude(grav + 0.01) mirror([1, 0]) poisson(18);
        aux_coins_capot() translate([0, 0, -1]) cylinder(d = avant_trou, h = 10, $fn = 16);   // M2 × 10 : 7 mm dans le bossage
    }
}

// ---------------------------------------------------------------- boîtier de soudure (posé sur le dessus, z = 0)
module boitier() {
    difference() {
        union() {
            difference() {
                translate([-boite[0] / 2, -boite[1] / 2, 0]) linear_extrude(boite[2]) rect_arrondi([boite[0], boite[1]], 3);
                translate([-cav_b[0] / 2, -cav_b[1] / 2, fond_b]) linear_extrude(boite[2]) rect_arrondi(cav_b, 1);
            }
            for (y = vis_boite_y) translate([0, y, fond_b - 0.01]) cylinder(d = plot_b[0], h = plot_b[1] + 0.01);   // plots des vis
        }
        translate([0, fils_y, -1]) cylinder(d = trou_fils, h = fond_b + 2);
        for (y = vis_boite_y) translate([0, y, -1]) cylinder(d = avant_trou, h = fond_b + plot_b[1] + 0.5, $fn = 16);   // M2 × 10 : 7 mm
        // poisson-clown gravé sur le flanc côté capot
        translate([boite[0] / 2 - grav, 0, boite[2] / 2]) rotate([90, 0, 90]) linear_extrude(grav + 0.01) poisson(26);
    }
}

// capuchon : couvre la cavité, rebord creux qui y entre, embase GX-12 (bossage dessous), poisson gravé sur le dessus
module capuchon() {
    e = 2; reb = [1.2, 3];
    difference() {
        union() {
            translate([0, gx_y, -gx_bossage[1]]) cylinder(d = gx_bossage[0], h = gx_bossage[1] + 0.01);
            translate([-boite[0] / 2, -boite[1] / 2, 0]) linear_extrude(e) rect_arrondi([boite[0], boite[1]], 3);
            translate([0, 0, -reb[1]]) linear_extrude(reb[1] + 0.01) difference() {
                translate([-cav_b[0] / 2 + jeu, -cav_b[1] / 2 + jeu]) rect_arrondi([cav_b[0] - 2 * jeu, cav_b[1] - 2 * jeu], 0.8);
                translate([-cav_b[0] / 2 + jeu + reb[0], -cav_b[1] / 2 + jeu + reb[0]]) square([cav_b[0] - 2 * jeu - 2 * reb[0], cav_b[1] - 2 * jeu - 2 * reb[0]]);
            }
        }
        translate([0, gx_y, -gx_bossage[1] - 1]) cylinder(d = gx_trou, h = e + gx_bossage[1] + 2);
        translate([0, 18, e - grav]) linear_extrude(grav + 0.01) rotate(90) poisson(18);
    }
}

module pied_a_plat() rotate([90, 0, 0]) translate([0, -(yi - pied_ep), 0]) pied();

// ---------------------------------------------------------------- vue d'ensemble (montée : dessus en haut)
// corps du repère d'impression au repère monté : x = cx + L − x', y = cy + y', z = z_haut − z'
module au_monte() translate([cx + L, cy, z_haut]) rotate([0, 180, 0]) children();
// position monté d'un point (u, v) de la vue de dessus
module sur_dessus(uv) translate([cx + uv[0], cy + uv[1], z_haut]) children();
module aux_pieds() for (mx = [0, 1], my = [0, 1]) translate([mx * refuge[0], my * refuge[1], 0]) mirror([mx, 0, 0]) mirror([0, my, 0]) children();
// cadre en place dans le repère d'impression du corps (face vue côté ouvert)
module cadre_monte() translate([0, 0, z_cadre + cadre_ep]) mirror([0, 0, 1]) cadre_place();
module plexi_fantome() color([0.75, 0.9, 1, 0.45]) au_monte() translate([(L - plexi[0]) / 2, (W - plexi[1]) / 2, z_plexi]) linear_extrude(plexi_ep)
    polygon([[coupe_plexi, 0], [plexi[0] - coupe_plexi, 0], [plexi[0], coupe_plexi], [plexi[0], plexi[1] - coupe_plexi],
             [plexi[0] - coupe_plexi, plexi[1]], [coupe_plexi, plexi[1]], [0, plexi[1] - coupe_plexi], [0, coupe_plexi]]);
module ventilateur_fantome() color([0.35, 0.35, 0.38]) difference() {
    translate([-vent[0] / 2, -vent[0] / 2, 0]) cube([vent[0], vent[0], vent[1]]);
    translate([0, 0, -1]) cylinder(d = vent[0] - 4, h = vent[1] + 2);
}
// haut du refuge schématique : vitres de 5 mm, rebord de 10 mm (épaisseur supposée 5 mm)
module refuge_fantome() color([0.7, 0.85, 0.9, 0.35]) difference() {
    translate([0, 0, -60]) cube([refuge[0], refuge[1], 60]);
    translate([10, 10, -61]) cube([refuge[0] - 20, refuge[1] - 20, 62]);
}
module ensemble() {
    noir = [0.15, 0.15, 0.17]; rouge = [0.75, 0.1, 0.1];
    refuge_fantome();
    au_monte() { color(noir) corps(); color(rouge) cadre_monte(); }
    plexi_fantome();
    color(rouge) aux_pieds() pied();
    sur_dessus(vent_uv) { ventilateur_fantome(); color(rouge) capot(); }
    sur_dessus(boite_uv) {
        color(noir) boitier();
        color(rouge) translate([0, 0, boite[2]]) capuchon();
    }
}

if (piece == "corps") corps();
else if (piece == "pied") pied_a_plat();
// les 4 pieds : 2 droits, 2 en miroir (coins opposés), couchés sur la face extérieure de la branche y
else if (piece == "pieds") for (i = [0 : 3]) translate([(i % 2) * 40, floor(i / 2) * 52, 0]) if (i < 2) pied_a_plat(); else mirror([1, 0, 0]) translate([-28, 0, 0]) pied_a_plat();
else if (piece == "cadre") cadre();
else if (piece == "capot") rotate([180, 0, 0]) translate([0, 0, -(vent[1] + jeu_vent + capot_dessus)]) capot();
else if (piece == "boitier") boitier();
else if (piece == "capuchon") rotate([180, 0, 0]) translate([0, 0, -2]) capuchon();
else if (piece == "tout") ensemble();

// ---------------------------------------------------------------- vérifications
assert(boite[2] - fond_b - gx_bossage[1] >= gx_derriere, "cavité trop basse sous l'embase GX-12");
assert(abs(gx_y) + gx_bossage[0] / 2 < cav_b[1] / 2 - jeu - 1.2 && gx_bossage[0] / 2 < cav_b[0] / 2 - jeu - 1.2, "bossage de l'embase sur le rebord du capuchon");
assert(vis_boite_y[1] - 4.5 > fils_y + trou_fils / 2, "plot de vis du boîtier sur le trou des fils");
assert(boite_uv[0] - boite[0] / 2 >= ep + rebord + 1, "boîtier sur les rebords");
assert(vent_uv[0] - vis_capot_xy - 4.8 > boite_uv[0] + boite[0] / 2 + 2, "capot du ventilateur contre le boîtier de soudure");
assert(vent_uv[0] + vis_capot_xy + 4.8 < L - ep - rebord - 1 && vent_uv[1] - vis_capot_xy - 4.8 > ep + rebord + 1 && vent_uv[1] + vis_capot_xy + 4.8 < W - ep - rebord - 1, "bossages du capot sur les rebords ou hors du dessus");
assert(vis_capot_xy - fraisure / 2 > vent[0] / 2 + 0.5 && vis_capot_xy - 4.8 < capot_ext / 2, "vis du capot dans le ventilateur ou bossages détachés du capot");
assert(abs(vis_boite_y[0]) + plot_b[0] / 2 < cav_b[1] / 2 && abs(vis_boite_y[0]) - plot_b[0] / 2 > abs(gx_y) + 8, "plot de vis du boîtier contre la paroi ou l'embase");
// colonnes d'angle : hors des fentes, vis du cadre sous le cadre et dans la colonne, vis des pieds dans la colonne
assert(ep + colonne < coin + 4 - fente[0], "colonne d'angle sur une fente d'aération");
assert(vis_cadre + fraisure / 2 < jeu_cadre + cadre_l - 1.5 && vis_cadre - fraisure / 2 > jeu_cadre + 0.3, "fraisure du cadre hors de sa face plate");
assert(colonne - 2 * vis_cadre > 2 * (avant_trou / 2 + 1.5) * sqrt(2) / 2 * 2, "vis du cadre trop près du bord de la colonne");
for (v = vis_pied) assert(v[0] - ep + 1 < colonne - 4 && v[1] > ep + 2 && v[1] < z_cadre - 2, "vis du pied hors de la colonne");
assert(abs(vis_pied[0][1] - vis_pied[1][1]) >= 3, "vis des pieds qui se croisent");
assert(2 * (jeu_plexi + coupe_plexi) / sqrt(2) > (colonne + 0.5) * sqrt(2), "coins du plexi pas assez coupés pour les colonnes");
assert(grille_r[1] < vent[0] / 2 - 1, "grille plus grande que le ventilateur");
assert(fente_z + fente[1] + fente[0] / 2 <= z_plexi - rebord, "fentes d'aération sous le plexi");
assert(z_cadre + cadre_ep + 1 < h_paroi, "cadre plus haut que les parois");
assert(cadre_l > rebord + jeu_plexi + 1, "cadre trop étroit pour cacher la tranche du plexi");
assert(L <= 179 && W <= 179, "corps plus grand que le plateau");
assert(cx > xi + 0.5, "cale du pied trop mince");
assert(coin + 4 <= fente_pas + coin + 4 && coin + pied_ep < 40, "branches des pieds");
assert(bloc - 0.5 > 10, "bloc d'angle plus étroit que le rebord du refuge");
