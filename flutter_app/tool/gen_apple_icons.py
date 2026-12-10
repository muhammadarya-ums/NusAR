"""Buat ikon & gambar splash iOS/iPadOS/macOS dari logo NusAR.

    python tool/gen_apple_icons.py [logo.png]

Default sumber: assets/images/ui/icon.png (148 px). Bila nanti tersedia logo
resolusi tinggi (>= 1024 px, tanpa bingkai), jalankan ulang dengan file itu
agar ikon App Store (1024 px) tajam.
"""
import json
import os
import sys

from PIL import Image, ImageDraw, ImageFilter

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
SRC = sys.argv[1] if len(sys.argv) > 1 else os.path.join(ROOT, 'assets', 'images', 'ui', 'icon.png')
IOS_SET = os.path.join(ROOT, 'ios', 'Runner', 'Assets.xcassets', 'AppIcon.appiconset')
MAC_SET = os.path.join(ROOT, 'macos', 'Runner', 'Assets.xcassets', 'AppIcon.appiconset')
LAUNCH_SET = os.path.join(ROOT, 'ios', 'Runner', 'Assets.xcassets', 'LaunchImage.imageset')
WHITE = (255, 255, 255, 255)


def load_art():
    """Isi logo tanpa bingkai putih membulat + bayangan bawaan file 148 px."""
    icon = Image.open(SRC).convert('RGBA')
    w, h = icon.size
    if w >= 512:  # logo resolusi tinggi diasumsikan sudah tanpa bingkai
        return icon
    m = int(w * 0.07)
    art = icon.crop((m, m, w - m, h - m))
    # Sudut potongan masih memuat sisa sudut membulat & bayangan bingkai asli
    # (krem/abu-abu pucat): jadikan putih. Siku oranye/kuning tidak tersentuh
    # karena warnanya jenuh.
    px = art.load()
    cw, ch = art.size
    zone = round(cw * 0.16)
    for x in range(cw):
        for y in range(ch):
            if (x < zone or x >= cw - zone) and (y < zone or y >= ch - zone):
                r, g, b, a = px[x, y]
                if max(r, g, b) - min(r, g, b) < 40 and min(r, g, b) > 170:
                    px[x, y] = WHITE
    return art


ART = load_art()


def scaled(size):
    """Ubah ukuran dengan kualitas terbaik: turun langsung, naik bertahap 2x
    lalu dipertajam sedikit agar tepi tidak lembek."""
    if size <= ART.width:
        return ART.resize((size, size), Image.LANCZOS)
    img = ART
    while img.width * 2 < size:
        img = img.resize((img.width * 2, img.height * 2), Image.LANCZOS)
    img = img.resize((size, size), Image.LANCZOS)
    factor = size / ART.width
    return img.filter(ImageFilter.UnsharpMask(radius=max(1.0, factor * 0.35), percent=70, threshold=2))


def ios_icon(px):
    """Kotak penuh tanpa transparansi (iOS membulatkan sudutnya sendiri)."""
    canvas = Image.new('RGBA', (px, px), WHITE)
    art = scaled(round(px * 0.80))
    canvas.alpha_composite(art, ((px - art.width) // 2, (px - art.height) // 2))
    return canvas.convert('RGB')


def rounded_tile(px, radius_ratio, art_ratio):
    tile = Image.new('RGBA', (px, px), WHITE)
    art = scaled(round(px * art_ratio))
    tile.alpha_composite(art, ((px - art.width) // 2, (px - art.height) // 2))
    mask = Image.new('L', (px * 4, px * 4), 0)
    ImageDraw.Draw(mask).rounded_rectangle((0, 0, px * 4 - 1, px * 4 - 1), radius=round(px * 4 * radius_ratio), fill=255)
    mask = mask.resize((px, px), Image.LANCZOS)
    out = Image.new('RGBA', (px, px), (0, 0, 0, 0))
    out.paste(tile, (0, 0), mask)
    return out


def mac_icon(px):
    """Gaya ikon macOS: ubin membulat 824/1024 dengan bayangan halus."""
    canvas = Image.new('RGBA', (px, px), (0, 0, 0, 0))
    tile_px = round(px * 824 / 1024)
    tile = rounded_tile(tile_px, 0.225, 0.84)
    off = (px - tile_px) // 2
    if px >= 64:
        shadow = Image.new('RGBA', (px, px), (0, 0, 0, 0))
        alpha = tile.split()[3].point(lambda a: a * 0.30)
        shadow.paste((0, 0, 0, 255), (off, off + round(px * 0.012)), alpha)
        shadow = shadow.filter(ImageFilter.GaussianBlur(px * 0.012))
        canvas.alpha_composite(shadow)
    canvas.alpha_composite(tile, (off, off))
    return canvas


def fill_set(folder, render):
    contents = json.load(open(os.path.join(folder, 'Contents.json'), encoding='utf-8'))
    done = set()
    for image in contents['images']:
        name = image['filename']
        if name in done:
            continue
        pt = float(image['size'].split('x')[0])
        px = round(pt * int(image['scale'][0]))
        render(px).save(os.path.join(folder, name), optimize=True)
        done.add(name)
    return sorted(done)


def launch_images():
    for scale, name in ((1, 'LaunchImage.png'), (2, 'LaunchImage@2x.png'), (3, 'LaunchImage@3x.png')):
        px = 120 * scale
        canvas = Image.new('RGBA', (px, px), (0, 0, 0, 0))
        tile = rounded_tile(round(px * 0.94), 0.225, 0.86)
        shadow = Image.new('RGBA', (px, px), (0, 0, 0, 0))
        off = (px - tile.width) // 2
        shadow.paste((25, 60, 80, 255), (off, off + 2 * scale), tile.split()[3].point(lambda a: a * 0.18))
        canvas.alpha_composite(shadow.filter(ImageFilter.GaussianBlur(3 * scale)))
        canvas.alpha_composite(tile, (off, off))
        canvas.save(os.path.join(LAUNCH_SET, name), optimize=True)


if __name__ == '__main__':
    print('iOS  :', ', '.join(fill_set(IOS_SET, ios_icon)))
    print('macOS:', ', '.join(fill_set(MAC_SET, mac_icon)))
    launch_images()
    print('Splash iOS: LaunchImage 120pt @1x/@2x/@3x')
