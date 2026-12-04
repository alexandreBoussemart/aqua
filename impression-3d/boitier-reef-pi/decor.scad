// Décor récifal des boîtiers, d'après les illustrations de l'appli (public/build/img/) : chirurgiens bleu et jaune,
// chelmon, poisson-clown, crevette Lysmata, coraux, algues et bulles de reef-bottom.svg.
// Silhouettes des poissons : svg/ (formes pleines, une couche « silhouette » + une couche « motif » en creux).
// Chaque scène est en 2D (u vers la droite, v vers le haut, en mm) en deux couches : 0 = silhouette, 1 = détails.
//   gravure_decor(p) scene_…() → silhouette gravée sur p, détails laissés en surface (flancs du boîtier, équerre du Pi :
//                                 en creux, rien ne dépasse des faces verticales, impression sans support)
//   relief_decor(r) scene_…()  → variante en relief de r, détails à mi-hauteur

// ---------------------------------------------------------------- outils
function bez(p, t) = pow(1 - t, 3) * p[0] + 3 * pow(1 - t, 2) * t * p[1] + 3 * (1 - t) * t * t * p[2] + pow(t, 3) * p[3];
module trait(pts, w) { for (i = [0 : len(pts) - 2]) hull() { translate(pts[i]) circle(d = w, $fn = 16); translate(pts[i + 1]) circle(d = w, $fn = 16); } }
module courbe(p, w, n = 12) trait([for (i = [0 : n]) bez(p, i / n)], w);

module relief_decor(r) {
    linear_extrude(r / 2) children(0);
    linear_extrude(r) difference() { children(0); children(1); }
}
module gravure_decor(p) {
    translate([0, 0, -p]) linear_extrude(p + 0.01) difference() { children(0); children(1); }
}

// ---------------------------------------------------------------- poissons (l = longueur en mm, couche 0 / 1)
module svg_decor(nom, larg, l, couche) {
    k = l / larg;
    module f(n) scale(k) import(str("svg/", n, ".svg"), dpi = 25.4);
    if (couche == 0) f(nom);
    else intersection() { f(nom); f(str(nom, "-motif")); }
}
module chirurgien_bleu(l, couche) svg_decor("chirurgien-bleu", 120, l, couche);
module chirurgien_jaune(l, couche) svg_decor("chirurgien-jaune", 150, l, couche);
module chelmon(l, couche) svg_decor("chelmon", 160, l, couche);
module poisson_clown(l, couche) {
    k = l / 140;
    module f(n) scale(k) import(str("svg/poisson-", n, ".svg"), dpi = 25.4);
    if (couche == 0) f("silhouette"); else intersection() { f("silhouette"); f("bandes"); }
}
module lysmata(l, couche) {
    k = l / 160;
    if (couche == 0) scale(k) {
        import("svg/lysmata.svg", dpi = 25.4);
        // antennes, pattes, pince (traits de lysmata.svg ; repère retourné : v = 90 − y)
        for (a = [[[128, 52], [142, 70], [150, 82], [158, 88]], [[128, 50], [146, 56], [154, 60], [160, 60]],
                  [[126, 54], [134, 76], [132, 84], [140, 90]]]) courbe(a, 4);
        for (p = [[[60, 34], [54, 16]], [[72, 32], [68, 12]], [[84, 32], [82, 12]], [[96, 34], [98, 14]], [[108, 36], [114, 18]]])
            trait(p, 4.5);
        courbe([[116, 40], [124, 32], [132, 28], [140, 30]], 4);
    } else scale(k) translate([122, 54]) circle(r = 3.6, $fn = 24);
}

// ---------------------------------------------------------------- récif (repris de reef-bottom.svg, base en v = 0)
// k = mm par unité du SVG ; épaisseur des traits en mm (≥ 1,2 pour l'impression)
module acropora(k) scale(k) {
    polygon([[10, 0], [18, 60], [2, 100], [10, 104], [24, 70], [30, 115], [40, 113], [35, 65], [52, 95], [60, 90], [42, 50], [38, 0]]);
    for (c = [[6, 102], [35, 115], [57, 93]]) translate(c) circle(r = 7, $fn = 24);
}
module algue(k, w = 1.4) {
    courbe([[10, 0], [0, 40], [30, 60], [15, 100]] * k, w);
    courbe([[15, 100], [5, 125], [25, 140], [20, 165]] * k, w);
    courbe([[35, 0], [50, 35], [25, 60], [40, 90]] * k, w);
    courbe([[40, 90], [50, 110], [35, 125], [45, 145]] * k, w);
}
module cerveau(k, couche) {
    if (couche == 0) scale(k) intersection() { translate([70, 0]) scale([70, 45]) circle(r = 1, $fn = 64); square([140, 50]); }
    else for (j = [0 : 2]) trait([for (i = [0 : 16]) [k * (22 + i * 6 - j * 6 + (j == 1 ? 3 : 0)), k * (10 + 11 * j + 3 * sin(i * 60))]
                                   ], 0.9);
}
module tubes(k) scale(k) for (t = [[0, 60], [20, 80], [40, 50]]) translate([t[0], 0]) hull() { square([16, 1]); translate([8, t[1] - 8]) circle(r = 8, $fn = 24); }
module gorgone(k, w = 1.2) {
    for (s = [[[40, 0], [40, 60]], [[40, 40], [10, 90]], [[40, 45], [70, 95]], [[25, 65], [0, 80]], [[55, 70], [85, 82]],
              [[40, 60], [40, 115]], [[30, 90], [18, 118]], [[50, 92], [64, 120]]]) trait(s * k, w);
}
module anemone(k, w = 1.5) {
    for (q = [[[25, 0], [17, 30], [5, 42]], [[31, 0], [29, 34], [23, 50]], [[37, 0], [41, 34], [47, 50]], [[43, 0], [53, 30], [65, 40]], [[34, 0], [35, 40], [35, 55]]])
        courbe([q[0], q[0] + 2 / 3 * (q[1] - q[0]), q[2] + 2 / 3 * (q[1] - q[2]), q[2]] * k, w);
    translate([34 * k, 0]) scale([22 * k, 8 * k]) intersection() { circle(r = 1, $fn = 32); translate([-1, 0]) square(2); }
}
module bulles(liste, couche) {
    for (b = liste) translate([b[0], b[1]]) if (couche == 0) circle(d = b[2], $fn = 24); else circle(d = b[2] * 0.45, $fn = 16);
}

