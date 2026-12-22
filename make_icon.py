"""
Generate the Knightcap app icon in the Cybernetic style: a square-cornered 4x4
chessboard in ink hairlines with diagonal-hatched dark squares, on a paper tile
laid out on Apple's icon grid. Emits Resources/AppIcon.icns and Resources/icon-1024.png.
"""
import shutil
import subprocess
from pathlib import Path

from PIL import Image, ImageDraw

PAPER = (255, 255, 255)
INK = (26, 26, 26)
EDGE = (205, 205, 205)

CANVAS = 1024


def _master():
    S = CANVAS * 2

    def box(*v):
        return [x * 2 for x in v]

    img = Image.new("RGBA", (S, S), (0, 0, 0, 0))
    d = ImageDraw.Draw(img)

    # Apple squircle tile (matching Apostil, Tasks Desktop, Tack)
    d.rounded_rectangle(box(100, 100, 924, 924), radius=370, fill=PAPER, outline=EDGE, width=8)

    # Square 3x3 or 4x4 board: 4x4 at 256..768 (cell = 128 -> 256 at 2x)
    x0, y0, size = 256 * 2, 256 * 2, 512 * 2
    cell = size // 4

    for row in range(4):
        for col in range(4):
            cx0 = x0 + col * cell
            cy0 = y0 + row * cell
            if (row + col) % 2 == 1:
                tile = Image.new("RGBA", (cell, cell), PAPER)
                td = ImageDraw.Draw(tile)
                for k in range(-cell, cell, 64):
                    td.line([(k, cell), (k + cell, 0)], fill=INK, width=24)
                img.paste(tile, (cx0, cy0))

    # Crisp grid hairlines + bold outer frame
    for i in range(1, 4):
        p = x0 + i * cell
        d.line([(p, y0), (p, y0 + size)], fill=INK, width=28)
        py = y0 + i * cell
        d.line([(x0, py), (x0 + size, py)], fill=INK, width=28)

    d.rectangle([x0, y0, x0 + size, y0 + size], outline=INK, width=56)
    return img


_MASTER = None


def draw_icon(size):
    global _MASTER
    if _MASTER is None:
        _MASTER = _master()
    return _MASTER.resize((size, size), Image.LANCZOS)


def build_icns(output_path):
    output_path.parent.mkdir(parents=True, exist_ok=True)
    iconset = output_path.parent / "AppIcon.iconset"
    if iconset.exists():
        shutil.rmtree(iconset)
    iconset.mkdir()

    specs = [
        ("icon_16x16.png", 16), ("icon_16x16@2x.png", 32),
        ("icon_32x32.png", 32), ("icon_32x32@2x.png", 64),
        ("icon_128x128.png", 128), ("icon_128x128@2x.png", 256),
        ("icon_256x256.png", 256), ("icon_256x256@2x.png", 512),
        ("icon_512x512.png", 512), ("icon_512x512@2x.png", 1024),
    ]
    for name, size in specs:
        draw_icon(size).save(iconset / name)

    subprocess.run(["iconutil", "-c", "icns", str(iconset), "-o", str(output_path)], check=True)
    shutil.rmtree(iconset)
    print(f"Icon saved to: {output_path}")


if __name__ == "__main__":
    here = Path(__file__).parent
    res = here / "Resources"
    res.mkdir(exist_ok=True)
    draw_icon(1024).save(res / "icon-1024.png")
    build_icns(res / "AppIcon.icns")
