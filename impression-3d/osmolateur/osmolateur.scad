// Support des 2 capteurs de niveau de l'osmolateur, accroché sur la vitre de 8 mm de la décante.
//
// - Support (noir) : pince sur la vitre, plaque contre la vitre côté eau avec 2 fentes (un capteur chacune),
//   règle graduée en cm de NIVEAU D'EAU (hauteur depuis le fond de la décante) en face de chaque fente,
//   petits ponts au milieu sous lesquels passent les fils, et au point le plus haut un bloc avec une cavité pour les soudures
//   (2 capteurs → 1 câble), à remplir de silicone ; sortie du câble côté extérieur de la décante.
// - Curseur (rouge, à imprimer 2 fois) : glisse dans une rainure en queue d'aronde (ouverte en bas), bloqué
//   par une goupille imprimée (rouge) dans l'un des trous de la rainure, tous les 5 mm = une graduation ;
//   porte un capteur (filetage M10 vers le haut, flotteur en dessous). La flèche du curseur montre sur la
//   règle le niveau d'eau de déclenchement. Aucune vis métallique : tout est imprimé ou collé.
//
// Capteurs : flotteurs verticaux type ZP4510 (image du dossier : Ø 25, 70 mm de long, filetage M10 supposé).
// Décante : vitre de 8 mm, 340 mm de haut ; niveau d'eau 150 mm ; capteur bas à 140, capteur haut à 180.
// Tout tient sur un plateau de 180 × 180 × 180 (le support, 218 mm de long, en diagonale).
//
// Rendu des STL : make impression-3d → osmolateur/stl/
// piece = "support" | "curseur" | "goupille" | "capuchon" | "tout" (ensemble monté sur la vitre, capteurs et eau schématiques).

piece = "tout";
$fn = 48;

noir  = "#1E1E1E";
rouge = "#C81E1E";

/* [Décante] */
vitre = 8;              // épaisseur de la vitre
jeu_vitre = 0.3;        // pince : 8,3 mm, avec une petite bosse de serrage
h_vitre = 340;          // hauteur de la vitre depuis le fond de la décante
niveau_eau = 150;
niveau_bas = 140;       // déclenchement du capteur bas (niveau OK)
niveau_haut = 180;      // déclenchement du capteur haut (trop haut)

/* [Capteur] */
filetage_d = 10.6;      // passage du filetage M10 (à agrandir si le filetage mesuré est plus gros)
declenchement = 30;     // niveau d'eau de bascule, sous le dessous du curseur (à vérifier dans un verre d'eau)

/* [Support] */
L = 72;                 // largeur (hauteur d'impression : posé sur le côté)
ep = 9;                 // plaque : 5 sous la rainure (trous des goupilles 4 mm, 1 mm contre la vitre) + 4 de rainure
z_bas = -195;           // bas de la plaque (0 = haut de la vitre) ; 218 mm de long : imprimé sur le côté en diagonale du plateau
pont = 3;               // au-dessus de la vitre
jambe = 25;             // descente côté extérieur
ep_jambe = 4;
h_bloc = 20;            // bloc des soudures, au-dessus du pont
avant_bloc = 15;        // le bloc avance au-dessus des ponts (les fils montent dedans)
fentes_x = [17, 55];    // axes des 2 fentes
rainure = [8, 11, 4];   // queue d'aronde : largeur en surface, au fond, profondeur (flancs à 69° : sans support)
rainure_haut = -22;     // ouverte en bas (le curseur entre par le bas de la plaque)
jeu = 0.3;
goupille_d = 4;         // trous Ø 4,2 dans la plaque et le curseur, goupille Ø 3,9
goupille_tete = [8, 2];
ponts_z = [-14, -47, -80, -113, -146, -179];   // petits ponts pour les fils
pont_fils_l = 6;
cavite = [21, -5, 30, 18];   // cavité des soudures : x, y, largeur, profondeur (ouverte en haut, fermée par le capuchon)
grav = 0.6;             // gravures (règle, texte)

/* [Curseur] */
W = 24;                 // largeur de la tablette
dos_l = 16;             // largeur du dos (laisse voir la règle de part et d'autre)
dos_ep = 4;
D = 50;                 // goupille → dessous de la tablette
tablette_ep = 4;
capteur_y = 17;         // axe du capteur devant le dos (flotteur Ø 25 à 4,5 mm de la plaque)

