#!/usr/bin/env python3
"""Modèle 3D de la page Filtre à rouleau : assemblage 3MF en couleurs -> public/build/models/filtre-rouleau.glb (allégé).

Outil ponctuel, hors appli (dépendances : pip install trimesh scipy "numpy<2" "fast-simplification==0.1.7").
  python3 scripts/tools/3mf_to_glb.py impression-3d/roller-filter-triangle/stl/Assembly_triangle.3mf public/build/models/filtre-rouleau.glb
Le 3MF d'OpenSCAD est un seul objet avec une couleur par triangle (basematerials) : les triangles sont regroupés par
couleur en maillages nommés (corps = noir, rouge, papier = blanc, papier_sale = beige, tuyaux = bleu clair), couleurs
appliquées par public/build/js/filtre-rouleau-3d.js.
Penser à refaire l'image fixe public/build/img/filtre-rouleau.png (capture du modèle) si le modèle change.
"""
import re
import sys
import zipfile

import fast_simplification
import numpy as np
import trimesh

# couleur du 3MF (displaycolor) -> nom du maillage
NAMES = {'1E1E1E': 'corps', 'C81E1E': 'rouge', 'F5F5F5': 'papier', 'D2B48C': 'papier_sale', 'B0C4DE': 'tuyaux'}


def main(src, dst, target_faces=90000):
    xml = zipfile.ZipFile(src).read('3D/3dmodel.model').decode()
    colors = [c[:6].upper() for c in re.findall(r'<base [^>]*displaycolor="#([0-9A-Fa-f]{6,8})"', xml)]
    v = np.array(re.findall(r'<vertex x="([^"]+)" y="([^"]+)" z="([^"]+)"', xml), dtype=np.float64)
    tri = re.findall(r'<triangle v1="(\d+)" v2="(\d+)" v3="(\d+)"(?: pid="\d+")?(?: p1="(\d+)")?', xml)
    f = np.array([t[:3] for t in tri], dtype=np.int64)
    p = np.array([int(t[3] or 0) for t in tri])
    total = len(f)

    center = (v.min(axis=0) + v.max(axis=0)) / 2
    y_up = trimesh.transformations.rotation_matrix(-np.pi / 2, [1, 0, 0])  # 3MF en Z vers le haut, three.js en Y
    scene = trimesh.Scene()
    kept = 0
    for idx in np.unique(p):
        name = NAMES.get(colors[idx], 'corps')
        faces = f[p == idx]
        used, inverse = np.unique(faces, return_inverse=True)
        verts, faces = v[used].astype(np.float32), inverse.reshape(-1, 3)
        share = max(200, int(target_faces * len(faces) / total))
        if len(faces) > share * 1.2:
            verts, faces = fast_simplification.simplify(verts, faces, target_reduction=1 - share / len(faces))
        mesh = trimesh.Trimesh(verts, faces, process=True)
        mesh.apply_translation(-center)
        mesh.apply_transform(y_up)
        scene.add_geometry(mesh, geom_name=name, node_name=name)
        kept += len(mesh.faces)
    scene.export(dst)
    print('%s : %d faces (sur %d)' % (dst, kept, total))


if __name__ == '__main__':
    main(sys.argv[1], sys.argv[2])
