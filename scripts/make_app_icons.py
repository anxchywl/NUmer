#!/usr/bin/env -S uv run --script
# /// script
# requires-python = ">=3.11"
# dependencies = ["pillow==11.3.0"]
# ///
# draws every app icon from assets/icon/app_icon_mark.png and the colours in icon_colors.dart
import json
import re
from pathlib import Path

from PIL import Image

ROOT = Path(__file__).resolve().parent.parent
COLORS = ROOT / "lib/core/app_icon/icon_colors.dart"
CATALOG = ROOT / "ios/Runner/Assets.xcassets"
RES = ROOT / "android/app/src/main/res"
MANIFEST = ROOT / "android/app/src/main/AndroidManifest.xml"
MARK = Image.open(ROOT / "assets/icon/app_icon_mark.png").getchannel("A")
WHITE, INK = (255, 255, 255), (14, 15, 20)
DENSITIES = {"mdpi": 1, "hdpi": 1.5, "xhdpi": 2, "xxhdpi": 3, "xxxhdpi": 4}
# the mask of a launcher leaves 72 of the 108 dp, a little air stays inside it
LAYER_SHARE = 72 / 108 * 0.94
START, END = "<!-- icons, scripts/make_app_icons.py -->", "<!-- end of icons -->"


def rgb(value: str) -> tuple[int, int, int]:
    return tuple(int(value[i : i + 2], 16) for i in (0, 2, 4))


# white is lost on a light colour
def ink_on(color: tuple[int, int, int]) -> tuple[int, int, int]:
    parts = [c / 255 for c in color]
    r, g, b = (p / 12.92 if p <= 0.04045 else ((p + 0.055) / 1.055) ** 2.4 for p in parts)
    return WHITE if 1.05 / (0.2126 * r + 0.7152 * g + 0.0722 * b + 0.05) >= 2.2 else INK


def icon(color: tuple[int, int, int], size: int) -> Image.Image:
    image = Image.new("RGB", MARK.size, color)
    image.paste(ink_on(color), mask=MARK)
    return image.resize((size, size), Image.LANCZOS)


def layer(ink: tuple[int, int, int], size: int) -> Image.Image:
    side = round(size * LAYER_SHARE)
    image = Image.new("RGBA", (size, size), (*ink, 0))
    alpha = Image.new("L", (size, size))
    alpha.paste(MARK.resize((side, side), Image.LANCZOS), ((size - side) // 2,) * 2)
    image.putalpha(alpha)
    return image


def save(image: Image.Image, path: Path) -> None:
    path.parent.mkdir(parents=True, exist_ok=True)
    image.save(path, optimize=True)


def write(path: Path, text: str) -> None:
    path.parent.mkdir(parents=True, exist_ok=True)
    path.write_text(text)


def draw_ios(name: str, color: tuple[int, int, int]) -> None:
    folder = CATALOG / f"{name}.appiconset"
    save(icon(color, 1024).quantize(64, dither=Image.Dither.NONE).convert("RGB"), folder / "icon.png")
    entry = {"filename": "icon.png", "idiom": "universal", "platform": "ios", "size": "1024x1024"}
    contents = {"images": [entry], "info": {"author": "xcode", "version": 1}}
    write(folder / "Contents.json", json.dumps(contents, indent=2) + "\n")


def android_icon(name: str, color: str, layer_name: str) -> None:
    head = '<?xml version="1.0" encoding="utf-8"?>\n'
    space = 'xmlns:android="http://schemas.android.com/apk/res/android"'
    write(
        RES / f"mipmap-anydpi-v26/{name}.xml",
        f"{head}<adaptive-icon {space}>\n"
        f'  <background android:drawable="@color/{color}"/>\n'
        f'  <foreground android:drawable="@drawable/{layer_name}"/>\n'
        "</adaptive-icon>\n",
    )


def alias(name: str, icon_name: str, is_on: bool) -> str:
    return f"""        <activity-alias
            android:name="{name}"
            android:targetActivity=".AppActivity"
            android:enabled="{str(is_on).lower()}"
            android:exported="true"
            android:icon="@mipmap/{icon_name}">
            <intent-filter>
                <action android:name="android.intent.action.MAIN"/>
                <category android:name="android.intent.category.LAUNCHER"/>
            </intent-filter>
        </activity-alias>
"""


def main() -> None:
    listed = COLORS.read_text().split("const iconColors = [")[1].split("];")[0]
    values = re.findall(r"0xFF([0-9A-F]{6})", listed)
    first = rgb(values[0])

    save(icon(first, 1024), ROOT / "assets/icon/app_icon.png")
    save(icon(first, 512), ROOT / "hosting/public/icon.png")
    save(icon(first, 180), ROOT / "ios/SessionLiveActivityExtension/SessionLiveIcon.png")
    for size in (16, 32, 64, 128, 256, 512, 1024):
        folder = ROOT / "macos/Runner/Assets.xcassets/AppIcon.appiconset"
        save(icon(first, size), folder / f"app_icon_{size}.png")

    draw_ios("AppIcon", first)
    for density, scale in DENSITIES.items():
        save(icon(first, round(48 * scale)), RES / f"mipmap-{density}/ic_launcher.png")
        for suffix, ink in (("", WHITE), ("_dark", INK)):
            path = RES / f"drawable-{density}/ic_launcher_foreground{suffix}.png"
            save(layer(ink, round(108 * scale)), path)
    android_icon("ic_launcher", "ic_launcher_background", "ic_launcher_foreground")

    colors = [("ic_launcher_background", values[0])]
    # the name of the activity until 2.0.0, icons already on a home screen point to it
    aliases = [alias(".MainActivity", "ic_launcher", True)]
    for value in values[1:]:
        name = f"icon_{value.lower()}"
        draw_ios(name, rgb(value))
        suffix = "" if ink_on(rgb(value)) == WHITE else "_dark"
        android_icon(name, name, f"ic_launcher_foreground{suffix}")
        # before adaptive icons there is one picture for each density
        save(icon(rgb(value), 144), RES / f"mipmap-xxhdpi/{name}.png")
        colors.append((name, value))
        aliases.append(alias(f".{name}", name, False))
    rows = "".join(f'    <color name="{name}">#{value}</color>\n' for name, value in colors)
    write(
        RES / "values/icon_colors.xml",
        f'<?xml version="1.0" encoding="utf-8"?>\n<resources>\n{rows}</resources>\n',
    )
    before, rest = MANIFEST.read_text().split(START)
    after = rest.split(END)[1]
    MANIFEST.write_text(f"{before}{START}\n{''.join(aliases)}        {END}{after}")


if __name__ == "__main__":
    main()
