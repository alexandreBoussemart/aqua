// Nourrisseur automatique MyReefPi, à imprimer en 3D : distribution par DISQUE DOSEUR à alvéoles (très petites
// quantités, de l'ordre de 0,05 à 0,1 ml par alvéole), moteur 12 V à réducteur N20.
//
// Version EXTÉRIEURE : tout le nourrisseur est hors de l'aquarium, côté pièce, au-dessus du haut de la vitre ;
// seul le bout d'un tube de descente incliné passe au-dessus de l'eau (moins d'humidité dans la nourriture).
//
//   forme d'œuf posé sur sa pointe : dessous du socle arrondi, trémie et couvercle en demi-ellipse, le plus large au
//   joint (verrou quart de tour, bague de prise rouge) ; décor récifal en relief sur l'avant
//   trémie (réserve ≈ 53 ml, fond en entonnoir vers une fenêtre au-dessus des alvéoles)
//   disque doseur (12 alvéoles traversantes) qui tourne à plat sur la sole du socle, entraîné par l'axe du moteur
//   les alvéoles se remplissent sous la fenêtre, le bord de la fenêtre arase, et elles se vident à l'opposé (180°)
//   dans le trou de chute, prolongé par le tube de la potence (50°) qui passe au-dessus de la vitre.
//   couvercle en dôme rouge avec chambre à dessiccant (fond ajouré) et capuchon amovible au poisson-clown.
//
// Moteur : N20 (GA12-N20) 12 V, 10 tr/min (réduction ≈ 1:1000), axe en D de 3 mm × 10 mm. 1 tour = 6 s,
// 12 alvéoles ⇒ 1 alvéole toutes les 0,5 s = la plus petite portion réglable dans l'appli (page Nourrissage).
// Il tourne dans les deux sens : le sens de branchement est indifférent.
//
// Repère : z = 0 sous la sole du socle, axe du moteur en x = y = 0 ; l'aquarium est du côté x < 0.
// Pièces : piece = "socle" | "potence" | "disque" | "tremie" | "couvercle" | "capuchon" | "bouchon"
//          | "tout" (ensemble monté) | "eclate" | "coupe"
//   vitre = 8 ou 10 (épaisseur de la vitre, pince de la potence), poche_d = 5 (disque standard) ou 3.5 (disque fin)
//   variante = "poissons" (capuchon au poisson-clown) ou "coraux" (2e nourrisseur, nourriture des coraux en poudre :
//   corail en relief sur le capuchon et corail gravé sur le socle à côté des cadenas, pour ne pas confondre les deux socles)
// Rendu : make impression-3d → impression-3d/feeder/stl/

use <../boitier-myreefpi/decor.scad>   // acropora, cerveau, gorgone, algue, poisson_clown, bulles

piece = "tout";
vitre = 8;              // épaisseur de la vitre de l'aquarium (8 ou 10 mm)
poche_d = 5;            // diamètre des alvéoles : 5 (≈ 0,12 ml) ou 3.5 (≈ 0,06 ml)
variante = "poissons";  // "poissons" ou "coraux" (marques du nourrisseur des coraux)

$fn = 96;
noir = "#1E1E1E";
rouge = "#C81E1E";

/* [Moteur N20] */
n20 = [12, 10];         // section du réducteur et du moteur (moteur rond Ø 12 à méplats de 10)
n20_long = 26;          // longueur réducteur + moteur sans l'axe ni les cosses (12 × 26 annoncé par le vendeur ; 24 à 27 selon la réduction)
cosses = 2.5;           // cosses à l'arrière
axe_d = 3; axe_plat = 2.5; axe_l = 10;
bossage = [6, 1];       // bague de l'axe sur la face du réducteur (logement Ø × profondeur)

/* [Disque doseur] */
disque_d = 49.4;        // 0,7 mm de jeu de chaque côté dans le logement Ø 50,8
disque_ep = 5.6;        // 28 couches de 0,2 mm (6,2 avant le 2026-12-16 : disques réimprimés plus fins)
poches_r = 17;          // rayon des alvéoles
poches_n = 12;
moyeu_prof = 5.5;       // trou en D borgne (l'axe dépasse de 5 mm au-dessus de la sole)

/* [Socle] */
sole = 5;               // sous le disque (l'axe de 10 mm : 5 dans la sole, 5 dans le disque)
logement_d = 50.8;      // logement du disque (le même que sur les socles déjà imprimés)
jeu_dessus = 1.2;       // entre le disque et le dessous de la trémie (0,6 avec le disque de 6,2 : socle inchangé)
socle_d = 62;
socle_h = sole + disque_ep + jeu_dessus;       // 11,8 : la trémie repose sur le bord (cotes sur des couches de 0,2 mm)
bas = -(n20_long + cosses + 1.5);              // dessous du socle (cosses et soudures dans le bouchon)
cable_d = 5;            // sortie du câble du moteur (2 fils ou câble Ø ≤ 4,5), côté pièce
chute_d = 8;            // trou de chute et tube de descente