// niveau d'eau de déclenchement ↔ hauteur de la goupille (repère : haut de la vitre)
function z_vis(niveau) = niveau - h_vitre + D + declenchement;
graduations = [9 : 0.5 : 23];   // cm, un trou de goupille par graduation

// ---------------------------------------------------------------- outils
// (u, v, w) → (x = w, y = u, z = v) : profil dans le plan (y, z) extrudé suivant x
module profil_x(l) { multmatrix([[0, 0, 1, 0], [1, 0, 0, 0], [0, 1, 0, 0]]) linear_extrude(l) children(); }
// gravure 2D sur une face avant (normale +y, à y = y0), vue de face (depuis l'eau) : u vers la droite, v vers le haut
module sur_face(y0, p) {
    translate([L, y0 - p, 0]) mirror([1, 0, 0]) multmatrix([[1, 0, 0, 0], [0, 0, 1, 0], [0, 1, 0, 0]]) linear_extrude(p + 0.01) children();
}
module arrondi(r) { offset(r = r) offset(delta = -r) children(); }
module conge(r) { offset(r = -r) offset(delta = r) children(); }
module texte(t, s, h = "center", v = "center") {
    scale([0.82, 1]) text(t, size = s, font = "DejaVu Sans:style=Bold", halign = h, valign = v);
}

// ---------------------------------------------------------------- support
y_ext = -(vitre + jeu_vitre + ep_jambe);
module support_profil() {
    conge(1.5) union() {
        arrondi(1.5) translate([0, z_bas]) square([ep, -z_bas + pont]);                     // plaque
        arrondi(1.5) translate([y_ext, -jambe]) square([ep_jambe, jambe + pont]);            // jambe extérieure
        translate([y_ext + 1, 0]) square([ep - y_ext - 1, pont]);                            // pont
        arrondi(3) translate([y_ext, 0]) square([avant_bloc - y_ext, pont + h_bloc]);        // bloc des soudures
    }
    // bosse de serrage dans la pince
    translate([y_ext + ep_jambe, -jambe + 4]) circle(r = 0.5, $fn = 16);
}

// section de la queue d'aronde (plan x, y ; centrée en x), j = jeu retiré (languette du curseur)
module queue_aronde(j) {
    polygon([[-rainure[1] / 2 + j, ep - rainure[2] + j / 2], [rainure[1] / 2 - j, ep - rainure[2] + j / 2],
             [rainure[0] / 2 - j, ep + 0.01], [-rainure[0] / 2 + j, ep + 0.01]]);
}

// petit pont (arche en trapèze) sous lequel passent les fils, au milieu de la plaque ; flancs à 45° :
// imprimé sur le côté sans support. Passage : 7 mm à la base, 2 mm en haut, 2,5 mm de hauteur.
module pont_fils(z0) {
    c = L / 2;
    translate([0, 0, z0]) linear_extrude(pont_fils_l) difference() {
        polygon([[c - 5.5, ep - 0.01], [c + 5.5, ep - 0.01], [c + 0.5, ep + 5], [c - 0.5, ep + 5]]);
        polygon([[c - 3.5, ep - 1], [c + 3.5, ep - 1], [c + 1, ep + 2.5], [c - 1, ep + 2.5]]);
    }
}

// poisson-clown de l'appli (comme le couvercle du boîtier des connecteurs) : corps et nageoires gravés, bandes,
// cercle de l'œil et contour de la pectorale laissés à la surface (svg/poisson-*.svg, 140 × 84)
module poisson(l) {
    k = l / 140;
    module forme(f) scale(k) import(str("svg/poisson-", f, ".svg"), dpi = 25.4);
    oeil = [115 * k, (84 - 38) * k];
    translate([-70 * k, -42 * k]) difference() {
        forme("silhouette");
        intersection() { forme("bandes"); offset(r = -0.6) forme("corps"); }
        translate(oeil) difference() { circle(r = 5.4 * k); circle(r = 3.2 * k); }
        difference() { forme("pectorale"); offset(r = -0.6) forme("pectorale"); }
    }
}

