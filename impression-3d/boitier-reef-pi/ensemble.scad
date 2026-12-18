// Ensemble monté du boîtier MyReefPi : boîtier des connecteurs (fixé au meuble par 4 vis à bois dans le fond) avec
// tout dedans : carte GPIO en T dans le fond, convertisseur 12 V → 5 V sur le flanc gauche, ventilateur 40 mm en
// extraction sur le flanc droit ; étagère amovible au-dessus avec les 2 modules 4 relais et le Raspberry Pi 4 nu.
// **Sans le couvercle** (demande de l'utilisateur : voir l'intérieur).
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
color(rouge) translate(connecteurs_relais()) etagere_relais();
translate(connecteurs_relais()) relais_fantome();
pi_fantome();
ventilo_fantome();
alim5_fantome();
plaque_fantome();
