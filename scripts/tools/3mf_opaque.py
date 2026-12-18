"""Rend opaques les couleurs d'un 3MF exporté par OpenSCAD (displaycolor="#RRGGBB00" → "#RRGGBBFF").

Usage : python3 scripts/tools/3mf_opaque.py impression-3d/boitier-myreefpi/stl/assemblage.3mf
"""
import re
import sys
import zipfile
from pathlib import Path

chemin = Path(sys.argv[1])
with zipfile.ZipFile(chemin) as source:
    fichiers = {nom: source.read(nom) for nom in source.namelist()}
for nom, contenu in fichiers.items():
    if nom.endswith('.model'):
        fichiers[nom] = re.sub(rb'(displaycolor="#[0-9A-Fa-f]{6})00"', rb'\1FF"', contenu)
with zipfile.ZipFile(chemin, 'w', zipfile.ZIP_DEFLATED) as cible:
    for nom, contenu in fichiers.items():
        cible.writestr(nom, contenu)