/* [Potence : pince sur la vitre + tube de descente] */
angle_chute = 50;       // pente du tube (° sous l'horizontale) : les granulés glissent, imprimable sans support
tube_d = 16;
embout = [13, 5.5, 8];  // embout de la potence collé dans le socle : Ø, méplat (du centre), longueur
jeu_embout = 0.3;
x_ext = -26;            // face extérieure (côté pièce) de la vitre : sous le bord du socle
z_vitre = -36;          // haut de la vitre, sous la sole du socle (le dessous du moteur reste 4 mm au-dessus)
pince_l = 22;           // largeur de la pince
pince_ep = 3;           // épaisseur des jambes
bras_h = 7;             // épaisseur du bras qui repose sur le chant de la vitre
jambe = 25;             // longueur des jambes sous le haut de la vitre
jeu_vitre = 0.4;
serrage = 0.3;          // bourrelet de la jambe côté pièce : serre la vitre de 0,3 mm

/* [Trémie en œuf] */
// Repère « œuf » : demi-ellipse de rayon oeuf_r et de demi-hauteur oeuf_h au-dessus du joint (bas du manchon) ;
// en dessous, le socle descend droit puis s'arrondit (congé) en cône à 45° jusqu'au logement du moteur.
oeuf_r = 37.5;          // rayon au joint (Ø 75), le plus large
oeuf_h = 72;            // demi-hauteur de l'ellipse
tremie_haut = 50;       // haut de la trémie au-dessus du joint
oeuf_haut = 63.5;         // dessus du couvercle au-dessus du joint (dôme ≤ 45° jusque-là)
socle_rb = 15.5;        // rayon du dessous du socle (autour du logement du moteur)
conge = 8;              // congé entre le cône à 45° et le flanc droit
jeu_joint = 0.5;        // entre le bas du manchon et l'épaulement du socle (ligne de joint)
paroi = 2.4;            // paroi de la réserve (à l'horizontale)
jupe = 10;              // manchon qui descend autour du socle, d'un seul tenant avec la paroi de la trémie
jeu_jupe = 0.4;         // jeu du manchon autour du socle (de chaque côté)
anneau_h = 9;           // bague de prise au bas de la trémie : changement de filament (rouge) pour les 9 derniers mm
cannelures = 48;        // cannelures creuses de la bague (Ø 4), sauf autour de l'index
relief_ep = 0.8;        // relief du décor récifal

/* [Verrou quart de tour (baïonnette)] */
// 3 ergots sur le socle, 3 rainures en L dans le manchon de la trémie : on pose la trémie (ergots dans les entrées),
// on tourne dans le sens des aiguilles d'une montre (vu de dessus) jusqu'au clic. Le fond des rainures monte en
// rampe : il plaque la trémie sur le bord du socle (le rebord du manchon sous les rainures fait ressort).
ergots_a = [90, 210, 330];   // angles des ergots (verrouillé) ; le premier est plus large : un seul sens de pose
ergots_l = [12, 9, 9];       // largeur des ergots (mm, sur le pourtour du socle)
ergot_saillie = 2.5;         // dépasse du socle de 2,5 mm
ergot_haut = 8.4;            // dessus des ergots (z du socle)
ergot_flanc = 2;             // partie verticale du bout de l'ergot, dessous à 45° jusqu'au socle
verrou_rot = 35;             // course de rotation (°)
jeu_ergot = 0.4;             // jeu radial et au-dessus des ergots, largeur des entrées en plus de l'ergot (× 2)
verrou_entree = 0.5;         // jeu sous l'ergot à l'entrée de la rainure, réduit par la rampe
verrou_serrage = 0.05;       // serrage sous l'ergot une fois verrouillé
verrou_cran = 0.2;           // bosse sous chaque ergot, qui tombe dans un creux du fond de rainure à la fin (clic)
cran_l = 1.6;                // largeur de la bosse (mm), près de l'arrière de l'ergot
repere_a = 0;                // côté pièce : index de la trémie, cadenas et flèche du socle
gravure = 0.6;               // profondeur des repères gravés
fenetre_a = 30;         // fenêtre au-dessus des alvéoles : ± 30° autour de 0° (côté pièce)
fenetre_l = 7;

/* [Couvercle en dôme (dessiccant) et capuchon] */
// Le couvercle se pose dans le haut de la trémie : portée plate au bord, portée conique à 45° (centrage), bout
// cylindrique, ergot de détrompage côté aquarium (le poisson du capuchon regarde la pièce).
portee = 0.8;           // portée plate au bord de la trémie
siege = 2;              // hauteur de la portée conique
jeu_couvercle = 0.25;   // jeu radial du couvercle dans la trémie
emboitement = 4;        // bout cylindrique sous la portée conique
detrompeur = [5, 1];    // ergot du couvercle : largeur, saillie
fond = 1.2;             // fond ajouré de la chambre à dessiccant (billes de gel de silice ≥ 2 mm)
fente = [1.5, 3.5];     // fentes du fond : largeur, pas
ouverture_r = 10;       // goulot de la chambre, fermé par le capuchon (méplat : un seul sens)
goulot = 2;
capuchon_bord = 1.2;    // bord droit du capuchon, encastré dans le dessus du couvercle
jeu_capuchon = 0.15;    // jeu radial du goulot et du bord droit du capuchon (il repose sur son cône)
capuchon_haut = 0.4;    // le capuchon dépasse du dessus du couvercle
poisson_l = 26;         // longueur du poisson-clown en relief sur le capuchon
relief = 1.2;           // relief du poisson
relief_bandes = 0.6;    // les bandes blanches ressortent encore de 0,6 mm
corail_l = 24;          // variante coraux : hauteur du corail en relief sur le capuchon (à la place du poisson)
corail_socle_h = 4.6;   // variante coraux : corail gravé sur la bande des cadenas du socle
corail_socle_a = 16;    // … à 16° de l'index, côté opposé au cadenas fermé

