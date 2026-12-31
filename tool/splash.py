"""Writes the drawings of the opening animation into web/index.html: the sign of lib/ui/mark.dart, and the name and
the line below it as outlines, so that the page can show them before anything else is downloaded.

Usage: pip install uharfbuzz && python3 tool/splash.py
"""
import re
from pathlib import Path

import uharfbuzz as hb

ROOT = Path(__file__).resolve().parent.parent
FONTS = ROOT / 'assets/fonts'


def num(v):
    return f'{v:.1f}'.rstrip('0').rstrip('.')


def outline(text, font, size):
    """The text in one path, with its left end at 0 and its baseline at 0. Returns (path, width)."""
    face = hb.Face(hb.Blob.from_file_path(str(FONTS / font)))
    f = hb.Font(face)
    buf = hb.Buffer()
    buf.add_str(text)
    buf.guess_segment_properties()
    hb.shape(f, buf)
    k = size / face.upem
    out, x = [], 0
    for info, pos in zip(buf.glyph_infos, buf.glyph_positions):
        dx, dy = x + pos.x_offset, pos.y_offset
        at = lambda px, py: f'{num((px + dx) * k)} {num(-(py + dy) * k)}'
        pen = hb.DrawFuncs()
        pen.set_move_to_func(lambda px, py, _: out.append('M' + at(px, py)))
        pen.set_line_to_func(lambda px, py, _: out.append('L' + at(px, py)))
        pen.set_quadratic_to_func(lambda ax, ay, px, py, _: out.append('Q' + at(ax, ay) + ' ' + at(px, py)))
        pen.set_cubic_to_func(lambda ax, ay, bx, by, px, py, _: out.append('C' + at(ax, ay) + ' ' + at(bx, by) + ' ' + at(px, py)))
        pen.set_close_path_func(lambda _: out.append('Z'))
        f.draw_glyph(info.codepoint, pen, None)
        x += pos.x_advance
    return ''.join(out), x * k


def rounded(points, radius):
    """The same corners as Mark._round."""
    out = []
    for i, (x, y) in enumerate(points):
        def toward(q):
            wx, wy = q[0] - x, q[1] - y
            d = (wx * wx + wy * wy) ** .5
            r = min(radius, d / 2)
            return x + wx / d * r, y + wy / d * r
        (ax, ay), (bx, by) = toward(points[i - 1]), toward(points[(i + 1) % len(points)])
        out.append(f'{"L" if i else "M"}{num(ax)} {num(ay)}Q{num(x)} {num(y)} {num(bx)} {num(by)}')
    return ''.join(out) + 'Z'


def points(source, name):
    """The list of offsets that follows a name in lib/ui/mark.dart."""
    text = source[source.index(name):]
    text = text[:text.index(';')]
    return [(float(a), float(b)) for a, b in re.findall(r'Offset\((\d+), (\d+)\)', text)]


def main():
    mark = (ROOT / 'lib/ui/mark.dart').read_text(encoding='utf-8')
    body = rounded(points(mark, 'static final _body'), 12)
    ends = points(mark, 'static final _parts')
    parts = ''.join(f'M{num(a[0])} {num(a[1])}L{num(b[0])} {num(b[1])}' for a, b in zip(ends[::2], ends[1::2]))
    pulse = 'M' + 'L'.join(f'{num(x)} {num(y)}' for x, y in points(mark, 'static final _pulse ='))
    name, name_width = outline('كاشف الأعطال', 'IBMPlexSansArabic-Bold.ttf', 32)
    line, line_width = outline('اعرف كود سيارتك وليش ظهر', 'IBMPlexSansArabic-Regular.ttf', 15)
    drawings = f'''<svg width="0" height="0" style="position:absolute" aria-hidden="true"><defs>
      <linearGradient id="tube" gradientUnits="userSpaceOnUse" x1="120" y1="130" x2="400" y2="390"><stop stop-color="#38b8ef"/><stop offset=".3" stop-color="#6a80f3"/><stop offset=".5" stop-color="#8b5cf5"/><stop offset=".7" stop-color="#a962e3"/><stop offset="1" stop-color="#db6cc5"/></linearGradient>
      <g id="lines" fill="none" stroke-linecap="round" stroke-linejoin="round"><path d="{body}{parts}" stroke="url(#tube)" stroke-width="var(--tube)"/><path d="{pulse}" stroke="var(--beat)" stroke-width="calc(var(--tube) * .87)"/></g>
      <path id="inside" d="{body}"/>
      <path id="name" d="{name}"/>
      <path id="line" d="{line}"/>
    </defs></svg>'''
    page = ROOT / 'web/index.html'
    html = page.read_text(encoding='utf-8')
    start, end = '<!-- drawings, written by tool/splash.py -->', '<!-- end of the drawings -->'
    i, j = html.index(start) + len(start), html.index(end)
    page.write_text(f'{html[:i]}\n    {drawings}\n    {html[j:]}', encoding='utf-8')
    print(f'name {name_width:.1f} wide, line {line_width:.1f} wide, {len(drawings)} characters')


if __name__ == '__main__':
    main()
