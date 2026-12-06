// Adaptateur du flotteur VERTICAL (le même que l'osmolateur : filetage M10, écrou plastique, flotteur Ø 25 qui
// pend sous la tablette) sur le support d'origine « 7. Float Mount - P1 (Main) », prévu pour un flotteur à 90°
// (horizontal) passé dans la fente de la barre.
//
// Équerre : une patte plaquée sur une face de la barre, avec un tenon qui glisse dans le lamage de la fente
// (17 × 4,5 mm : l'équerre ne tourne pas) ; une tablette en haut, percée pour le filetage M10. Serrage par une
// vis imprimée (tête hexagonale prise dans la patte) et un écrou à molette imprimé de l'autre côté de la barre :
// la hauteur se règle en desserrant la molette et en faisant glisser l'équerre le long de la fente.
// Remplace le flotteur à 90° et ses 2 entretoises P4 (inutiles).
//
// Repère (pièce montée) : origine sur l'axe de la vis, contre la face de la barre ; y = sortant de la barre,
// x = largeur de la barre, z vers le haut.
// Rendu des STL : make impression-3d → roller-filter-triangle/stl/
// piece = "equerre" | "vis" | "molette" | "tout"

piece = "tout";
$fn = 64;

/* [Barre du support d'origine (P1), mesurée sur le STL] */
barre_ep = 12;          // épaisseur de la barre (axe de la vis)
fente_l = 12.5;         // fente traversante
lamage_l = 17.1;        // lamage de chaque face (logement des entretoises P4)
lamage_p = 4.5;

/* [Équerre] */
L = 32;                 // largeur (la barre fait 29,5)
patte_ep = 6;
patte_bas = -16;        // bas de la patte (sous l'axe de la vis)
tablette_z = 22;        // dessous de la tablette (au-dessus de l'axe de la vis)
tablette_ep = 4;
capteur_y = 16;         // axe du capteur devant la patte (flotteur Ø 25 à 3,5 mm de la patte)
filetage_d = 10.6;      // passage du filetage M10 du capteur
tenon = [16.4, 24, 4];  // largeur, hauteur, saillie (dans le lamage de 17,1 × 4,5)
nervure = [2.5, 13];    // renforts sous la tablette, de part et d'autre du flotteur
nervure_x = 9;          // face intérieure des renforts : entre l'écrou du capteur (Ø 16 sur angles) et le bord de la
                        // tablette (aux bords de la patte, la tablette est plus courte que le renfort : il pendait dans le vide)

/* [Vis et molette imprimées] */
filet_r = 5.3;          // filet « excentré » : Ø 12 au sommet, Ø 9,2 au fond, pas de 3 mm
filet_e = 0.7;
pas = 3;
jeu_filet = 0.4;
tete = [18, 6];         // tête hexagonale : sur plats, épaisseur
logement = 4;           // profondeur du logement de la tête dans la patte
molette = [26, 10];     // Ø, hauteur

capteur_axe = patte_ep + capteur_y;
tige = (patte_ep - logement) + barre_ep + molette[1] + 2;   // longueur filetée sous la tête

module filet(h, r) linear_extrude(height = h, twist = -360 * h / pas, slices = ceil(h / pas * 32), convexity = 4)
    translate([filet_e, 0]) circle(r = r);

// trou horizontal à l'impression (équerre imprimée tablette sur le plateau) : en goutte, pointe vers le bas
// de la pièce montée (haut à l'impression)
module goutte(d, h) rotate([-90, 0, 0]) linear_extrude(h) hull() {
    circle(d = d);
    translate([0, d / 2 * sqrt(2)]) circle(d = 0.01);   // y (2D) = -z monté : vers le bas
}

module equerre() {
    difference() {
        union() {
            translate([-L / 2, 0, patte_bas]) cube([L, patte_ep, tablette_z + tablette_ep - patte_bas]);
            translate([0, 0, tablette_z]) linear_extrude(tablette_ep) hull() {
                translate([-L / 2, 0]) square([L, patte_ep]);
                translate([0, capteur_axe]) circle(d = 26);
            }
            // nervures sous la tablette (45°), hors de l'écrou du capteur, entièrement sous la tablette (imprimée
            // tablette sur le plateau : rien dans le vide)
            intersection() {
                for (sx = [-1, 1]) translate([sx > 0 ? nervure_x : -nervure_x - nervure[0], 0, 0]) rotate([90, 0, 90])
                    linear_extrude(nervure[0]) polygon([[patte_ep - 0.01, tablette_z + 0.01], [patte_ep + nervure[1], tablette_z + 0.01],
                                                        [patte_ep - 0.01, tablette_z - nervure[1]]]);
                translate([0, 0, tablette_z - nervure[1] - 1]) linear_extrude(nervure[1] + 2) hull() {
                    translate([-L / 2, 0]) square([L, patte_ep]);
                    translate([0, capteur_axe]) circle(d = 26);
                }
            }
            // tenon dans le lamage : bout du haut en pointe à 45° (en surplomb à l'impression), bout du bas arrondi
            translate([0, 0.01, 0]) rotate([90, 0, 0]) linear_extrude(tenon[2] + 0.01) hull() {
                translate([0, -tenon[1] / 2 + tenon[0] / 2]) circle(d = tenon[0]);
                polygon([[-tenon[0] / 2, tenon[1] / 2 - tenon[0] / 2], [tenon[0] / 2, tenon[1] / 2 - tenon[0] / 2], [0, tenon[1] / 2]]);
            }
        }
        // passage de la vis et logement de la tête (un plat en haut à l'impression : pont de 10 mm)
        translate([0, -tenon[2] - 1, 0]) goutte(12.6, tenon[2] + patte_ep + 2);
        translate([0, patte_ep - logement, 0]) rotate([-90, 0, 0]) rotate(30) cylinder(d = (tete[0] + 0.4) / cos(30), h = logement + 1, $fn = 6);
        // filetage du capteur
        translate([0, capteur_axe, tablette_z - 1]) cylinder(d = filetage_d, h = tablette_ep + 2);
    }
}