// ---------------------------------------------------------------- dérivés
r_jupe = socle_d / 2 + jeu_jupe;                   // alésage du manchon
r_ergot = socle_d / 2 + ergot_saillie;             // bout des ergots
r_rainure = r_ergot + jeu_ergot;                   // fond des rainures
z_ergot_bas = ergot_haut - ergot_flanc - ergot_saillie;   // dessous de l'ergot contre le socle
x_int = x_ext - jeu_vitre - vitre;                 // face intérieure de la vitre (côté eau)
x_jambe = x_int - pince_ep;                        // face côté eau de la jambe intérieure
S = [-poches_r, 0, 0];                             // départ du tube, sous le trou de chute
dir = [-cos(angle_chute), 0, -sin(angle_chute)];   // vers l'aquarium, vers le bas
function axe(t) = S + t * dir;

// œuf (repère du socle) : au-dessus du joint, demi-ellipse ; en dessous, profil du socle
z_joint = socle_h - jupe;                          // bas du manchon de la trémie
z_epaule = z_joint - jeu_joint;                    // épaulement du socle
z_conge = bas + (oeuf_r - socle_rb - conge / 2);   // fin du cône à 45°
z_reperes = (z_conge + conge + z_epaule) / 2 - 0.3;   // milieu de la bande droite (cadenas)
function r_oeuf(z) = oeuf_r * sqrt(max(0, 1 - pow((z - z_joint) / oeuf_h, 2)));
function r_dessous(z) = z <= z_conge ? socle_rb + (z - bas)
    : z <= z_conge + conge ? socle_rb + (z_conge - bas) + (z - z_conge) - pow(z - z_conge, 2) / (2 * conge) : oeuf_r;
zt_haut = z_joint + tremie_haut - socle_h;         // haut de la trémie (repère de la trémie : z = 0 sur le socle)
f_t = function (z) r_oeuf(z + socle_h);            // rayon de la trémie
c_haut = oeuf_haut - tremie_haut;                  // dessus du couvercle (repère du couvercle : z = 0 en haut de la trémie)
f_c = function (z) r_oeuf(z + socle_h + zt_haut);
r_siege = f_c(0) - portee;                         // haut de la portée conique
r_alesage = r_siege - siege;                       // bout cylindrique du couvercle (alésage de la trémie)
r_bout = r_alesage - jeu_couvercle;
z_bout = -siege - emboitement;                     // dessous du couvercle (fond de la chambre)
r_cap = f_c(c_haut) - 1.2;                         // logement du capuchon
z_cone_cap = c_haut - capuchon_bord - (r_cap - ouverture_r);   // bas du cône du capuchon = haut du goulot
z_chambre = z_cone_cap - goulot;                   // plafond de la chambre (sommet de son cône à 45°)
fenetre_loin = poches_r * cos(fenetre_a) - fenetre_l / 2;   // bord de la fenêtre le plus près de l'axe
// sortie de l'axe du tube sur le dessous du socle (plan y = 0), par dichotomie
function dedans(t) = r_dessous(axe(t)[2]) + axe(t)[0];
function dicho(a, b, n = 40) = let (m = (a + b) / 2) n == 0 ? m : dedans(m) > 0 ? dicho(m, b, n - 1) : dicho(a, m, n - 1);
t_sortie = dicho(0, 60);
t_jambe = (-x_jambe - poches_r) / cos(angle_chute);   // l'axe au-dessus de la jambe intérieure

// volume de révolution du profil r = f(z) (+ d), de z0 à z1
function profil(f, z0, z1, d = 0, n = 48) = [for (i = [0 : n]) let (z = z0 + (z1 - z0) * i / n) [max(0.01, f(z) + d), z]];
module solide(f, z0, z1, d = 0, n = 48) rotate_extrude($fn = 160) polygon(concat([[0, z0]], profil(f, z0, z1, d, n), [[0, z1]]));

// le long de l'axe du tube : z local = dir, x local = côté haut (méplat de l'embout)
module long_axe(t0) translate(axe(t0)) rotate([0, -(90 + angle_chute), 0]) children();
module embout_2d(d) intersection() { circle(d = d); translate([-d, -d]) square([d + embout[1] + (d - embout[0]) / 2, 2 * d]); }

// ---------------------------------------------------------------- disque doseur
module trou_d(h) intersection() {
    cylinder(d = axe_d + 0.2, h = h);
    translate([-axe_d, -axe_d, 0]) cube([axe_d + (axe_plat - axe_d / 2) + 0.1, 2 * axe_d, h]);
}

module disque(pd = poche_d) {
    difference() {
        // chanfrein de 0,4 mm sous le bord : compense l'écrasement de la première couche (patte d'éléphant)
        hull() { cylinder(d = disque_d - 0.8, h = 0.4); translate([0, 0, 0.4]) cylinder(d = disque_d, h = disque_ep - 0.4); }
        for (i = [0 : poches_n - 1]) rotate(i * 360 / poches_n) translate([poches_r, 0, -1]) {
            cylinder(d = pd, h = disque_ep + 2);
            translate([0, 0, 1 + disque_ep - 0.6]) cylinder(d1 = pd, d2 = pd + 1.2, h = 0.61);   // entrée chanfreinée
        }
        translate([0, 0, -0.01]) trou_d(moyeu_prof);
        // repère du diamètre des alvéoles, gravé dessous
        translate([0, -9, -0.01]) mirror([1, 0, 0]) linear_extrude(0.6)
            text(str("Ø", pd), size = 4, font = "DejaVu Sans:style=Bold", halign = "center", valign = "center");
    }
}

