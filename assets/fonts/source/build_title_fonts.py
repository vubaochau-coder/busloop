#!/usr/bin/env python3
"""Builds the pixel title fonts in assets/fonts/ (roadmap 6.3).

- PixelBusSans-Bold.ttf: Pixelify Sans (OFL) at weight 700 with the
  Vietnamese letters it lacks (hook above, horn, dot below, stacked marks),
  Cyrillic O and Pe, and an opened C / c.
- FusionPixel-<lang>.ttf: Fusion Pixel 12px proportional (OFL) cut down to
  the letters of the app's Japanese, Korean and Chinese strings. Kept at
  regular weight: a pixel bold clogs dense Chinese characters.

Run again after editing lib/l10n/app_{ja,ko,zh,zh_Hant}.arb so new CJK
letters are kept:

    pip install fonttools brotli
    python3 assets/fonts/source/build_title_fonts.py
"""
import glob
import io
import json
import pathlib
import tarfile
import unicodedata
import urllib.request

from fontTools.fontBuilder import FontBuilder
from fontTools.pens.recordingPen import DecomposingRecordingPen
from fontTools.pens.ttGlyphPen import TTGlyphPen
from fontTools.ttLib import TTFont
from fontTools.ttLib.tables._g_l_y_f import Glyph, GlyphComponent
from fontTools.varLib import instancer

ROOT = pathlib.Path(__file__).resolve().parents[3]
FONTS = ROOT / 'assets' / 'fonts'
CACHE = pathlib.Path('/tmp/busloop-font-sources')
PIXELIFY_URL = ('https://raw.githubusercontent.com/google/fonts/main/ofl/'
                'pixelifysans/PixelifySans%5Bwght%5D.ttf')
FUSION_NPM = 'https://registry.npmjs.org/@vp-tw/cjk-web-fonts-fusion-pixel-font/0.0.1'
FUSION_DIR = 'package/dist/12px/proportional'
CJK = {  # arb file -> (Fusion Pixel language folder, family file suffix)
    'ja': ('ja', 'JA'),
    'ko': ('ko', 'KO'),
    'zh': ('zh_hans', 'SC'),
    'zh_Hant': ('zh_hant', 'TC'),
}
VI_LOWER = ('àáảãạăằắẳẵặâầấẩẫậèéẻẽẹêềếểễệìíỉĩịòóỏõọôồốổỗộơờớởỡợ'
            'ùúủũụưừứửữựỳýỷỹỵđ')


def fetch(url):
    CACHE.mkdir(parents=True, exist_ok=True)
    path = CACHE / url.rsplit('/', 1)[-1].replace('%5B', '[').replace('%5D', ']')
    if not path.exists():
        path.write_bytes(urllib.request.urlopen(url).read())
    return path


# ---------------------------------------------------------------- Pixel Bus Sans

def rect_glyph(rects):
    pen = TTGlyphPen(None)
    for x0, y0, x1, y1 in rects:
        pen.moveTo((x0, y0))
        pen.lineTo((x0, y1))
        pen.lineTo((x1, y1))
        pen.lineTo((x1, y0))
        pen.closePath()
    return pen.glyph()


def composite(parts):
    glyph = Glyph()
    glyph.numberOfContours = -1
    glyph.components = []
    for name, x, y in parts:
        c = GlyphComponent()
        c.glyphName, c.x, c.y, c.flags = name, x, y, 0
        glyph.components.append(c)
    return glyph


