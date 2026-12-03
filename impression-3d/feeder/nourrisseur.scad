// Nourrisseur automatique AQUA, à imprimer en 3D : distribution par DISQUE DOSEUR à alvéoles (très petites
// quantités, de l'ordre de 0,05 à 0,1 ml par alvéole), moteur 12 V à réducteur N20.
//
// Version EXTÉRIEURE : tout le nourrisseur est hors de l'aquarium, côté pièce, au-dessus du haut de la vitre ;
// seul le bout d'un tube de descente incliné passe au-dessus de l'eau (moins d'humidité dans la nourriture).
//
//   trémie (réserve ≈ 150 ml, fond en entonnoir vers une fenêtre au-dessus des alvéoles)
//   disque doseur (12 alvéoles traversantes) qui tourne à plat sur la sole du socle, entraîné par l'axe du moteur
//   les alvéoles se remplissent sous la fenêtre, le bord de la fenêtre arase, et elles se vident à l'opposé (180°)
//   dans le trou de chute, prolongé par le tube de la potence (50°) qui passe au-dessus de la vitre.
//   couvercle avec godet à dessiccant (fond ajouré) et capuchon amovible au poisson-clown.
//
// Moteur : N20 (GA12-N20) 12 V, 10 tr/min (réduction ≈ 1:1000), axe en D de 3 mm × 10 mm. 1 tour = 6 s,
// 12 alvéoles ⇒ 1 alvéole toutes les 0,5 s = la plus petite portion réglable dans l'appli (page Nourrissage).
// Il tourne dans les deux sens : le sens de branchement est indifférent.
//
// Repère : z = 0 sous la sole du socle, axe du moteur en x = y = 0 ; l'aquarium est du côté x < 0.
// Pièces : piece = "socle" | "potence" | "disque" | "tremie" | "couvercle" | "capuchon" | "bouchon"
//          | "tout" (ensemble monté) | "eclate" | "coupe"
//   vitre = 8 ou 10 (épaisseur de la vitre, pince de la potence), poche_d = 5 (disque standard) ou 3.5 (disque fin)
// Rendu : make impression-3d → impression-3d/feeder/stl/

piece = "tout";
vitre = 8;              // épaisseur de la vitre de l'aquarium (8 ou 10 mm)
poche_d = 5;            // diamètre des alvéoles : 5 (≈ 0,12 ml) ou 3.5 (≈ 0,06 ml)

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
disque_d = 50;
disque_ep = 6.5;
poches_r = 17;          // rayon des alvéoles
poches_n = 12;
moyeu_prof = 5.5;       // trou en D borgne (l'axe dépasse de 5 mm au-dessus de la sole)

/* [Socle] */
sole = 5;               // sous le disque (l'axe de 10 mm : 5 dans la sole, 5 dans le disque)
jeu_disque = 0.4;       // au-dessus du disque (sous la trémie) et autour
socle_d = 62;
socle_h = sole + disque_ep + jeu_disque;       // 11,9 : la trémie repose sur le bord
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

/* [Trémie] */
tremie_h = 80;
paroi = 2;
jupe = 4;               // descend autour du socle
fenetre_a = 30;         // fenêtre au-dessus des alvéoles : ± 30° autour de 0° (côté pièce)
fenetre_l = 7;
entonnoir_h = 40;       // pente ≥ 45° partout jusqu'à la fenêtre

/* [Couvercle, godet à dessiccant et capuchon] */
couvercle_ep = 2.5;
godet_h = 14;           // le godet descend dans la trémie (sachet de gel de silice ≈ 30 × 40 × 6 ou billes)
godet_paroi = 1.6;
godet_fond = 1.2;
fente = [1.5, 3.5];     // fentes du fond : largeur, pas
ouverture_r = 22;       // ouverture du couvercle, fermée par le capuchon
capuchon_ep = 2;
capuchon_bouchon = 3.5;
poisson_l = 40;         // longueur du poisson-clown en relief sur le capuchon
relief = 1.2;           // relief du poisson
relief_bandes = 0.6;    // les bandes blanches ressortent encore de 0,6 mm