// règle : vue de face, la fente de gauche est celle de x = 55 (support vu depuis l'eau)
module regle_2d() {
    for (cote = [0, 1]) {
        bord = cote == 0 ? 0 : L;
        s = cote == 0 ? 1 : -1;
        for (g = graduations) let(z = z_vis(g * 10), entier = g == floor(g), cle = g * 10 == niveau_bas || g * 10 == niveau_haut) {
            translate([bord + s * 0.8 + (s < 0 ? -(entier ? 3 : 1.8) : 0), z - (cle ? 0.5 : 0.3)])
                square([entier ? 3 : 1.8, cle ? 1 : 0.6]);
            if (entier) translate([bord + s * 5.6, z]) texte(str(g), cle ? 3.2 : 2.6);
        }
    }
}

module texte_bloc_2d() {
    translate([L / 2 - 14, pont + h_bloc / 2 + 0.5]) texte("OSMO", 7);
    translate([L / 2 + 19, pont + h_bloc / 2]) poisson(24);
}

module support() {
    difference() {
        union() {
            profil_x(L) support_profil();
            for (z = ponts_z) pont_fils(z);
        }
        // cavité des soudures (ouverte en haut), passage des fils depuis les ponts, sortie du câble à l'extérieur
        translate([cavite[0], cavite[1], pont + 4]) cube([cavite[2], cavite[3], h_bloc]);
        hull() for (x = [L / 2 - 2.5, L / 2 + 2.5]) translate([x, ep + 1.6, -1]) cylinder(d = 3.2, h = pont + 6);
        translate([36, y_ext - 1, pont + 4 + 7]) rotate([-90, 0, 0]) cylinder(d = 7, h = 8);
        // rainures en queue d'aronde (ouvertes en bas) et trous des goupilles, un par graduation
        for (x = fentes_x) {
            translate([x, 0, z_bas - 1]) linear_extrude(rainure_haut - z_bas + 1) queue_aronde(0);
            for (g = graduations) translate([x, 1, z_vis(g * 10)]) rotate([-90, 0, 0]) cylinder(d = goupille_d + 0.2, h = ep);
        }
        sur_face(ep, grav) regle_2d();
        sur_face(avant_bloc, grav) texte_bloc_2d();
    }
}

// ---------------------------------------------------------------- curseur (repère : x centré sur la fente,
// y = 0 contre la plaque, z = 0 sur la vis du haut)
module curseur() {
    x0 = -W / 2;
    difference() {
        union() {
            // dos, flèches de lecture (à hauteur de la goupille) et languette en queue d'aronde
            translate([-dos_l / 2, 0, -D]) cube([dos_l, dos_ep, D + 7]);
            for (s = [-1, 1]) multmatrix([[1, 0, 0, 0], [0, 0, 1, 0], [0, 1, 0, 0]]) linear_extrude(dos_ep)
                polygon([[s * (dos_l / 2 - 0.1), -2.2], [s * (dos_l / 2 - 0.1), 2.2], [s * (dos_l / 2 + 1.6), 0]]);
            translate([0, -ep, -D]) linear_extrude(D + 7) queue_aronde(jeu);
            // tablette du capteur, bout arrondi
            translate([0, 0, -D]) linear_extrude(tablette_ep) hull() {
                translate([x0, 0]) square([W, 1]);
                translate([0, capteur_y]) circle(d = W);
            }
            // ailettes de renfort au bord de la tablette et nervure du dos
            for (x = [x0, -x0 - 2]) translate([x, 0, -D + tablette_ep - 0.01])
                profil_x(2) polygon([[0, 0], [0, 18], [14, 0]]);
            translate([-1, 0, -D + tablette_ep - 0.01]) profil_x(2) polygon([[0, 0], [0, 24], [capteur_y - 9.5, 0]]);
        }
        translate([0, -rainure[2] - 1, 0]) rotate([-90, 0, 0]) cylinder(d = goupille_d + 0.2, h = dos_ep + rainure[2] + 2);
        translate([0, capteur_y, -D - 1]) cylinder(d = filetage_d, h = tablette_ep + 2);
    }
}