class PixelBusSans:
    """Pixelify Sans Bold patched for Vietnamese."""

    def __init__(self, font):
        self.font = font
        self.glyf = font['glyf']
        self.hmtx = font['hmtx']
        self.cmap = dict(font.getBestCmap())
        self.order = font.getGlyphOrder()

    def add(self, name, glyph, width):
        self.glyf[name] = glyph
        glyph.recalcBounds(self.glyf)
        self.hmtx[name] = (width, getattr(glyph, 'xMin', 0))
        if name not in self.order:
            self.order.append(name)

    def name_of(self, ch):
        return self.cmap[ord(ch)]

    def open_c(self):
        """Bold Pixelify nearly closes C and c into O and o."""
        cap, small = {331: 420, 297: 210}, {246: 290, 211: 165}
        for cp, table in ((0x43, cap), (0x63, small), (0x421, cap), (0x441, small)):
            glyph = self.glyf[self.cmap[cp]]
            if glyph.isComposite():
                continue
            coords = glyph.coordinates
            for k in range(len(coords)):
                x, y = coords[k]
                if x >= 414 and y in table:
                    coords[k] = (x, table[y])
            glyph.recalcBounds(self.glyf)

    def add_marks(self):
        # Centred on x=150 and sitting on y=510, like acutecomb.
        self.add('hookabovecomb', rect_glyph([
            (66, 646, 192, 689), (150, 582, 236, 689), (108, 510, 192, 603)]), 0)
        self.add('dotbelowcomb', rect_glyph([(87, -210, 214, -83)]), 0)
        for ch, top, name in (('o', 381, 'ohorn'), ('u', 381, 'uhorn'),
                              ('O', 552, 'Ohorn'), ('U', 552, 'Uhorn')):
            base = self.name_of(ch)
            horn = f'horn.{base}'
            self.add(horn, rect_glyph([(502, top - 2, 590, top + 84),
                                       (546, top + 40, 634, top + 127)]), 0)
            self.add(name, composite([(base, 0, 0), (horn, 0, 0)]),
                     self.hmtx[base][0] + 60)
            self.cmap[ord(unicodedata.normalize('NFC', ch + '\u031B'))] = name

    def add_cyrillic(self):
        if 0x41E not in self.cmap:
            self.add('uni041E', composite([('O', 0, 0)]), self.hmtx['O'][0])
            self.cmap[0x41E] = 'uni041E'
        if 0x41F not in self.cmap:
            self.add('uni041F', rect_glyph([(61, -11, 188, 638), (415, -11, 542, 638),
                                            (61, 511, 542, 638)]), self.hmtx['H'][0])
            self.cmap[0x41F] = 'uni041F'

    def acute_offset(self, base):
        composed = unicodedata.normalize('NFC', base + '\u0301')
        for c in self.glyf[self.name_of(composed)].components:
            if c.glyphName == 'acutecomb':
                return c.x, c.y
        raise KeyError(base)

    def vietnamese_parts(self, ch):
        tone = {'\u0300': 'gravecomb', '\u0301': 'acutecomb',
                '\u0303': 'tildecomb', '\u0309': 'hookabovecomb'}
        hat = {'\u0302': 'uni0302', '\u0306': 'brevecomb'}
        if 'brevecomb' not in self.glyf.keys():
            hat['\u0306'] = 'breve'
        decomposed = unicodedata.normalize('NFD', ch)
        base, marks = decomposed[0], decomposed[1:]
        if '\u031B' in marks:
            marks = marks.replace('\u031B', '')
            glyph = self.name_of(unicodedata.normalize('NFC', base + '\u031B'))
        else:
            glyph = self.name_of(base)
        if base == 'i' and any(m in tone or m in hat for m in marks):
            glyph = 'dotlessi'
        x, y = self.acute_offset(base)
        parts = [(glyph, 0, 0)]
        h = next((m for m in marks if m in hat), None)
        t = next((m for m in marks if m in tone), None)
        if h:
            parts.append((hat[h], x, y))
        if t and h == '\u0302' and t != '\u0303':
            parts.append((tone[t], x + 150, y + 100))  # beside the circumflex
        elif t and h:
            parts.append((tone[t], x, y + 180))  # stacked on the hat
        elif t:
            parts.append((tone[t], x, y))
        if '\u0323' in marks:
            parts.append(('dotbelowcomb', x, -150 if base == 'y' else 0))
        return glyph, parts

    def add_vietnamese(self):
        for ch in VI_LOWER + VI_LOWER.upper():
            if ord(ch) in self.cmap:
                continue
            base, parts = self.vietnamese_parts(ch)
            name = f'uni{ord(ch):04X}'
            self.add(name, composite(parts), self.hmtx[base][0])
            self.cmap[ord(ch)] = name

    def save(self, path):
        font = self.font
        font.setGlyphOrder(self.order)
        for table in font['cmap'].tables:
            if table.isUnicode():
                table.cmap.update({k: v for k, v in self.cmap.items()
                                   if k <= 0xFFFF or table.format == 12})
        for rec in font['name'].names:
            if rec.nameID in (1, 4, 16):
                rec.string = 'Pixel Bus Sans'
            elif rec.nameID == 6:
                rec.string = 'PixelBusSans-Bold'
            elif rec.nameID in (2, 17):
                rec.string = 'Bold'
        font['maxp'].numGlyphs = len(self.order)
        font.save(path)