// ---------------------------------------------------------------- dérivés
r_int = socle_d / 2 - paroi;
x_int = x_ext - jeu_vitre - vitre;                 // face intérieure de la vitre (côté eau)
x_jambe = x_int - pince_ep;                        // face côté eau de la jambe intérieure
moteur_demi = (n20[0] + 6) / 2;                    // demi-largeur du boîtier du moteur sous le socle
S = [-poches_r, 0, 0];                             // départ du tube, sous le trou de chute
dir = [-cos(angle_chute), 0, -sin(angle_chute)];   // vers l'aquarium, vers le bas
function axe(t) = S + t * dir;
// sortie de l'axe sur le dessous conique du socle (plan y = 0 : droite du bord Ø 62 en z = 0 au boîtier du moteur en z = bas)
t_sortie = (socle_d / 2 - poches_r) * bas / (bas * cos(angle_chute) - (socle_d / 2 - moteur_demi) * sin(angle_chute));
t_jambe = (-x_jambe - poches_r) / cos(angle_chute);   // l'axe au-dessus de la jambe intérieure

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
        cylinder(d = disque_d, h = disque_ep);
        for (i = [0 : poches_n - 1]) rotate(i * 360 / poches_n) translate([poches_r, 0, -1]) {
            cylinder(d = pd, h = disque_ep + 2);
            translate([0, 0, disque_ep + 0.6]) cylinder(d1 = pd, d2 = pd + 1.2, h = 0.6);   // entrée chanfreinée
        }
        translate([0, 0, -0.01]) trou_d(moyeu_prof);
        // repère du diamètre des alvéoles, gravé dessous
        translate([0, -9, -0.01]) mirror([1, 0, 0]) linear_extrude(0.6)
            text(str("Ø", pd), size = 4, font = "DejaVu Sans:style=Bold", halign = "center", valign = "center");
    }
}

// ---------------------------------------------------------------- socle
module fenetre_2d() hull() for (a = [-fenetre_a, 0, fenetre_a]) rotate(a) translate([poches_r, 0]) circle(d = fenetre_l);

// volume extérieur du socle : cylindre + dessous en tronc de cône (≤ 45°) jusqu'au logement du moteur
module socle_exterieur() {
    cylinder(d = socle_d, h = socle_h);
    hull() {
        translate([0, 0, -0.01]) cylinder(d = socle_d, h = 0.02);
        translate([-moteur_demi, -(n20[1] + 6) / 2, bas]) cube([n20[0] + 6, n20[1] + 6, 0.01]);
    }
}

