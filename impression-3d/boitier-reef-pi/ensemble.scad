// Ensemble monté du boîtier Reef Pi : boîtier des connecteurs (fixé au meuble par 4 vis à bois dans le fond) avec
// tout dedans : carte GPIO en T et Raspberry Pi 4 nu sur le même support (Pi à plat au-dessus de la carte),
// convertisseur 12 V → 5 V sur le flanc gauche, ventilateur 40 mm en extraction sur le flanc droit, 2 modules 4 relais
// sur l'étagère amovible au-dessus du Pi.
// Positions et vérifications : boitier-connecteurs.scad.
//
// Rendu : make impression-3d → stl/assemblage.stl et stl/assemblage.3mf (noir et rouge, une couleur par pièce).
// Pas de pièce à imprimer ici.

use <boitier-connecteurs.scad>

/* [Couleurs (filaments)] */
noir = "#1E1E1E";
rouge = "#C81E1E";

$fn = 48;

// une pièce par objet (3MF : un objet et une couleur par pièce)
color(noir) boitier();
color(rouge) translate(connecteurs_support()) rotate(180) support_gpio();
color(rouge) translate([0, 0, connecteurs_dimensions()[2]]) couvercle_piece();
color(rouge) translate(connecteurs_relais()) etagere_relais();
translate(connecteurs_relais()) relais_fantome();
pi_fantome();
ventilo_fantome();
alim5_fantome();