def build_pixel_bus_sans():
    font = instancer.instantiateVariableFont(TTFont(fetch(PIXELIFY_URL)), {'wght': 700})
    sans = PixelBusSans(font)
    sans.open_c()
    sans.add_marks()
    sans.add_cyrillic()
    sans.add_vietnamese()
    sans.save(FONTS / 'PixelBusSans-Bold.ttf')


# ---------------------------------------------------------------- Fusion Pixel

def fusion_dir():
    folder = CACHE / 'fusion'
    if not folder.exists():
        meta = json.load(urllib.request.urlopen(FUSION_NPM))
        data = urllib.request.urlopen(meta['dist']['tarball']).read()
        with tarfile.open(fileobj=io.BytesIO(data)) as tar:
            tar.extractall(folder, filter='data')
    return folder


def strings_of(arb):
    data = json.loads((ROOT / 'lib' / 'l10n' / f'app_{arb}.arb').read_text())
    text = ''.join(v for k, v in data.items() if not k.startswith('@') and isinstance(v, str))
    keep = set(text) | set(chr(c) for c in range(0x20, 0x7F))
    return sorted(ord(c) for c in keep if not c.isspace() or c == ' ')


def build_fusion(arb, folder, suffix):
    wanted = strings_of(arb)
    glyphs, source = {}, None
    for path in sorted(glob.glob(str(fusion_dir() / FUSION_DIR / folder / '*.woff2'))):
        font = TTFont(path)
        cmap = font.getBestCmap()
        source = source or font
        for cp in wanted:
            if cp in cmap and cp not in glyphs:
                pen = DecomposingRecordingPen(font.getGlyphSet())
                font.getGlyphSet()[cmap[cp]].draw(pen)
                glyphs[cp] = (pen, font['hmtx'][cmap[cp]][0])
    write_fusion(glyphs, source, FONTS / f'FusionPixel-{suffix}.ttf', f'Fusion Pixel {suffix}')


def write_fusion(glyphs, source, path, family):
    order = ['.notdef'] + [f'uni{cp:04X}' for cp in sorted(glyphs)]
    fb = FontBuilder(source['head'].unitsPerEm, isTTF=True)
    fb.setupGlyphOrder(order)
    fb.setupCharacterMap({cp: f'uni{cp:04X}' for cp in glyphs})
    outlines, metrics = {'.notdef': TTGlyphPen(None).glyph()}, {'.notdef': (0, 0)}
    for cp, (rec, width) in glyphs.items():
        pen = TTGlyphPen(None)
        rec.replay(pen)
        outlines[f'uni{cp:04X}'] = pen.glyph()
        metrics[f'uni{cp:04X}'] = (width, 0)
    fb.setupGlyf(outlines)
    glyf = fb.font['glyf']
    fb.setupHorizontalMetrics({n: (w, getattr(glyf[n], 'xMin', 0)) for n, (w, _) in metrics.items()})
    hhea = source['hhea']
    fb.setupHorizontalHeader(ascent=hhea.ascent, descent=hhea.descent)
    fb.setupNameTable({'familyName': family, 'styleName': 'Regular',
                       'copyright': 'Copyright (c) 2022, TakWolf. Subset for Pixel Bus Loop.'})
    os2 = source['OS/2']
    fb.setupOS2(sTypoAscender=os2.sTypoAscender, sTypoDescender=os2.sTypoDescender,
                usWinAscent=os2.usWinAscent, usWinDescent=os2.usWinDescent)
    fb.setupPost()
    fb.save(path)


if __name__ == '__main__':
    build_pixel_bus_sans()
    for arb, (folder, suffix) in CJK.items():
        build_fusion(arb, folder, suffix)
    print('done')