module socle() {
    difference() {
        socle_exterieur();
        // logement du disque
        translate([0, 0, sole]) cylinder(d = disque_d + 2 * jeu_disque, h = socle_h);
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
        long_axe(-2) cylinder(d = chute_d, h = t_sortie + 4);
        // prise de l'embout de la potence (méplat en haut : se monte dans un seul sens)
        long_axe(t_sortie - embout[2] - 0.5) linear_extrude(embout[2] + 10) embout_2d(embout[0] + 2 * jeu_embout);
        // détrompage de la trémie (encoche à -Y)
        translate([-3, -socle_d / 2 - 1, socle_h - jupe]) cube([6, 3, jupe + 1]);
    }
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
        long_axe(t_sortie - embout[2]) linear_extrude(embout[2] + 6) embout_2d(embout[0]);   // + 6 : recouvre le tube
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
module tremie() {
    difference() {
        union() {
            cylinder(d = socle_d, h = tremie_h);
            translate([0, 0, -jupe]) difference() {
                cylinder(d = socle_d + 0.4 + 2 * 2.2, h = jupe + 0.01);
                translate([0, 0, -1]) cylinder(d = socle_d + 0.4, h = jupe + 2);
            }
            translate([-2.7, -socle_d / 2 - 0.2 - 0.01, -jupe]) cube([5.4, 1.6, jupe + 0.01]);   // ergot de détrompage
        }
        // réserve : cylindre au-dessus, entonnoir vers la fenêtre en dessous
        translate([0, 0, entonnoir_h]) cylinder(r = r_int, h = tremie_h);
        hull() {
            translate([0, 0, 1.5]) linear_extrude(0.01) fenetre_2d();
            translate([0, 0, entonnoir_h]) cylinder(r = r_int, h = 0.01);
        }
        translate([0, 0, -1]) linear_extrude(3) fenetre_2d();
    }
}

// ---------------------------------------------------------------- couvercle (repère : z = 0 sur le haut de la trémie)
// godet à dessiccant : descend dans la trémie, fond ajouré (l'air de la trémie passe, pas le sachet ni les billes),
// plafond conique à 45° jusqu'à l'ouverture fermée par le capuchon. Imprimé fond sur le plateau, sans support.
module couvercle() {
    r_godet = r_int - 0.25;
    r_cav = r_godet - godet_paroi;
    difference() {
        union() {
            hull() {   // bord évasé : prise pour le soulever
                cylinder(d = socle_d, h = 0.01);
                translate([0, 0, couvercle_ep - 0.01]) cylinder(d = socle_d + 3, h = 0.01);
            }
            translate([0, 0, -godet_h]) cylinder(r = r_godet, h = godet_h + 0.01);
        }
        translate([0, 0, -godet_h + godet_fond]) cylinder(r = r_cav, h = godet_h - godet_fond - (r_cav - ouverture_r) + 0.01);
        translate([0, 0, -(r_cav - ouverture_r)]) cylinder(r1 = r_cav, r2 = ouverture_r, h = r_cav - ouverture_r + 0.01);
        translate([0, 0, -1]) cylinder(r = ouverture_r, h = couvercle_ep + 2);
        // fentes du fond
        translate([0, 0, -godet_h - 1]) linear_extrude(godet_fond + 2) intersection() {
            circle(r = r_cav - 2);
            for (i = [-8 : 8]) translate([i * fente[1] - fente[0] / 2, -50]) square([fente[0], 100]);
        }
        // encoche pour soulever le capuchon (ongle)
        translate([ouverture_r - 1, -4, couvercle_ep - 1.2]) cube([5, 8, 2]);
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

// capuchon : ferme l'ouverture du couvercle (bouchon plein emboîté), poisson-clown en relief dessus.
// Imprimé bouchon sur le plateau (le disque déborde de 2,3 mm), sans support.
module capuchon() {
    translate([0, 0, couvercle_ep]) {
        cylinder(r = ouverture_r + 2.3, h = capuchon_ep);
        translate([0, 0, -capuchon_bouchon]) cylinder(r = ouverture_r - 0.15, h = capuchon_bouchon + 0.01);
        translate([0, 0, capuchon_ep - 0.01]) {
            linear_extrude(relief + 0.01) poisson_2d(1);
            linear_extrude(relief + relief_bandes) poisson_2d(2);
        }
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

module tout() {
    color(noir) socle();
    color(noir) potence();
    color(rouge) translate([0, 0, sole]) disque();
    color(noir) translate([0, 0, socle_h]) tremie();
    color(rouge) translate([0, 0, socle_h + tremie_h]) couvercle();
    color(rouge) translate([0, 0, socle_h + tremie_h]) capuchon();
    color(rouge) translate([0, 0, bas]) bouchon();
    moteur_fantome();
    vitre_fantome();
}

// ---------------------------------------------------------------- sortie (pièces posées pour l'impression)
if (piece == "socle") translate([0, 0, -bas]) socle();             // debout, dessous sur le plateau
else if (piece == "potence") translate([0, 0, -(z_vitre - jambe)]) potence();   // debout, jambes sur le plateau
else if (piece == "disque") disque();                               // à plat
else if (piece == "tremie") translate([0, 0, tremie_h]) rotate([180, 0, 0]) tremie();   // ouverture sur le plateau
else if (piece == "couvercle") translate([0, 0, godet_h]) couvercle();   // fond ajouré sur le plateau
else if (piece == "capuchon") translate([0, 0, capuchon_bouchon - couvercle_ep]) capuchon();   // bouchon sur le plateau
else if (piece == "bouchon") translate([0, 0, 2]) bouchon();
else if (piece == "eclate") {   // vue éclatée : où va chaque pièce
    color(noir) socle();
    color(noir) translate(dir * 30) potence();
    translate([0, 0, -45]) moteur_fantome();
    color(rouge) translate([0, 0, bas - 60]) bouchon();
    color(rouge) translate([0, 0, sole + 30]) disque();
    color(noir) translate([0, 0, socle_h + 60]) tremie();
    color(rouge) translate([0, 0, socle_h + tremie_h + 90]) couvercle();
    color(rouge) translate([0, 0, socle_h + tremie_h + 120]) capuchon();
}
else if (piece == "coupe") difference() { tout(); translate([-200, 0, -200]) cube([400, 400, 400]); }
else tout();

// le dessous du moteur (bouchon) reste au-dessus du haut de la vitre, la vitre reste sous le tube
assert(bas - 2 > z_vitre, "le moteur descend sous le haut de la vitre");
assert(axe(t_sortie)[0] > x_ext, "le tube sort du socle au-dessus de la vitre");
