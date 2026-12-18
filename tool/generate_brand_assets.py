#!/usr/bin/env python3
"""Generate native Fluttower icon and launch art from the tower's crystal."""

import json
from pathlib import Path

from PIL import Image, ImageDraw

ROOT = Path(__file__).resolve().parents[1]
ANDROID = ROOT / 'android/app/src/main/res'
IOS = ROOT / 'ios/Runner/Assets.xcassets'
BACKGROUND = '#102B2E'
SIZE = 108

# Coordinates stay within the adaptive icon's central 66-unit safe circle.
FACETS = [
    ('#0B2022', [(31, 73), (39, 65), (69, 65), (77, 73), (68, 82), (40, 82)]),
    ('#465C58', [(30, 69), (39, 61), (69, 61), (78, 69), (69, 77), (39, 77)]),
    ('#9DAAA4', [(32, 66), (40, 58), (68, 58), (76, 66), (68, 72), (40, 72)]),
    ('#D7DCD0', [(32, 66), (40, 58), (68, 58), (54, 67), (40, 70)]),
    ('#244449', [(43, 64), (54, 57), (65, 64), (54, 70)]),
    ('#23484C', [(54, 21), (75, 46), (54, 73), (33, 46)]),
    ('#79E6DD', [(54, 24), (71, 46), (54, 69), (37, 46)]),
    ('#F3F5E9', [(54, 24), (54, 46), (37, 46)]),
    ('#A3F1E7', [(54, 24), (71, 46), (54, 46)]),
    ('#5ABCB4', [(54, 46), (71, 46), (54, 69)]),
    ('#F3F5E9', [(37, 46), (54, 46), (54, 69)]),
    ('#FFD477', [(44, 74), (64, 74), (62, 76), (46, 76)]),
]


def make_image(pixels, opaque=False, zoom=1):
    """Supersampling preserves the crystal's facets at notification sizes."""
    scale = max(4, (pixels * 2 + SIZE - 1) // SIZE)
    canvas = Image.new('RGBA', (SIZE * scale, SIZE * scale), BACKGROUND if opaque else (0, 0, 0, 0))
    draw = ImageDraw.Draw(canvas)
    for color, vertices in FACETS:
        points = [((x - SIZE / 2) * zoom * scale + SIZE / 2 * scale,
                   (y - SIZE / 2) * zoom * scale + SIZE / 2 * scale) for x, y in vertices]
        draw.polygon(points, fill=color)
    canvas = canvas.resize((pixels, pixels), Image.Resampling.LANCZOS)
    return canvas.convert('RGB') if opaque else canvas


def save(path, pixels, opaque=False, zoom=1):
    path.parent.mkdir(parents=True, exist_ok=True)
    make_image(pixels, opaque, zoom).save(path, optimize=True)


def main():
    for density, scale in [('mdpi', 1), ('hdpi', 1.5), ('xhdpi', 2), ('xxhdpi', 3), ('xxxhdpi', 4)]:
        save(ANDROID / f'mipmap-{density}/ic_launcher.png', round(48 * scale), True, 1.18)
        save(ANDROID / f'drawable-{density}/launch_crystal.png', round(192 * scale))

    vector = ['<vector xmlns:android="http://schemas.android.com/apk/res/android"',
              '    android:width="108dp" android:height="108dp"',
              '    android:viewportWidth="108" android:viewportHeight="108">']
    for color, points in FACETS:
        path = 'M' + ' L'.join(f'{x},{y}' for x, y in points) + ' Z'
        vector.append(f'    <path android:fillColor="{color}" android:pathData="{path}" />')
    vector.append('</vector>')
    (ANDROID / 'drawable/ic_crystal_foreground.xml').write_text('\n'.join(vector) + '\n')

    icon_set = IOS / 'AppIcon.appiconset'
    for item in json.loads((icon_set / 'Contents.json').read_text())['images']:
        points = float(item['size'].split('x')[0])
        scale = int(item['scale'].removesuffix('x'))
        save(icon_set / item['filename'], round(points * scale), True, 1.18)
    launch_set = IOS / 'LaunchImage.imageset'
    for item in json.loads((launch_set / 'Contents.json').read_text())['images']:
        scale = int(item['scale'].removesuffix('x'))
        save(launch_set / item['filename'], 192 * scale)


if __name__ == '__main__':
    main()
