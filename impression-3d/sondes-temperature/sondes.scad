// Supports des 2 sondes de température DS18B20 étanches (tube inox Ø 6 × 50 mm, câble Ø 4), à pincer sur une
// vitre de 8 mm, sans vis ni colle : la sonde se clipse dans des pinces en C.
//
// - Sonde de l'EAU (noir) : sur la vitre de la décante, à côté du support de l'osmolateur. Plaque côté eau jusqu'à
//   209 mm sous le haut de la vitre, pince en C en bas : le tube de la sonde y glisse (réglage de la profondeur),
//   le câble (5 à 6 mm) se clipse de face dans 5 clips ouverts sur la plaque et 1 au-dessus de la vitre, puis
//   redescend à l'extérieur.
//   Pas de boîte de soudure (câble d'origine).
// - Sonde de l'AIR (noir, discret) : sur la vitre du fond de l'aquarium, petite pince de 12 mm de large ; la sonde
//   est tenue côté pièce (derrière l'aquarium), à 9 mm de la vitre, pointe en haut, câble qui descend.
//
// Repère : x = largeur (support de l'eau imprimé sur le côté, x vers le haut ; support de l'air debout, pince sur
// le plateau ; les deux sans support), vitre entre
// y = -vitre - jeu_vitre et y = 0, z = 0 au haut de la vitre.
// Rendu des STL : make impression-3d → sondes-temperature/stl/
// piece = "eau" | "air" | "tout" (les 2 supports montés, sondes et vitres schématiques).

use <../osmolateur/osmolateur.scad>

piece = "tout";
$fn = 48;

noir  = "#1E1E1E";

/* [Vitre et sonde] */
vitre = 8;
jeu_vitre = 0.3;
g = vitre + jeu_vitre;
h_vitre = 340;          // décante
niveau_eau = 150;
tube = [6, 50];         // tube inox de la sonde (Ø, longueur)
cable_d = 6;            // câble de la sonde : 5 à 6 mm (mesuré par l'utilisateur)
cable_clip = [6.4, 4.4];   // clips du câble : Ø intérieur, ouverture (le câble s'y enfonce de face, sans l'enfiler)
pince_jeu = 0.1;        // Ø 6,1 : la sonde glisse en forçant un peu
pince_ouv = 4.8;        // ouverture de la pince en C (le tube s'y clipse)
pince_ep = 2;
goutte_epais = 1.2;      // surépaisseur de la mâchoire de la pince de l'eau (côté du haut à l'impression)
goutte_tronque = 0.8;    // goutte du trou de la pince de l'eau, tronquée à r + 0,8 (pont de ≈ 0,9 mm)

/* [Sonde de l'eau] */
We = 24;                // largeur (gousset de la pince compris)
ep = 5;                 // plaque côté eau
pont = 4;               // au-dessus de la vitre
jambe = 25;
ep_jambe = 4;
z_bas = -209;           // bas de la plaque ; 221 mm de long : imprimé sur le côté en diagonale du plateau
clip_eau = 12;          // longueur de la pince du tube, en bas de la plaque
ponts_z = [-30, -70, -110, -150, -190];
pont_l = 8;             // longueur des clips du câble
grav = 0.6;

/* [Sonde de l'air] */
Wa = 12;
air_int = 12;           // patte côté aquarium (reste au-dessus de l'eau)
air_ext = 66;           // patte côté pièce
air_ep = 3.5;
air_clips = [[-64, -56], [-30, -22]];   // 2 pinces (bas, haut)
air_tube_bas = -62;     // bout câble du tube ; pointe à -12

y_ext = -(g + ep_jambe);
r_clip = (tube[0] + pince_jeu) / 2;

