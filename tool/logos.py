#!/usr/bin/env python3
"""Makes assets/logos/<make>.webp, the emblem of each make, and lib/data/make_colors.dart, the light behind it,
from the open logo collection https://github.com/filippofilip95/car-logos-dataset (MIT).
The logos themselves belong to the car companies.

    git clone --depth 1 https://github.com/filippofilip95/car-logos-dataset ../car-logos-dataset
    python3 -I tool/logos.py ../car-logos-dataset

The name of the make is always written beside the emblem, so a wordmark under or beside it is cut off:
at the size of a list it would only make the emblem smaller.
"""
import colorsys
import pathlib
import sys

from PIL import Image, ImageChops

ROOT = pathlib.Path(__file__).resolve().parent.parent
SIZE = 256  # pixels of the longer side
SLUG = {"mercedes": "mercedes-benz", "landrover": "land-rover", "gac": "gac-group", "baic": "baic-motor"}
TOP = """lexus hyundai genesis infiniti honda acura mitsubishi mazda suzuki subaru daewoo ssangyong chevrolet cadillac buick
    pontiac mercury ram tesla mercedes skoda seat porsche citroen renault opel jaguar chery geely ikco""".split()
BESIDE = "daihatsu lincoln changan gac dongfeng baic exeed".split()
WHOLE = """toyota kia nissan isuzu gmc hummer ford dodge chrysler jeep bmw mini volkswagen audi peugeot fiat volvo landrover lada
    mg haval jetour jac byd hongqi faw saipa""".split()


# emblems that are only black or silver get the colour the company is known by, or a cool silver
KNOWN = {
    "toyota": "EB0A1E", "hyundai": "0A5BD3", "kia": "E0263C", "nissan": "D8173A", "honda": "E40521", "mazda": "D0213C", "audi": "E0002A",
    "citroen": "DA291C", "renault": "FFCC33", "opel": "F7D417", "peugeot": "2E7DD7", "volvo": "2F6FB5", "mercedes": "28B5C9", "acura": "B9C2CF",
    "seat": "E3352B", "ram": "D4333B", "jac": "D3122E", "chery": "D7182A", "geely": "2C7BE5", "gac": "D9232E", "baic": "DB2B2B", "jetour": "35B6C6",
    "dodge": "D7262B", "hummer": "F2B01E", "mini": "7BC24A", "chrysler": "4C8FD8", "lada": "3C8CE0", "daewoo": "3E7BD6",
}
SILVER = "9FB1CC"


def light_of(im):
    """The strongest colour of the emblem, bright enough to be seen as a light."""
    im = im.copy()
    im.thumbnail((64, 64))
    bins = {}
    for r, g, b, a in im.get_flattened_data():
        h, s, v = colorsys.rgb_to_hsv(r / 255, g / 255, b / 255)
        if a > 120 and s > .45 and v > .2:
            bins.setdefault(int(h * 24) % 24, []).append((h, s, v))
    solid = sum(a > 120 for *_, a in im.get_flattened_data())
    best = max(bins.values(), key=len, default=[])
    if len(best) < solid * .08:
        return SILVER
    hue = sorted(p[0] for p in best)[len(best) // 2]
    return "".join(f"{round(c * 255):02X}" for c in colorsys.hsv_to_rgb(hue, .82, .92))


def clear_white(im):
    """A picture on white: the white becomes transparent."""
    r, g, b = im.split()
    alpha = ImageChops.invert(ImageChops.darker(ImageChops.darker(r, g), b))
    out = Image.new("RGBA", im.size)
    src, a, dst = im.load(), alpha.load(), out.load()
    for y in range(im.height):
        for x in range(im.width):
            k = a[x, y]
            if k >= 6:
                dst[x, y] = tuple(max(0, min(255, round(255 - (255 - c) * 255 / k))) for c in src[x, y]) + (k,)
    return out


def trim(im):
    return im.crop(im.getchannel("A").point(lambda v: 255 if v > 14 else 0).getbbox())


def first_part(im, axis, widest=False):
    """What comes before the first gap (or the widest one), from the top (axis 0) or from the side (axis 1)."""
    alpha = im.getchannel("A").point(lambda v: 255 if v > 14 else 0)
    n, across = (im.height, im.width) if axis == 0 else (im.width, im.height)
    empty = [alpha.crop((0, i, im.width, i + 1) if axis == 0 else (i, 0, i + 1, im.height)).getbbox() is None for i in range(n)]
    gaps, i = [], round(n * .2)
    while i < n:
        j = i
        while j < n and empty[j]:
            j += 1
        if j - i >= max(2, round(n * .012)):
            gaps.append((j - i, i))
        i = j + 1
    if gaps:
        cut = (max(gaps) if widest else gaps[0])[1]
        return trim(im.crop((0, 0, im.width, cut) if axis == 0 else (0, 0, cut, im.height)))
    raise SystemExit(f"no gap found in a picture of {im.size}")


def main():
    source = pathlib.Path(sys.argv[1]) / "logos/original"
    out = ROOT / "assets/logos"
    out.mkdir(parents=True, exist_ok=True)
    total, lights = 0, {}
    for make in TOP + BESIDE + WHOLE:
        slug = SLUG.get(make, make)
        path = next(p for p in (source / f"{slug}.png", source / f"{slug}.jpg") if p.exists())
        im = Image.open(path)
        im = trim(clear_white(im) if im.mode == "RGB" else im.convert("RGBA"))
        if make not in WHOLE:
            im = first_part(im, 0 if make in TOP else 1, widest=make == "exeed")  # its emblem is a word with gaps of its own
        lights[make] = KNOWN.get(make) or light_of(im)
        im.thumbnail((SIZE, SIZE), Image.LANCZOS)
        target = out / f"{make}.webp"
        im.save(target, "WEBP", quality=88, method=6)
        total += target.stat().st_size
    rows = "".join(f"  '{m}': 0xFF{c},\n" for m, c in sorted(lights.items()))
    (ROOT / "lib/data/make_colors.dart").write_text(
        f"/// The light behind the emblem of each make. Written by tool/logos.py.\nconst makeColors = {{\n{rows}}};\n", encoding="utf-8")
    print(f"{len(lights)} logos, {total // 1024} KB")


if __name__ == "__main__":
    main()
