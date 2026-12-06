// Ensemble monté du boîtier Reef Pi (plus de plaque de montage) : boîtier des connecteurs fixé au meuble par 4 vis à
// bois dans le fond, convertisseur 12 V → 5 V vissé dedans sur le flanc gauche, boîtier du Raspberry Pi 4 debout
// contre la paroi arrière (dehors, ventilateur vers l'extérieur, nappe GPIO qui fait demi-tour dessous jusqu'à la
// fente « NAPPE GPIO (Pi) »). Positions et vérifications : boitier-connecteurs.scad.
//
// Rendu : make impression-3d → stl/assemblage.stl et stl/assemblage.3mf (noir et rouge, une couleur par pièce).
// Pas de pièce à imprimer ici.

use <boitier-connecteurs.scad>
use <boitier-pi.scad>

/* [Couleurs (filaments)] */
noir = "#1E1E1E";
rouge = "#C81E1E";

$fn = 48;

// une pièce par objet (3MF : un objet et une couleur par pièce)
color(noir) boitier();
color(rouge) translate(connecteurs_support()) rotate(180) support_gpio();
color(rouge) translate([0, 0, connecteurs_dimensions()[2]]) couvercle_piece();
color(noir) pose_pi() pi_base();
color(rouge) pose_pi() pi_couvercle();
pose_pi() pi_ventilo();
alim5_fantome();