// ---------------------------------------------------------------- socle
module fenetre_2d() hull() for (a = [-fenetre_a, 0, fenetre_a]) rotate(a) translate([poches_r, 0]) circle(d = fenetre_l);

// volume extérieur du socle : cylindre sous le manchon, épaulement au joint, flanc droit, congé et cône à 45°
module socle_exterieur() {
    // bord du haut chanfreiné : guide le manchon de la trémie
    hull() { cylinder(d = socle_d, h = socle_h - 0.6); cylinder(d = socle_d - 1.2, h = socle_h); }
    rotate_extrude($fn = 160) polygon(concat([[0, bas]], profil(function (z) r_dessous(z), bas, z_epaule - 0.4, 0, 60),
                                             [[oeuf_r - 0.4, z_epaule], [0, z_epaule]]));
}

// ---------------------------------------------------------------- repères gravés du verrou
// gravure à plat sur un cylindre de rayon r, à l'angle a, centrée en z (2D : x vers la droite vu de dehors, y en haut)
module sur_cylindre(r, a, z) rotate(a) translate([r - gravure, 0, z]) rotate([90, 0, 90]) linear_extrude(gravure + 2) children();

module cadenas_2d(ouvert) {
    translate([-2.2, -3]) offset(r = 0.5) offset(delta = -0.5) square([4.4, 3.1]);   // corps
    translate([0, ouvert ? 1.3 : 0]) {                                                // anse
        translate([0, 1]) difference() { circle(r = 1.65, $fn = 32); circle(r = 0.9, $fn = 32); translate([-2, -2]) square([4, 2]); }
        translate([-1.65, ouvert ? -0.3 : -0.2]) square([0.75, ouvert ? 1.5 : 1.4]);
        if (ouvert) translate([0.9, 0.4]) square([0.75, 0.6]);
        else translate([0.9, -0.2]) square([0.75, 1.4]);
    }
}
module trou_serrure_2d() translate([0, -1.6]) { circle(d = 1, $fn = 16); translate([-0.3, -0.9]) square([0.6, 0.9]); }

// sur le flanc droit du socle, côté pièce : cadenas ouvert où arrive l'index à la pose, cadenas fermé en position
// verrouillée, flèche de l'un à l'autre (sens des aiguilles d'une montre vu de dessus)
module reperes_socle() {
    r = oeuf_r; z = z_reperes; k = 0.75;
    sur_cylindre(r, repere_a + verrou_rot, z) scale(k) translate([0, -0.4]) difference() { cadenas_2d(true); trou_serrure_2d(); }
    sur_cylindre(r, repere_a, z) scale(k) translate([0, 0.3]) difference() { cadenas_2d(false); trou_serrure_2d(); }
    a1 = repere_a + deg(3.6, r); a2 = repere_a + verrou_rot - deg(3.2, r);
    translate([0, 0, z - 0.35]) rotate(a1 + deg(1.5, r)) rotate_extrude(angle = a2 - a1 - deg(1.5, r), $fn = 360)
        translate([r - gravure, 0]) square([gravure + 1, 0.7]);
    sur_cylindre(r, a1, z) polygon([[-0.8, 0], [1, 1.1], [1, -1.1]]);
    // nourrisseur des coraux : petit corail gravé de l'autre côté du cadenas ouvert (socle à brancher sur « CORAUX »)
    if (variante == "coraux") sur_cylindre(r, repere_a - corail_socle_a, z) corail_2d(corail_socle_h, 0.7);
}

// corail branchu (dessin sur 24 unités de haut, centré), h = hauteur en mm, w = largeur des branches
corail_branches = [[[0, -12], [0, -4]], [[0, -4], [-6, 3]], [[-6, 3], [-8, 10]], [[-6, 3], [-2, 9]],
                   [[0, -4], [5, 1]], [[5, 1], [3, 9]], [[5, 1], [9, 6]], [[0, -7], [-7, -3]]];
corail_bouts = [[-8, 10], [-2, 9], [3, 9], [9, 6], [-7, -3]];
module corail_2d(h, w = 2.2) let (k = h / 24) {
    for (b = corail_branches) trait(b * k, w);
    for (c = corail_bouts) translate(c * k) circle(d = w * 1.5, $fn = 24);
    translate([0, -12 * k]) scale([4 * k, 1]) circle(d = w, $fn = 24);   // pied
}

// index de la trémie : triangle gravé pointé vers le bas, au bas de la bague
module index_tremie() sur_cylindre(oeuf_r, repere_a, -jupe + 0.6) polygon([[0, 0], [-2, 3.3], [2, 3.3]]);

// cannelures creuses de la bague de prise (rien en surplomb à l'envers : elles finissent sur un fond plat)
module cannelures() for (i = [0 : cannelures - 1]) let (a = i * 360 / cannelures)
    if (abs(((a - repere_a + 540) % 360) - 180) > 8) rotate(a) translate([oeuf_r + 1.2, 0, -jupe - 1]) cylinder(r = 2, h = anneau_h + 1, $fn = 24);

