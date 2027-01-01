#!/bin/sh
# Makes assets/parts/{dark,light}/<part>.webp, the small pictures of the opened parts, and lib/car/inside/contents.dart.
# To be run again after a part was changed. Needs Flutter, and Python with Pillow.
set -e
cd "$(dirname "$0")/.."
OUT=$(mktemp -d)
export OUT
flutter test --no-pub tool/part_pictures.dart
mkdir -p assets/parts/dark assets/parts/light
python3 - "$OUT" <<'PY'
import multiprocessing, pathlib, sys
from PIL import Image

def shrink(png):
    look, part = png.stem.split('-', 1)
    # drawn three times as large and made smaller here: that smooths the edges
    Image.open(png).convert('RGBA').resize((360, 252), Image.LANCZOS).save(f'assets/parts/{look}/{part}.webp', quality=78, alpha_quality=80, method=6)

with multiprocessing.Pool(3) as pool:
    pool.map(shrink, sorted(pathlib.Path(sys.argv[1]).glob('*.png')))
PY
rm -r "$OUT"