// vis : tête sur le plateau, filet vers le haut
module vis() {
    difference() {
        cylinder(d = tete[0] / cos(30), h = tete[1], $fn = 6);
        // chanfreins de la tête
        difference() {
            translate([0, 0, -0.01]) cylinder(d = tete[0] / cos(30) + 2, h = tete[1] + 0.02, $fn = 6);
            translate([0, 0, -0.01]) cylinder(d1 = tete[0] - 0.8, d2 = tete[0] - 0.8 + 2 * (tete[1] + 0.02), h = tete[1] + 0.02);
        }
    }
    translate([0, 0, tete[1] - 0.01]) intersection() {
        filet(tige, filet_r);
        cylinder(d1 = 2 * (filet_r + filet_e) + 2 * (tige - 1.2), d2 = 2 * (filet_r + filet_e) - 2.4, h = tige);   // chanfrein du bout
    }
}

// écrou à molette (crans pour les doigts), à plat
module molette() {
    difference() {
        cylinder(d = molette[0], h = molette[1]);
        for (i = [0 : 11]) rotate(i * 30) translate([molette[0] / 2 + 0.8, 0, -1]) cylinder(d = 4, h = molette[1] + 2);
        translate([0, 0, -1]) filet(molette[1] + 2, filet_r + jeu_filet);
        // entrée chanfreinée des deux côtés
        for (z = [0, molette[1]]) translate([0, 0, z]) cylinder(d1 = 2 * (filet_r + filet_e) + 2.4, d2 = 2 * (filet_r - filet_e), h = 2.4, center = true);
        // chanfrein du bord (pied d'éléphant)
        difference() {
            translate([0, 0, -0.01]) cylinder(d = molette[0] + 4, h = 0.6);
            translate([0, 0, -0.02]) cylinder(d1 = molette[0] - 1.2, d2 = molette[0], h = 0.62);
        }
    }
}

// ---------------------------------------------------------------- montage (repère de l'équerre)
module capteur_fantome() {
    translate([0, capteur_axe, tablette_z]) color("WhiteSmoke") {
        translate([0, 0, tablette_ep]) cylinder(d = 10, h = 12);
        translate([0, 0, tablette_ep]) cylinder(d = 17, h = 6, $fn = 6);
        translate([0, 0, -6]) cylinder(d = 16, h = 6, $fn = 6);
        translate([0, 0, -22]) cylinder(d = 8, h = 16);
        translate([0, 0, -46]) cylinder(d = 25, h = 25);
    }
}

module adaptateur_monte(couleur = "#1E1E1E", capteur = true) {
    color(couleur) {
        equerre();
        translate([0, patte_ep - logement + tete[1], 0]) rotate([90, 0, 0]) vis();
        translate([0, -barre_ep, 0]) rotate([90, 0, 0]) molette();
    }
    if (capteur) capteur_fantome();
}

// pour filter-triangle.scad : bas du flotteur et bord extérieur du flotteur (repère de l'équerre)
function flotteur_bas() = tablette_z - 46;
function flotteur_bord_y() = capteur_axe + 12.5;
function declenchement_z() = tablette_z - 30;   // niveau de bascule (30 mm sous la tablette, à vérifier dans un verre d'eau)
function tenon_demi_h() = tenon[1] / 2;

if (piece == "equerre") translate([0, 0, tablette_z + tablette_ep]) rotate([180, 0, 0]) equerre();   // tablette sur le plateau
else if (piece == "vis") vis();
else if (piece == "molette") molette();
else if (piece == "tout") adaptateur_monte();

// ---------------------------------------------------------------- vérifications
assert(tenon[0] < lamage_l && tenon[2] < lamage_p, "tenon trop gros pour le lamage");
assert(2 * (filet_r + filet_e) < fente_l, "vis trop grosse pour la fente");
assert(capteur_y - 12.5 >= 3, "flotteur contre la patte");
assert(L / 2 - nervure[0] >= 12.5 + 0.5, "nervure sur le flotteur");
assert(tige >= (patte_ep - logement) + barre_ep + molette[1], "vis trop courte");

// renforts : sous la tablette sur toute leur longueur, hors de l'écrou du capteur et de la tête de la vis
assert(nervure_x >= 8 + 0.5, "renfort sur l'écrou du capteur");
assert(nervure_x + nervure[0] <= L / 2 && sqrt(pow(nervure_x, 2) + pow(tablette_z - nervure[1], 2)) > tete[0] / cos(30) / 2 + 0.5, "renfort hors de la patte ou sur la tête de la vis");
assert(let(x = nervure_x + nervure[0], dy = capteur_axe - patte_ep - nervure[1]) pow(x, 2) + pow(dy, 2) <= pow(13, 2), "bout du renfort hors de la tablette");