// décor récifal en relief sur l'avant de la trémie (modules de boitier-myreefpi/decor.scad)
module scene_recif() {
    acropora(0.17); translate([13, 0]) cerveau(0.15, 0); translate([25, 0]) gorgone(0.16);
    translate([39, 0]) algue(0.17); translate([4, 26]) poisson_clown(26, 0);
    bulles([[36, 32, 2.6], [40, 38, 3.2], [36, 44, 2.2], [41, 49, 1.8]], 0);
}
module recif() intersection() {
    difference() { solide(f_t, -jupe + anneau_h + 2, zt_haut - 3, relief_ep); solide(f_t, -jupe + anneau_h + 1, zt_haut - 2, -0.5); }
    rotate(repere_a) rotate([90, 0, 90]) translate([-19, -jupe + anneau_h + 2, 10]) linear_extrude(40) scale(0.82) scene_recif();
}

module socle() {
    difference() {
        socle_exterieur();
        // logement du disque
        translate([0, 0, sole]) cylinder(d = logement_d, h = socle_h);
        // axe et bague du réducteur
        translate([0, 0, -1]) cylinder(d = 4.5, h = sole + 2);
        translate([0, 0, -0.01]) cylinder(d = bossage[0], h = bossage[1] + 0.01);
        // logement du moteur, ouvert en dessous (fermé par le bouchon)
        translate([-(n20[0] + 0.4) / 2, -(n20[1] + 0.4) / 2, bas - 1]) cube([n20[0] + 0.4, n20[1] + 0.4, -bas + 1]);
        // sortie du câble : trou Ø 5 (en goutte, imprimable) du fond du logement vers la pièce, derrière les cosses
        translate([0, 0, bas + 2]) rotate([0, 90, 0]) rotate([0, 0, 180]) linear_extrude(socle_d / 2)
            hull() { circle(d = cable_d); translate([cable_d / 2 * 0.7, 0]) square([0.01, cable_d * 0.6], center = true); }
        // trou de chute : vertical à travers la sole, puis incliné vers la prise de la potence
        translate([S[0], 0, -2]) cylinder(d = chute_d, h = sole + 3);
        reperes_socle();
        long_axe(-2) cylinder(d = chute_d, h = t_sortie + 4);
        // prise de l'embout de la potence (méplat en haut : se monte dans un seul sens)
        long_axe(t_sortie - embout[2] - 0.5) linear_extrude(embout[2] + 10) embout_2d(embout[0] + 2 * jeu_embout);
    }
    // ergots du verrou (dessous à 45° : imprimables sans support)
    for (i = [0 : len(ergots_a) - 1]) {
        rotate(ergots_a[i] - deg(ergots_l[i]) / 2) rotate_extrude(angle = deg(ergots_l[i]), $fn = 360) ergot_2d();
        // bosse du cran : tranche de l'ergot descendue de verrou_cran
        hw = deg(ergots_l[i]) / 2;
        rotate(ergots_a[i] + cran_u(hw) - deg(cran_l) / 2) rotate_extrude(angle = deg(cran_l), $fn = 360)
            translate([0, -verrou_cran]) ergot_2d();
    }
}

function deg(l, r = socle_d / 2) = l / r * 180 / PI;   // largeur sur le pourtour du socle → angle

// section (r, z) d'un ergot, repère du socle
module ergot_2d() polygon([[socle_d / 2 - 0.5, z_ergot_bas - 0.5], [socle_d / 2, z_ergot_bas], [r_ergot, ergot_haut - ergot_flanc],
                           [r_ergot, ergot_haut], [socle_d / 2 - 0.5, ergot_haut]]);

// section (r, z) de la rainure : fond parallèle au dessous de l'ergot, décalé de j (> 0 : jeu, < 0 : serrage)
module rainure_2d(j) polygon([[r_jupe - 1, z_ergot_bas - (socle_d / 2 - r_jupe + 1) - j], [r_rainure, z_ergot_bas + (r_rainure - socle_d / 2) - j],
                              [r_rainure, ergot_haut + jeu_ergot], [r_jupe - 1, ergot_haut + jeu_ergot]]);

// jeu entre le fond de la rainure et le dessous de l'ergot à l'angle u (°) compté depuis le milieu de l'ergot
// verrouillé, pour un ergot de demi-largeur hw (°) : rampe de verrou_entree au serrage sur la course, serrage sous
// l'ergot verrouillé, creux sous sa bosse (la bosse frotte en fin de rampe puis tombe dans le creux : clic)
function cran_u(hw) = -hw + deg(1 + cran_l / 2);       // milieu de la bosse (ergot verrouillé)
function verrou_jeu(u, hw) =
    u >= -hw - 0.3 ? (abs(u - cran_u(hw)) <= deg(cran_l / 2 + 0.4) ? -verrou_serrage + verrou_cran + 0.1 : -verrou_serrage) :
    let (t = (u - (-verrou_rot - hw)) / (verrou_rot - 0.3)) verrou_entree - (verrou_entree + verrou_serrage) * max(0, min(1, t));

// rainures en L du manchon, repère du socle (trémie posée)
module rainures() for (i = [0 : len(ergots_a) - 1]) rotate(ergots_a[i]) {
    hw = deg(ergots_l[i]) / 2;
    ew = deg(ergots_l[i] + 2 * jeu_ergot) / 2;
    // entrée verticale, ouverte en bas du manchon
    rotate(-verrou_rot - ew) rotate_extrude(angle = 2 * ew, $fn = 360)
        translate([r_jupe - 1, socle_h - jupe - 1]) square([r_rainure - r_jupe + 1, ergot_haut + jeu_ergot - (socle_h - jupe - 1)]);
    // partie horizontale en tranches de 0,5° : la trace du dessous de l'ergot suit verrou_jeu()
    pas = 0.5;
    for (u = [-verrou_rot - hw : pas : hw + deg(jeu_ergot)]) rotate(u) rotate_extrude(angle = pas + 0.05, $fn = 360)
        rainure_2d(verrou_jeu(u + pas / 2, hw));
}

