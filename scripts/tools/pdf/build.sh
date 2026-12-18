#!/bin/sh
# Régénère les notices PDF depuis le code (make notices) :
#   impression-3d/boitier-myreefpi/notices/fiche-de-soudure-gx12.pdf  (fiche_soudure.php + plan_broches.php)
#   impression-3d/boitier-myreefpi/notices/guide-percage-plaque.pdf   (guide_percage.py)
#   impression-3d/boitier-myreefpi-v2/notices/notice-de-montage.pdf   (notice_boitier_v2.php + vues scenes-v2.scad)
# Il faut le conteneur myreefpi-web démarré (make up), Docker et Google Chrome (variable CHROME pour un autre chemin).
# Les notices de montage du boîtier v1 et du filtre à rouleau n'ont plus de générateur : PDF seulement.
set -eu
cd "$(dirname "$0")/../../.."
CHROME=${CHROME:-"/Applications/Google Chrome.app/Contents/MacOS/Google Chrome"}
OUT=var/pdf
V1=impression-3d/boitier-myreefpi/notices
V2=impression-3d/boitier-myreefpi-v2/notices
mkdir -p "$OUT/img" "$OUT/chrome" "$V2"

echo "› vues 3D du boîtier v2"
docker run --rm -v "$PWD":/w -w /w openscad/openscad:dev sh -c '
  v() { openscad --render --backend=manifold --colorscheme=Tomorrow --imgsize=1400,1050 --viewall --autocenter \
        --camera=$2 -D "scene=\"$1\"" -o var/pdf/img/v2-$1.png scripts/tools/pdf/scenes-v2.scad >/dev/null 2>&1 || exit 1; }
  v ensemble 170,260,200,0,0,0 && v relais 150,260,140,0,0,0 && v platine 120,300,160,0,0,0 && v couvercle 170,260,160,0,0,0'

echo "› pages HTML"
docker exec myreefpi-web sh -c "php scripts/tools/pdf/fiche_soudure.php . $OUT/fiche.html \
  && php scripts/tools/pdf/plan_broches.php . $OUT/plan.html \
  && php scripts/tools/pdf/notice_boitier_v2.php . $OUT/notice-v2.html"
python3 -I scripts/tools/pdf/guide_percage.py "$OUT/guide.html"

echo "› PDF (Chrome)"
for f in fiche plan notice-v2 guide; do
  "$CHROME" --headless --disable-gpu --no-pdf-header-footer --user-data-dir="$PWD/$OUT/chrome" \
    --print-to-pdf="$PWD/$OUT/$f.pdf" "file://$PWD/$OUT/$f.html" 2>/dev/null
done

docker run --rm -v "$PWD":/w -w /w python:3.13-slim sh -c '
  pip -q install --root-user-action=ignore pypdf >/dev/null 2>&1
  python -I scripts/tools/pdf/merge.py '"$V1"'/fiche-de-soudure-gx12.pdf "MyReefPi : fiche de soudure GX-12 et broches du Raspberry Pi 4" var/pdf/fiche.pdf var/pdf/plan.pdf
  python -I scripts/tools/pdf/merge.py '"$V1"'/guide-percage-plaque.pdf "Guide de perçage : plaque à souder" var/pdf/guide.pdf
  python -I scripts/tools/pdf/merge.py '"$V2"'/notice-de-montage.pdf "Boîtier MyReefPi v2 : notice de montage" var/pdf/notice-v2.pdf'
