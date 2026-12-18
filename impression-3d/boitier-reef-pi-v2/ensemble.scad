// Ensemble monté du boîtier MyReefPi v2, posé (façade vers l'avant), **sans le couvercle** pour voir l'intérieur :
// boîtier noir, platine rouge, module relais, Pi, convertisseur, demi-plaque et embases schématiques.
// Positions et vérifications : boitier-v2.scad.
//
// Rendu : make impression-3d → stl/assemblage.stl et stl/assemblage.3mf (une couleur par pièce). Rien à imprimer ici.

use <boitier-v2.scad>

noir = "#1E1E1E";
rouge = "#C81E1E";

$fn = 48;

// une pièce par objet (3MF : un objet et une couleur par pièce)
rotate([90, 0, 0]) color(noir) boitier();
rotate([90, 0, 0]) color(rouge) platine();
rotate([90, 0, 0]) relais_fantome();
rotate([90, 0, 0]) pi_fantome();
rotate([90, 0, 0]) alim5_fantome();
rotate([90, 0, 0]) plaque_fantome();
rotate([90, 0, 0]) gx_fantomes();