// capuchon des soudures : couvre la cavité (2 mm de débord, affleure la face avant du bloc), rebord creux qui
// entre dans la cavité (fils et silicone passent dedans), poisson-clown gravé sur le dessus
module capuchon() {
    marge = 2; e = 2; rebord = [1.2, 3]; j = 0.25;
    x0 = cavite[0] - marge; y0 = cavite[1] - marge;
    lx = cavite[2] + 2 * marge; ly = avant_bloc - y0;
    difference() {
        union() {
            translate([x0, y0, 0]) linear_extrude(e) arrondi(2) square([lx, ly]);
            translate([0, 0, -rebord[1]]) linear_extrude(rebord[1] + 0.01) difference() {
                translate([cavite[0] + j, cavite[1] + j]) square([cavite[2] - 2 * j, cavite[3] - 2 * j]);
                translate([cavite[0] + j + rebord[0], cavite[1] + j + rebord[0]])
                    square([cavite[2] - 2 * j - 2 * rebord[0], cavite[3] - 2 * j - 2 * rebord[0]]);
            }
        }
        translate([cavite[0] + cavite[2] / 2, cavite[1] + cavite[3] / 2, e - grav]) linear_extrude(grav + 0.01)
            mirror([1, 0]) poisson(22);
    }
}

// goupille : traverse le dos et la languette du curseur, 3,5 mm dans la plaque ; tête crantée pour la tirer
module goupille() {
    l = dos_ep + rainure[2] + 3.5;
    difference() {
        cylinder(d = goupille_tete[0], h = goupille_tete[1], $fn = 12);
    }
    cylinder(d = goupille_d - 0.1, h = goupille_tete[1] + l - 0.6);
    translate([0, 0, goupille_tete[1] + l - 0.6]) cylinder(d1 = goupille_d - 0.1, d2 = goupille_d - 1.3, h = 0.6);
}

// ---------------------------------------------------------------- vue d'ensemble
module capteur_fantome() {
    color("WhiteSmoke") {
        translate([0, 0, tablette_ep]) cylinder(d = 10, h = 12);
        translate([0, 0, tablette_ep]) cylinder(d = 17, h = 6, $fn = 6);
        translate([0, 0, -6]) cylinder(d = 16, h = 6, $fn = 6);
        translate([0, 0, -22]) cylinder(d = 8, h = 16);
        translate([0, 0, -46]) cylinder(d = 25, h = 25);
    }
    color("Gold") translate([0, 0, tablette_ep + 12]) cylinder(d = 2.5, h = 25);
}

module pose_curseur(x, niveau) {
    translate([x, ep, z_vis(niveau)]) children();
}

module ensemble() {
    color(noir) support();
    color(rouge) translate([0, 0, pont + h_bloc]) capuchon();
    // capteur bas sur la fente de gauche vue de l'eau (x = 55), capteur haut sur l'autre
    for (p = [[fentes_x[1], niveau_bas], [fentes_x[0], niveau_haut]]) pose_curseur(p[0], p[1]) {
        color(rouge) curseur();
        color(rouge) translate([0, dos_ep + goupille_tete[1], 0]) rotate([90, 0, 0]) goupille();
        translate([0, capteur_y, -D]) capteur_fantome();
    }
    color("LightBlue", 0.35) translate([-30, -vitre, -h_vitre + 120]) cube([L + 60, vitre, h_vitre - 120]);
    color("DeepSkyBlue", 0.25) translate([-30, 0, -h_vitre + 120]) cube([L + 60, 60, niveau_eau - 120]);
}

if (piece == "support") rotate([0, -90, 0]) support();              // sur le côté (x = 0 sur le plateau) : sans support
else if (piece == "curseur") translate([0, 0, D]) curseur();          // tablette sur le plateau
else if (piece == "capuchon") rotate([180, 0, 0]) translate([0, 0, -2]) capuchon();   // dessus sur le plateau
else if (piece == "goupille") for (i = [0 : 3]) translate([i * 11, 0, 0]) goupille();   // 2 + 2 de rechange
else ensemble();

// ---------------------------------------------------------------- vérifications
// posé sur le côté, en diagonale du plateau de 180 (3 mm de marge par côté) : longueur + largeur ≤ 174 × √2
assert((pont + h_bloc - z_bas + avant_bloc - y_ext) / sqrt(2) <= 174, "support trop long pour la diagonale du plateau");
assert(avant_bloc - y_ext <= 180 && L <= 180, "support trop grand");
for (n = [niveau_bas, niveau_haut]) assert(z_vis(n) >= z_bas + 5 && z_vis(n) + 7 <= rainure_haut, "réglage hors de la rainure");
assert(z_vis(graduations[0] * 10) >= z_bas + 5, "trou de goupille trop bas");
assert(fentes_x[0] + W / 2 <= L / 2 - 6 && fentes_x[1] - W / 2 >= L / 2 + 6, "curseur sur les ponts des fils");
assert(capteur_y - 12.5 >= 4, "flotteur contre la plaque");
