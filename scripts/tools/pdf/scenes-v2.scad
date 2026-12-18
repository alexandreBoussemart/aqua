// Vues 3D de la notice de montage du boîtier v2 (scripts/tools/pdf/build.sh : make notices).
// Boîtier posé (façade vers −y, dessus vers +z), vu de l'arrière : le couvercle est le dos.
use <../../../impression-3d/boitier-myreefpi-v2/boitier-v2.scad>

scene = "ensemble";   // ensemble | relais | platine | couvercle
noir = "#2A2A2A";
rouge = "#C81E1E";
$fn = 48;

module pose() rotate([90, 0, 0]) children();

if (scene == "relais") pose() {
    color(noir) boitier();
    relais_fantome();
    gx_fantomes();
}
else if (scene == "platine") pose() {
    color(rouge) platine();
    pi_fantome();
    alim5_fantome();
    plaque_fantome();
}
else if (scene == "couvercle") pose() {
    color(noir) boitier();
    color(rouge) couvercle();
    ventilo_fantome();
}
else pose() {
    color(noir) boitier();
    color(rouge) platine();
    relais_fantome();
    pi_fantome();
    alim5_fantome();
    plaque_fantome();
    gx_fantomes();
}
