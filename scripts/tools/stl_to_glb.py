#!/usr/bin/env python3
"""Modèle 3D de la page Filtre à rouleau : STL d'assemblage -> public/build/models/filtre-rouleau.glb (allégé, pièces groupées).

Outil ponctuel, hors appli (dépendances : pip install trimesh scipy "numpy<2" "fast-simplification==0.1.7").
  python3 scripts/tools/stl_to_glb.py Assembly_all.stl public/build/models/filtre-rouleau.glb
Groupes (noms des maillages, couleurs appliquées par public/build/js/filtre-rouleau-3d.js) : corps, papier, flasques, moteur.
Penser à refaire l'image fixe public/build/img/filtre-rouleau.png (capture du modèle) si le modèle change.
"""
import sys

import fast_simplification
import numpy as np
import trimesh
from scipy.sparse import coo_matrix
from scipy.sparse.csgraph import connected_components


def main(src, dst, target_faces=60000):
    mesh = trimesh.load(src)
    v, f = fast_simplification.simplify(mesh.vertices.astype(np.float32), mesh.faces, target_reduction=1 - target_faces / len(mesh.faces))
    mesh = trimesh.Trimesh(v, f, process=True)

    adj = mesh.face_adjacency
    n = len(mesh.faces)
    _, labels = connected_components(coo_matrix((np.ones(len(adj)), (adj[:, 0], adj[:, 1])), shape=(n, n)), directed=False)

    groups = {'corps': [], 'papier': [], 'flasques': [], 'moteur': []}
    for i in range(labels.max() + 1):
        part = mesh.submesh([np.where(labels == i)[0]], append=True, repair=False)
        dims, c = sorted(part.extents), part.centroid
        if c[1] < 400:
            continue  # pièce isolée, hors du filtre
        if c[0] < -60:
            groups['moteur'].append(part)
        elif dims[0] < 6 and dims[1] > 80:
            groups['flasques'].append(part)
        elif c[2] > 400 and part.extents[0] > 120:
            groups['papier'].append(part)
        else:
            groups['corps'].append(part)

    everything = trimesh.util.concatenate([p for parts in groups.values() for p in parts])
    center = everything.bounds.mean(axis=0)
    y_up = trimesh.transformations.rotation_matrix(-np.pi / 2, [1, 0, 0])  # STL en Z vers le haut, three.js en Y
    scene = trimesh.Scene()
    for name, parts in groups.items():
        if parts:
            group = trimesh.util.concatenate(parts)
            group.apply_translation(-center)
            group.apply_transform(y_up)
            scene.add_geometry(group, geom_name=name, node_name=name)
    scene.export(dst)
    print('%s : %d faces' % (dst, sum(len(p.faces) for parts in groups.values() for p in parts)))


if __name__ == '__main__':
    main(sys.argv[1], sys.argv[2])