// ---------------------------------------------------------------- potence : pince sur la vitre + tube de descente
module potence() {
    difference() {
        union() {
            // bras sur le chant de la vitre, relié au tube
            hull() {
                translate([x_jambe, -pince_l / 2, z_vitre]) cube([x_ext + pince_ep - x_jambe, pince_l, bras_h]);
                long_axe(t_sortie - 4) cylinder(d = tube_d, h = t_jambe - t_sortie + 4);   // départ dans le socle (retranché)
            }
            long_axe(t_sortie - 4) cylinder(d = tube_d, h = t_jambe - t_sortie + 4 + 2 * tube_d);
            // jambes de part et d'autre de la vitre
            translate([x_jambe, -pince_l / 2, z_vitre - jambe]) cube([pince_ep, pince_l, jambe + 0.01]);
            translate([x_ext, -pince_l / 2, z_vitre - jambe]) cube([pince_ep, pince_l, jambe + 0.01]);
        }
        socle_exterieur();
        // la vitre
        translate([x_int, -pince_l, z_vitre - jambe - 1]) cube([x_ext - x_int, 2 * pince_l, jambe + 1]);
        // sortie du tube : coupe à 45° qui part du pied de la jambe intérieure (rien ne pend à plus de 45°), ouverture
        // tournée vers le bas et l'eau
        intersection() {
            translate([x_jambe - 100, -50, -150]) cube([100, 100, 200]);
            translate([x_jambe, 0, z_vitre - 2]) rotate([0, 45, 0]) translate([-100, -50, -200]) cube([200, 100, 200]);
        }
        long_axe(t_sortie - embout[2] - 1) cylinder(d = chute_d, h = 200);
    }
    // embout collé dans la prise du socle
    difference() {
        long_axe(t_sortie - embout[2]) linear_extrude(embout[2] + 9) embout_2d(embout[0]);   // + 9 : se termine dans le tube (sinon bout en surplomb)
        long_axe(t_sortie - embout[2] - 1) cylinder(d = chute_d, h = 200);
    }
    // bourrelet de serrage au bas de la jambe côté pièce
    translate([x_ext + 0.01, -pince_l / 2, z_vitre - jambe + 4]) rotate([-90, 0, 0])
        scale([jeu_vitre + serrage, 1]) cylinder(r = 1, h = pince_l, $fn = 24);
}

// ---------------------------------------------------------------- bouchon du moteur
module bouchon() {
    l = n20[0] + 6; w = n20[1] + 6;
    difference() {
        union() {
            translate([-l / 2, -w / 2, -2]) cube([l, w, 2]);
            // nervures qui poussent le moteur contre la sole (sur le bord rond du moteur, hors des cosses)
            for (s = [-1, 1]) translate([s * 5.4 - 0.6, -2.5, 0]) cube([1.2, 5, -bas - n20_long]);
            // ergot de centrage dans le logement
            difference() {
                translate([-(n20[0] - 0.1) / 2, -(n20[1] - 0.1) / 2, 0]) cube([n20[0] - 0.1, n20[1] - 0.1, 1.2]);
                translate([-(n20[0] - 2.6) / 2, -(n20[1] - 2.6) / 2, -1]) cube([n20[0] - 2.6, n20[1] - 2.6, 3]);
            }
        }
    }
}

// ---------------------------------------------------------------- trémie
// Œuf d'un seul tenant : manchon de 10 mm autour du socle (jeu 0,4, entrée chanfreinée, 3 rainures en L du verrou :
// plafond à plat, fond à 45°), bague cannelée, réserve en entonnoir à ≥ 45° vers la fenêtre, alésage du couvercle.
// Imprimée à l'envers (haut sur le plateau) : la paroi extérieure penche de moins de 30°, tout le dedans à ≥ 45°.
module tremie() {
    zb = zt_haut - siege - emboitement - 0.5;      // bas de l'alésage du couvercle
    difference() {
        union() { solide(f_t, -jupe, zt_haut, 0, 60); recif(); }
        // manchon autour du socle, entrée chanfreinée
        translate([0, 0, -jupe - 0.01]) cylinder(r = r_jupe, h = jupe + 0.01);
        translate([0, 0, -jupe - 0.01]) cylinder(r1 = r_jupe + 1, r2 = r_jupe, h = 1);
        translate([0, 0, -socle_h]) rainures();
        index_tremie();
        cannelures();
        // réserve : dans l'œuf (paroi), entonnoir à 45° du côté loin de la fenêtre jusqu'au bas de l'alésage du
        // couvercle (fermé tout autour : le détrompeur bute partout), cône à 45° sous l'alésage
        intersection() {
            solide(f_t, 1.5, zt_haut + 1, -paroi, 40);
            union() {
                intersection() {
                    hull() {
                        translate([0, 0, 1.5]) linear_extrude(0.01) fenetre_2d();
                        translate([0, 0, 1.5 + fenetre_loin + 60]) cylinder(r = 60, h = 0.01);
                    }
                    translate([-100, -100, 0]) cube([200, 200, zb]);
                }
                translate([0, 0, zb]) cylinder(r = r_alesage, h = 20);
                translate([0, 0, zb - r_alesage]) cylinder(r1 = 0, r2 = r_alesage, h = r_alesage + 0.01);
            }
        }
        translate([0, 0, -1]) linear_extrude(3) fenetre_2d();
        // portée conique du couvercle
        translate([0, 0, zt_haut - siege]) cylinder(r1 = r_alesage, r2 = r_siege, h = siege + 0.01);
        // encoche du détrompeur (côté aquarium), fond à 45°
        rotate(repere_a + 180) hull() {
            translate([r_alesage - 1, -(detrompeur[0] + 1) / 2, zb]) cube([detrompeur[1] + 1.5, detrompeur[0] + 1, siege + emboitement + 1]);
            translate([r_alesage - 1, -(detrompeur[0] + 1) / 2, zb - detrompeur[1] - 1.5]) cube([0.01, detrompeur[0] + 1, 0.01]);
        }
    }
}

