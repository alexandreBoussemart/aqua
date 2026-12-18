# Guide de perçage 1:1 de la plaque à souder du boîtier MyReefPi v1 (notices/guide-percage-plaque.pdf ; make notices)
import sys
L, H = 60, 40          # plaque (mm)
EX, EY = 56, 36        # entraxe des colonnes
m = ((L - EX) / 2, (H - EY) / 2)
trous = [(m[0], m[1]), (L - m[0], m[1]), (m[0], H - m[1]), (L - m[0], H - m[1])]

def gabarit(titre):
    p = 12  # marge du dessin (mm)
    W, Hh = L + 2 * p, H + 2 * p
    s = [f'<svg width="{W}mm" height="{Hh}mm" viewBox="{-p} {-p} {W} {Hh}" class="gab">']
    # plaque (y vers le bas en SVG : on dessine vue de dessus, façade en bas)
    s.append(f'<rect x="0" y="0" width="{L}" height="{H}" class="pl"/>')
    # quadrillage 2,54 indicatif, partant du coin (la grille réelle peut être décalée)
    for i in range(1, 24):
        x = i * 2.54
        if x < L: s.append(f'<line x1="{x:.2f}" y1="0" x2="{x:.2f}" y2="{H}" class="gr"/>')
    for j in range(1, 16):
        y = j * 2.54
        if y < H: s.append(f'<line x1="0" y1="{y:.2f}" x2="{L}" y2="{y:.2f}" class="gr"/>')
    for (x, y) in trous:
        Y = H - y
        s.append(f'<circle cx="{x}" cy="{Y}" r="1.25" class="tr"/>')
        s.append(f'<line x1="{x-4}" y1="{Y}" x2="{x+4}" y2="{Y}" class="cx"/><line x1="{x}" y1="{Y-4}" x2="{x}" y2="{Y+4}" class="cx"/>')
        s.append(f'<circle cx="{x}" cy="{Y}" r="0.25" class="pt"/>')
    # cotes
    s.append(f'<line x1="{m[0]}" y1="{-6}" x2="{L-m[0]}" y2="{-6}" class="ct" marker-start="url(#f)" marker-end="url(#f)"/>')
    s.append(f'<text x="{L/2}" y="{-7.2}" class="tx">{EX} mm entre axes</text>')
    s.append(f'<line x1="{L+6}" y1="{m[1]}" x2="{L+6}" y2="{H-m[1]}" class="ct" marker-start="url(#f)" marker-end="url(#f)"/>')
    s.append(f'<text x="{L+7.6}" y="{H/2}" class="tx" transform="rotate(90 {L+7.6} {H/2})">{EY} mm entre axes</text>')
    s.append(f'<text x="{L/2}" y="{H+5.5}" class="tx b">▼ côté FAÇADE (connecteurs GX-12) ▼</text>')
    s.append(f'<text x="{L/2}" y="{H/2-1.5}" class="tx g">{titre}</text>')
    s.append(f'<text x="{L/2}" y="{H/2+3}" class="tx s">plaque {L} × {H} mm · 4 trous Ø 2,5 à {m[0]:g} mm des bords</text>')
    s.append('</svg>')
    return '\n'.join(s)