// pince en C (plan x, y), centre à l'origine, ouverte vers +y, fixée vers -y sur une paroi à y = -dos ;
// gousset : dessous à 45° vers -x (pièce imprimée sur le côté, x vers le haut) ; goutte : haut du trou en goutte
// tronquée vers +x (trou couché à l'impression : pas d'arc dans le vide, petit vide au-dessus du tube)
module pince_c_2d(dos, gousset = false, goutte = false, rc = r_clip, ouv = pince_ouv) {
    r = rc + pince_ep;
    difference() {
        union() {
            circle(r = r);
            translate([-r * 0.8, -dos - 0.5]) square([2 * r * 0.8, dos + 0.5]);
            // goutte : mâchoire côté +x épaissie par l'extérieur (face tournée vers le haut à l'impression)
            if (goutte) intersection() { circle(r = r + goutte_epais); translate([0, -dos - 0.5]) square([r + goutte_epais, dos + r + goutte_epais + 1]); }
            if (gousset) hull() {
                circle(r = r);
                translate([-(r * sqrt(2) + dos), -dos - 0.5]) square([r * sqrt(2) + dos, 0.5]);
            }
        }
        circle(r = rc);
        if (goutte) intersection() {
            hull() { circle(r = rc); translate([rc * sqrt(2), 0]) circle(r = 0.01); }
            translate([-rc, -rc]) square([2 * rc + goutte_tronque, 2 * rc]);
        }
        // ouverture, évasée pour clipser
        // (goutte : lèvre côté +x évasée à 45°, sinon elle pend à l'impression)
        H = r + (goutte ? goutte_epais : 0) + 0.1;
        polygon([[-ouv / 2, 0], [ouv / 2, 0], [ouv / 2 + (goutte ? H : 2), H], [-ouv / 2 - 2, H]]);
    }
}

// pente à 45° au-dessus d'une pince en C (repère de pince_c_2d, z = 0 sur la face de la pince) : la pince
// imprimée tête en bas ne déborde plus de la patte dans le vide ; percée du trou du tube et fendue comme la pince
module pince_pente(dos) {
    r = r_clip + pince_ep;
    h = r + dos + 0.5;   // course horizontale = hauteur : 45°
    difference() {
        hull() {
            linear_extrude(0.01) { circle(r = r); translate([-r * 0.8, -dos - 0.5]) square([2 * r * 0.8, dos + 0.5]); }
            translate([0, 0, h]) linear_extrude(0.01) translate([-r * 0.8, -dos - 0.5]) square([2 * r * 0.8, 0.5]);
        }
        translate([0, 0, -1]) cylinder(r = r_clip, h = h + 2);
        translate([0, 0, -1]) linear_extrude(h + 2) polygon([[-pince_ouv / 2, 0], [pince_ouv / 2, 0],
            [pince_ouv / 2 + 2, r + 0.1], [-pince_ouv / 2 - 2, r + 0.1]]);
    }
}

// clip ouvert du câble (demande de l'utilisateur : câble de 5 à 6 mm, à clipser sans l'enfiler) : pince en C de
// pince_c_2d (gousset à 45° et haut du trou en goutte : imprimée sur le côté sans support), ouverte vers l'avant
r_cable = cable_clip[0] / 2;
dos_cable = r_cable + 1.2;
module clip_cable_2d() pince_c_2d(dos_cable, true, true, r_cable, cable_clip[1]);

// ---------------------------------------------------------------- sonde de l'eau
module eau_profil() {
    conge(1.5) union() {
        arrondi(1.5) translate([0, z_bas]) square([ep, -z_bas + pont]);
        arrondi(1.5) translate([y_ext, -jambe]) square([ep_jambe, jambe + pont]);
        translate([y_ext + 1, 0]) square([ep - y_ext - 1, pont]);
    }
    translate([-g, -jambe + 4]) circle(r = 0.5, $fn = 16);   // bosse de serrage
}

module support_eau() {
    c = We / 2;
    difference() {
        union() {
            profil_x(We) eau_profil();
            // pince du tube, en bas de la plaque
            translate([c, ep + r_clip + 1.2, z_bas]) linear_extrude(clip_eau) pince_c_2d(r_clip + 1.2, true, true);
            // clips ouverts du câble sur la plaque (dans l'axe du tube de la sonde)
            for (z = ponts_z) translate([c, ep + dos_cable, z]) linear_extrude(pont_l) clip_cable_2d();
            // clip ouvert au-dessus de la vitre (ouvert vers le haut), le câble passe vers l'extérieur
            translate([c, -g / 2 + pont_l / 2, pont + dos_cable]) multmatrix([[1, 0, 0, 0], [0, 0, -1, 0], [0, 1, 0, 0]])
                linear_extrude(pont_l) clip_cable_2d();
        }
        // poisson-clown gravé sur la face extérieure de la jambe (visible depuis la pièce)
        translate([c, y_ext + grav, -jambe / 2 + 1]) rotate([90, 0, 0]) linear_extrude(grav + 0.01) poisson(16);
    }
}