// ---------------------------------------------------------------- couvercle (repère : z = 0 sur le haut de la trémie)
// Dôme rouge qui continue l'œuf. Chambre à dessiccant dans le bout qui entre dans la trémie : fond ajouré (l'air
// passe, pas les billes), plafond conique à 45° jusqu'au goulot, fermé par le capuchon posé sur un cône à 45°.
// Imprimé fond ajouré sur le plateau, sans support.
module goulot_2d() intersection() {
    circle(r = ouverture_r);
    rotate(repere_a + 180) translate([-ouverture_r - 1, -ouverture_r - 1]) square([2 * ouverture_r + 2 - 1.5, 2 * ouverture_r + 2]);
}
module couvercle() {
    difference() {
        union() {
            solide(f_c, 0, c_haut, 0, 40);
            translate([0, 0, -siege]) cylinder(r1 = r_alesage - jeu_couvercle, r2 = r_siege - jeu_couvercle, h = siege + 0.01);
            translate([0, 0, z_bout]) cylinder(r = r_bout, h = emboitement + 0.01);
            rotate(repere_a + 180) translate([r_bout - 1, -detrompeur[0] / 2, z_bout]) cube([detrompeur[1] + 1, detrompeur[0], emboitement]);
        }
        // chambre : cône à 45° du goulot vers le fond, dans le bout cylindrique
        intersection() {
            translate([0, 0, z_bout + fond]) cylinder(r = r_bout - 1.6, h = z_chambre - z_bout - fond + 0.01);
            translate([0, 0, z_chambre - 40]) cylinder(r1 = ouverture_r + 40, r2 = ouverture_r, h = 40.01);
        }
        translate([0, 0, z_chambre - 0.01]) linear_extrude(goulot + 0.02) goulot_2d();
        // logement du capuchon : cône à 45° puis bord droit
        translate([0, 0, z_cone_cap]) cylinder(r1 = ouverture_r, r2 = r_cap, h = r_cap - ouverture_r + 0.01);
        translate([0, 0, c_haut - capuchon_bord]) cylinder(r = r_cap, h = capuchon_bord + 1);
        // fentes du fond
        translate([0, 0, z_bout - 1]) linear_extrude(fond + 2) intersection() {
            circle(r = ouverture_r + (z_chambre - z_bout - fond) - 1.5);
            for (i = [-8 : 8]) translate([i * fente[1] - fente[0] / 2, -50]) square([fente[0], 100]);
        }
        // encoche pour soulever le capuchon (ongle), côté aquarium
        rotate(repere_a + 180) translate([r_cap - 1, -3, c_haut - 1]) cube([3, 6, 2]);
    }
}

// poisson-clown de l'appli (svg/ : formes extraites de public/build/img/clownfish.svg, comme sur le boîtier des
// connecteurs), vu de dessus, centré : couche 1 = silhouette (cercle de l'œil et contour de la pectorale en creux),
// couche 2 = bandes blanches
module poisson_2d(couche) {
    k = poisson_l / 140;
    module forme(f) scale(k) import(str("svg/poisson-", f, ".svg"), dpi = 25.4);
    oeil = [115 * k, (84 - 38) * k];
    translate([-70 * k, -42 * k])
        if (couche == 1) difference() {
            offset(r = -0.1) offset(r = 0.1) forme("silhouette");   // soude les parties qui se touchent en un point
            translate(oeil) difference() { circle(r = 5.4 * k, $fn = 32); circle(r = 3.2 * k, $fn = 32); }
            difference() { forme("pectorale"); offset(r = -0.7) forme("pectorale"); }
        }
        else intersection() { forme("bandes"); offset(r = -0.8) forme("corps"); }
}

// capuchon : repose sur le cône à 45° du couvercle (centré), jeu sur le goulot et le bord droit, dépasse de
// capuchon_haut (prise avec l'encoche) ; méplat du goulot : le poisson regarde la pièce.
// Imprimé goulot sur le plateau (cône à 45°), sans support.
module capuchon() {
    j = jeu_capuchon;
    translate([0, 0, z_chambre + 0.3]) linear_extrude(z_cone_cap - z_chambre - 0.3 + 0.01) offset(delta = -j) goulot_2d();
    translate([0, 0, z_cone_cap]) cylinder(r1 = ouverture_r, r2 = r_cap - j, h = r_cap - j - ouverture_r);
    translate([0, 0, c_haut - capuchon_bord - j]) cylinder(r = r_cap - j, h = capuchon_bord + j + capuchon_haut);
    translate([0, 0, c_haut + capuchon_haut - 0.01]) rotate(repere_a + 90)
        if (variante == "coraux") {   // corail en relief, polypes (bouts des branches) plus hauts
            linear_extrude(relief + 0.01) corail_2d(corail_l);
            let (k = corail_l / 24) for (c = corail_bouts)
                translate(c * k) linear_extrude(relief + relief_bandes) circle(d = 2.2, $fn = 24);
        } else {
            linear_extrude(relief + 0.01) poisson_2d(1);
            linear_extrude(relief + relief_bandes) poisson_2d(2);
        }
}