html = f'''<!DOCTYPE html><html lang="fr"><head><meta charset="utf-8"><title>Guide de perçage : plaque à souder</title>
<style>
@page {{ size: A4; margin: 12mm; }}
body {{ font-family: -apple-system, "Helvetica Neue", Arial, sans-serif; font-size: 9.5pt; color: #111; margin: 0; }}
h1 {{ font-size: 17pt; margin: 0 0 1mm; color: #1f4e79; }}
.sub {{ color: #555; margin: 0 0 4mm; }}
.warn {{ border: 0.4mm solid #E8590C; background: #FFF4E6; padding: 2mm 3mm; border-radius: 2mm; margin: 0 0 4mm; }}
.row {{ display: flex; gap: 6mm; align-items: flex-start; justify-content: center; margin: 2mm 0 5mm; }}
.gab {{ display: block; }}
.gab .pl {{ fill: #f3e3cf; stroke: #000; stroke-width: 0.3; }}
.gab .gr {{ stroke: #c9a77c; stroke-width: 0.08; }}
.gab .tr {{ fill: #fff; stroke: #C81E1E; stroke-width: 0.25; }}
.gab .cx {{ stroke: #C81E1E; stroke-width: 0.15; }}
.gab .pt {{ fill: #000; }}
.gab .ct {{ stroke: #1971c2; stroke-width: 0.2; }}
.gab .tx {{ font-size: 2.6px; text-anchor: middle; fill: #1971c2; font-weight: 600; }}
.gab .tx.b {{ fill: #333; }} .gab .tx.g {{ fill: #8a5a2b; font-size: 3.4px; }} .gab .tx.s {{ fill: #8a5a2b; font-size: 2.3px; font-weight: 400; }}
.check {{ display: flex; gap: 8mm; align-items: center; margin: 2mm 0 4mm; }}
ol li {{ margin: 1mm 0; }}
.cut {{ border-top: 0.3mm dashed #999; margin: 3mm 0; position: relative; }}
.cut span {{ position: absolute; top: -2.2mm; left: 0; background: #fff; padding-right: 2mm; color: #999; font-size: 8pt; }}
table {{ border-collapse: collapse; font-size: 9pt; }} td, th {{ border: 0.2mm solid #ccc; padding: 1mm 2.5mm; text-align: center; }}
</style></head><body>
<h1>Guide de perçage : plaque à souder du boîtier MyReefPi</h1>
<p class="sub">MyReefPi · plaque à pastilles 4 × 6 cm vissée sur les 4 colonnes du fond du boîtier, devant la carte en T · gabarit à l'échelle 1:1</p>
<div class="warn"><b>Imprimer à 100 % (« taille réelle »)</b>, jamais « ajuster à la page ». Vérifier avec la règle ci-dessous : le trait doit mesurer <b>exactement 100 mm</b> et le carré <b>50 mm</b> de côté.</div>
<div class="check">
<svg width="104mm" height="10mm" viewBox="-2 -6 104 10"><line x1="0" y1="0" x2="100" y2="0" stroke="#000" stroke-width="0.4"/>
{''.join(f'<line x1="{i}" y1="0" x2="{i}" y2="{-3 if i % 10 == 0 else -1.5}" stroke="#000" stroke-width="0.2"/>' for i in range(0, 101, 5))}
<text x="50" y="3.5" font-size="2.8" text-anchor="middle">100 mm</text></svg>
<svg width="52mm" height="52mm" viewBox="-1 -1 52 52"><rect x="0" y="0" width="50" height="50" fill="none" stroke="#000" stroke-width="0.4"/><text x="25" y="26" font-size="3" text-anchor="middle">50 × 50 mm</text></svg>
<table><tr><th>Trou</th><th>x</th><th>y</th></tr>
{''.join(f'<tr><td>{n}</td><td>{x:g} mm</td><td>{y:g} mm</td></tr>' for n, (x, y) in zip('ABCD', trous))}
<tr><td colspan="3" style="font-size:8pt;color:#555">depuis le coin avant gauche de la plaque</td></tr></table>
</div>
<div class="row">{gabarit("Gabarit 1")}{gabarit("Gabarit 2 (rechange)")}</div>
<div class="cut"><span>✂</span></div>
<ol>
<li><b>Si ta plaque a déjà 4 trous aux coins</b> : poser la plaque sur le gabarit. Si ses trous tombent sur les croix rouges (56 × 36 mm entre axes), <b>rien à percer</b>. Sinon, mesurer l'entraxe : je règle les colonnes du boîtier dessus (<code>plaque_trous</code>) avant l'impression.</li>
<li>Découper un gabarit au ras du rectangle de la plaque, le scotcher <b>bord à bord</b> sur la plaque (côté pastilles ou côté composants, peu importe : les trous sont symétriques).</li>
<li>Pointer le centre de chaque croix au <b>pointeau</b> ou avec un clou (le foret ne glisse pas).</li>
<li>Percer au <b>foret Ø 2,5 mm</b> (vis M2 : passage libre), plaque posée sur une chute de bois, à vitesse moyenne. Ébavurer.</li>
<li>Garder libres les pastilles autour des trous : la tête de vis et la colonne Ø 8 les recouvrent (environ 4 mm autour du centre).</li>
<li>Poser la plaque sur les 4 colonnes, côté composants vers le haut, et la visser : <b>4 vis M2 × 6 autotaraudeuses</b>, sans forcer.</li>
</ol>
<p class="sub">Le quadrillage brun (pas de 2,54 mm) est indicatif : sur une vraie plaque, la grille peut être décalée de quelques dixièmes. Seuls les bords de la plaque et les croix font foi.</p>
</body></html>'''
open(sys.argv[1], "w").write(html)