// ---------------------------------------------------------------- scènes
// flanc gauche du boîtier des connecteurs (120 × 89,5, façade à droite) : chirurgien bleu et chelmon vers la façade
module scene_gauche(couche) {
    k = 0.17;
    if (couche == 0) {
        translate([6, 0]) acropora(k);
        translate([20, 0]) algue(k);
        translate([60, 0]) tubes(k);
        translate([76, 0]) gorgone(k);
        translate([96, 0]) anemone(k);
        translate([109, 0]) algue(k);
    }
    translate([33, 0]) cerveau(k, couche);
    translate([40, 42]) chirurgien_bleu(60, couche);
    translate([6, 26]) chelmon(34, couche);
    bulles([[105, 66, 3], [108, 72, 3.6], [104, 78, 2.6], [109, 83, 2.2]], couche);
}
// flanc droit (120 × 89,5, façade à gauche) : dessiné vers la droite puis retourné, chirurgien jaune et poisson-clown
module scene_droite(couche) {
    translate([120, 0]) mirror([1, 0]) {
        k = 0.17;
        if (couche == 0) {
            translate([4, 0]) algue(k);
            translate([16, 0]) gorgone(k);
            translate([62, 0]) acropora(k);
            translate([76, 0]) algue(k);
            translate([90, 0]) tubes(k);
            translate([106, 0]) anemone(k * 0.8);
        }
        translate([36, 0]) cerveau(k * 0.9, couche);
        translate([14, 30]) chirurgien_jaune(46, couche);
        translate([72, 44]) poisson_clown(36, couche);
        bulles([[110, 60, 3], [113, 67, 3.6], [109, 74, 2.6], [114, 80, 2.2], [64, 76, 2.4], [60, 82, 3]], couche);
    }
}
// face arrière de l'équerre du Pi (u de 0 à l, v de 0 à h) ; les vis sont évitées (trous = [[u, v], …])
module scene_equerre(l, h, trous, couche) {
    k = 0.15;
    difference() {
        union() {
            if (couche == 0) {
                translate([3, 0]) algue(k);
                translate([16, 0]) acropora(k);
                translate([48, 0]) tubes(k);
                translate([62, 0]) gorgone(k);
                translate([82, 0]) anemone(k);
            }
            translate([28, 0]) cerveau(k * 0.8, couche);
            translate([l - 40, 21]) lysmata(36, couche);
            translate([l - 38, h - 25]) chirurgien_bleu(26, couche);
            translate([38, 33]) poisson_clown(22, couche);
            bulles([[8, 32, 3], [12, 40, 3.8], [7, 49, 2.6], [13, 57, 3], [9, 65, 2.2]], couche);
        }
        for (t = trous) translate(t) circle(r = 4, $fn = 24);
    }
}

// ---------------------------------------------------------------- framboise (couvercle du boîtier du Pi)
// framboise (dessin maison, pas le logo officiel) : grains gravés serrés, séparés par des arêtes
// de 0,6 mm laissées à la surface, 3 feuilles et la queue ; l = hauteur totale
module framboise(l) {
    k = l / 30;
    pas = 6 * k;
    rangs = [3, 4, 3, 2];                          // en quinconce
    grains = [for (i = [0 : len(rangs) - 1], j = [0 : rangs[i] - 1]) [(j - (rangs[i] - 1) / 2) * pas, -i * pas * 0.87]];
    // grains serrés, séparés par des arêtes de 0,6 mm laissées à la surface
    for (g = grains) translate(g) circle(r = pas / 2 - 0.3, $fn = 32);
    // feuilles (une au milieu, deux couchées) et queue, au-dessus des grains
    for (a = [-62, 0, 62]) translate([0, pas / 2 + 1.2]) rotate(a) hull() {
        translate([0, 0.6 * k]) circle(r = 0.7 * k, $fn = 16);
        translate([0, 4.0 * k]) circle(r = 1.7 * k, $fn = 24);
        translate([0, 7.0 * k]) circle(r = 0.4 * k, $fn = 12);
    }
    translate([-0.6 * k, pas / 2 + 1.2 + 6 * k]) square([1.2 * k, 3 * k]);
}