// ---------------------------------------------------------------- sonde de l'air
module air_profil() {
    conge(1) union() {
        arrondi(1) translate([0, -air_int]) square([2.5, air_int + 2.5]);
        arrondi(1) translate([-g - air_ep, -air_ext]) square([air_ep, air_ext + 2.5]);
        translate([-g - air_ep + 1, 0]) square([g + air_ep + 1.5, 2.5]);
    }
    translate([0, -air_int + 3]) circle(r = 0.5, $fn = 16);   // bosse de serrage
}

module support_air() {
    profil_x(Wa) air_profil();
    // 2 pinces côté pièce, ouvertes vers l'extérieur
    for (cz = air_clips) translate([Wa / 2, -g - air_ep - r_clip - 1.2, cz[0]]) mirror([0, 1, 0]) {
        linear_extrude(cz[1] - cz[0]) pince_c_2d(r_clip + 1.2);
        translate([0, 0, cz[1] - cz[0]]) pince_pente(r_clip + 1.2);   // dessus ici = dessous à l'impression
    }
}

// ---------------------------------------------------------------- vue d'ensemble
module sonde(z_haut_tube, tete) {
    color("Silver") translate([0, 0, z_haut_tube - tube[1]]) cylinder(d = tube[0], h = tube[1]);
    color("DimGray") translate([0, 0, tete ? z_haut_tube : z_haut_tube - tube[1] - 30]) cylinder(d = cable_d, h = 30);
}

module ensemble() {
    // sonde de l'eau : vitre de la décante, eau
    color(noir) support_eau();
    translate([We / 2, ep + r_clip + 1.2, 0]) sonde(z_bas + clip_eau, true);
    color("LightBlue", 0.35) translate([-15, -vitre, -h_vitre + 120]) cube([We + 30, vitre, h_vitre - 120]);
    color("DeepSkyBlue", 0.25) translate([-15, 0, -h_vitre + 120]) cube([We + 30, 40, niveau_eau - 120]);
    // sonde de l'air : vitre du fond de l'aquarium (pointe en haut, câble vers le bas)
    translate([70, 0, 0]) {
        color(noir) support_air();
        translate([Wa / 2, -g - air_ep - r_clip - 1.2, 0]) sonde(air_tube_bas + tube[1], false);
        color("LightBlue", 0.35) translate([-15, -vitre, -100]) cube([Wa + 30, vitre, 100]);
    }
}

if (piece == "eau") rotate([0, -90, 0]) support_eau();       // sur le côté : sans support
else if (piece == "air") translate([0, 0, 2.5]) rotate([180, 0, 0]) support_air();   // debout, pince sur le plateau
else ensemble();

// ---------------------------------------------------------------- vérifications
assert(We / 2 - (r_clip + pince_ep) * sqrt(2) - (r_clip + 1.2) >= 0, "gousset de la pince hors de la plaque");
assert(We / 2 - (r_cable + pince_ep) * sqrt(2) - dos_cable >= -0.01, "gousset des clips du câble hors de la plaque");
assert(We / 2 + r_cable + pince_ep + goutte_epais <= We, "clips du câble plus larges que la plaque");
assert(cable_clip[1] < 5 - 0.4 && cable_clip[0] > 6, "clips du câble : le câble de 5 à 6 mm doit entrer en forçant et rester pris");
// posé sur le côté, en diagonale du plateau de 180 (3 mm de marge par côté) : longueur + largeur (≈ 25,2) ≤ 174 × √2
assert((pont + 7.5 - z_bas + 25.2) / sqrt(2) <= 174, "support de l'eau trop long pour la diagonale du plateau");
assert(h_vitre + z_bas + clip_eau - tube[1] <= niveau_eau - 15, "pointe de la sonde trop près de la surface");
assert(ponts_z[len(ponts_z) - 1] >= z_bas + clip_eau + 2, "pont sur la pince");
// pentes des pinces de l'air : sous la pince suivante et sous le haut de la patte
pente_h = r_clip + pince_ep + r_clip + 1.2 + 0.5;
for (i = [0 : len(air_clips) - 1]) assert(air_clips[i][1] + pente_h <= (i < len(air_clips) - 1 ? air_clips[i + 1][0] : -2.5), "pente de pince sur la pince suivante");
assert(r_clip + goutte_tronque < r_clip + pince_ep - 0.5, "goutte de la pince de l'eau trop haute");
assert(We / 2 + r_clip + pince_ep + goutte_epais <= We, "pince de l'eau plus large que la plaque");