// ---------------------------------------------------------------- ensemble monté
module moteur_fantome() color("Silver") {
    translate([-n20[0] / 2, -n20[1] / 2, -(n20_long - 15)]) cube([n20[0], n20[1], n20_long - 15]);   // réducteur
    translate([0, 0, -n20_long]) intersection() { cylinder(d = 12, h = 15.01); cube([12, 10, 40], center = true); }   // moteur
    for (s = [-1, 1]) translate([-0.5, s * 3.5 - 0.5, -n20_long - cosses]) cube([1, 1, cosses]);   // cosses
    translate([0, 0, 0]) cylinder(d = axe_d, h = axe_l);
}

module vitre_fantome() color("LightBlue", 0.4) translate([x_int, -60, z_vitre - 80]) cube([vitre, 120, 80]);

// trémie noire, bague rouge (changement de filament)
module tremie_couleurs() {
    color(noir) intersection() { tremie(); translate([-100, -100, -jupe + anneau_h]) cube([200, 200, 200]); }
    color(rouge) intersection() { tremie(); translate([-100, -100, -jupe - 1]) cube([200, 200, anneau_h + 1]); }
}

module tout() {
    color(noir) socle();
    color(noir) potence();
    color(rouge) translate([0, 0, sole]) disque();
    translate([0, 0, socle_h]) tremie_couleurs();
    color(rouge) translate([0, 0, socle_h + zt_haut]) couvercle();
    color(rouge) translate([0, 0, socle_h + zt_haut]) capuchon();
    color(rouge) translate([0, 0, bas]) bouchon();
    moteur_fantome();
    vitre_fantome();
}

// ---------------------------------------------------------------- sortie (pièces posées pour l'impression)
if (piece == "socle") translate([0, 0, -bas]) socle();             // debout, dessous sur le plateau
else if (piece == "potence") translate([0, 0, -(z_vitre - jambe)]) potence();   // debout, jambes sur le plateau
else if (piece == "disque") disque();                               // à plat
else if (piece == "tremie") translate([0, 0, zt_haut]) rotate([180, 0, 0]) tremie();   // haut sur le plateau
else if (piece == "couvercle") translate([0, 0, -z_bout]) couvercle();   // fond ajouré sur le plateau
else if (piece == "capuchon") translate([0, 0, -(z_chambre + 0.3)]) capuchon();   // goulot sur le plateau
else if (piece == "bouchon") translate([0, 0, 2]) bouchon();
else if (piece == "eclate") {   // vue éclatée : où va chaque pièce
    color(noir) socle();
    color(noir) translate(dir * 30) potence();
    translate([0, 0, -45]) moteur_fantome();
    color(rouge) translate([0, 0, bas - 60]) bouchon();
    color(rouge) translate([0, 0, sole + 30]) disque();
    translate([0, 0, socle_h + 60]) tremie_couleurs();
    color(rouge) translate([0, 0, socle_h + zt_haut + 90]) couvercle();
    color(rouge) translate([0, 0, socle_h + zt_haut + 120]) capuchon();
}
else if (piece == "coupe") difference() { tout(); translate([-200, 0, -200]) cube([400, 400, 400]); }
else tout();

// le dessous du moteur (bouchon) reste au-dessus du haut de la vitre, la vitre reste sous le tube
assert(bas - 2 > z_vitre, "le moteur descend sous le haut de la vitre");
assert(t_sortie + 2 < t_jambe, "le tube sort du socle au-delà de la jambe intérieure");
assert(r_dessous(z_vitre + bras_h) + 3 < -(x_ext + pince_ep), "le dessous du socle touche le bras de la potence");
assert(z_conge + conge < z_epaule - 4, "bande droite du socle trop courte pour les cadenas");
// rainures du verrou : au moins 2,5 mm de paroi derrière, au fond des cannelures
assert(oeuf_r + 1.2 - 2 - r_rainure >= 2.5, "paroi trop mince derrière les rainures du verrou");
// paroi de l'œuf ≤ 45° jusqu'au dessus du couvercle (imprimés dôme en haut / trémie à l'envers)
assert(oeuf_r * (oeuf_haut / oeuf_h) <= oeuf_h * sqrt(1 - pow(oeuf_haut / oeuf_h, 2)), "dôme à plus de 45°");
assert(z_chambre - (r_bout - 1.6 - ouverture_r) < z_bout + fond, "chambre à dessiccant : le cône doit finir dans le fond");
assert(r_cap - 0.2 > ouverture_r + 3, "capuchon trop petit");
assert(z_ergot_bas + (r_jupe - socle_d / 2) - verrou_entree >= socle_h - jupe + 1.2, "rebord du manchon trop mince sous les rainures");
assert(ergot_haut + jeu_ergot < socle_h - 2, "rainures trop près du bord du socle");
assert(disque_d < logement_d && sole + disque_ep < socle_h, "le disque ne rentre pas dans son logement");
