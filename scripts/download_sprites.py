#!/usr/bin/env python3
# /// script
# requires-python = ">=3.11"
# dependencies = ["Pillow"]
# ///
"""
Downloads all Pokéwalker sprites from Bulbagarden Archives,
extracts both APNG walk frames, and writes them into the
Xcode Assets.xcassets structure expected by the app.

Output per species (inside Assets.xcassets/Sprites/):
  {species}_walk_0.imageset/  — frame 0 (stand)
  {species}_walk_1.imageset/  — frame 1 (step)
  {species}_static.imageset/  — same as frame 0, used in battle
"""

import io
import json
import urllib.request
from pathlib import Path

from PIL import Image

# ── Sprite URL map (species → direct APNG URL on Bulbagarden Archives) ────────
SPRITES: dict[str, str] = {
    "caterpie":  "https://archives.bulbagarden.net/media/upload/7/7a/Spr_4pw_010.png",
    "metapod":   "https://archives.bulbagarden.net/media/upload/b/ba/Spr_4pw_011.png",
    "rattata":   "https://archives.bulbagarden.net/media/upload/0/04/Spr_4pw_019_m.png",
    "ekans":     "https://archives.bulbagarden.net/media/upload/6/66/Spr_4pw_023.png",
    "pikachu":   "https://archives.bulbagarden.net/media/upload/b/b0/Spr_4pw_025_m.png",
    "jigglypuff":"https://archives.bulbagarden.net/media/upload/4/41/Spr_4pw_039.png",
    "zubat":     "https://archives.bulbagarden.net/media/upload/c/cb/Spr_4pw_041_m.png",
    "meowth":    "https://archives.bulbagarden.net/media/upload/5/55/Spr_4pw_052.png",
    "psyduck":   "https://archives.bulbagarden.net/media/upload/8/8c/Spr_4pw_054.png",
    "poliwag":   "https://archives.bulbagarden.net/media/upload/d/d8/Spr_4pw_060.png",
    "abra":      "https://archives.bulbagarden.net/media/upload/a/a5/Spr_4pw_063.png",
    "machop":    "https://archives.bulbagarden.net/media/upload/d/d6/Spr_4pw_066.png",
    "bellsprout":"https://archives.bulbagarden.net/media/upload/3/3a/Spr_4pw_069.png",
    "tentacool": "https://archives.bulbagarden.net/media/upload/0/0f/Spr_4pw_072.png",
    "geodude":   "https://archives.bulbagarden.net/media/upload/4/4d/Spr_4pw_074.png",
    "ponyta":    "https://archives.bulbagarden.net/media/upload/3/3b/Spr_4pw_077.png",
    "slowpoke":  "https://archives.bulbagarden.net/media/upload/4/4d/Spr_4pw_079.png",
    "magnemite": "https://archives.bulbagarden.net/media/upload/d/da/Spr_4pw_081.png",
    "grimer":    "https://archives.bulbagarden.net/media/upload/a/a4/Spr_4pw_088.png",
    "shellder":  "https://archives.bulbagarden.net/media/upload/c/c0/Spr_4pw_090.png",
    "gastly":    "https://archives.bulbagarden.net/media/upload/1/12/Spr_4pw_092.png",
    "onix":      "https://archives.bulbagarden.net/media/upload/e/e6/Spr_4pw_095.png",
    "krabby":    "https://archives.bulbagarden.net/media/upload/9/94/Spr_4pw_098.png",
    "voltorb":   "https://archives.bulbagarden.net/media/upload/4/4c/Spr_4pw_100.png",
    "exeggcute": "https://archives.bulbagarden.net/media/upload/3/32/Spr_4pw_102.png",
    "koffing":   "https://archives.bulbagarden.net/media/upload/3/36/Spr_4pw_109.png",
    "staryu":    "https://archives.bulbagarden.net/media/upload/b/b7/Spr_4pw_120.png",
    "magikarp":  "https://archives.bulbagarden.net/media/upload/b/b8/Spr_4pw_129_m.png",
    "dratini":   "https://archives.bulbagarden.net/media/upload/0/0a/Spr_4pw_147.png",
    "furret":    "https://archives.bulbagarden.net/media/upload/6/64/Spr_4pw_162.png",
    "hoothoot":  "https://archives.bulbagarden.net/media/upload/a/a8/Spr_4pw_163.png",
    "natu":      "https://archives.bulbagarden.net/media/upload/1/17/Spr_4pw_177.png",
    "sunkern":   "https://archives.bulbagarden.net/media/upload/8/80/Spr_4pw_191.png",
    "murkrow":   "https://archives.bulbagarden.net/media/upload/1/16/Spr_4pw_198_m.png",
    "smoochum":  "https://archives.bulbagarden.net/media/upload/9/90/Spr_4pw_238.png",
    "elekid":    "https://archives.bulbagarden.net/media/upload/2/20/Spr_4pw_239.png",
    "magby":     "https://archives.bulbagarden.net/media/upload/e/e8/Spr_4pw_240.png",
}


def extract_frames(data: bytes) -> list[bytes]:
    """
    Extract all frames from a PNG/APNG using Pillow.

    Pillow properly composites each APNG frame (handles blend_op/dispose_op),
    so frame 1 is the complete second animation frame, not a delta.

    Returns a list of PNG-encoded bytes, one entry per frame.
    For a static (non-animated) PNG, returns a single-element list.
    """
    img = Image.open(io.BytesIO(data))

    frames: list[bytes] = []
    try:
        while True:
            buf = io.BytesIO()
            # Preserve palette mode if present (keeps file size small),
            # otherwise fall back to RGBA so transparency is handled correctly.
            frame = img.copy()
            if frame.mode not in ("P", "RGBA", "RGB"):
                frame = frame.convert("RGBA")
            frame.save(buf, format="PNG", optimize=True)
            frames.append(buf.getvalue())
            img.seek(img.tell() + 1)
    except EOFError:
        pass

    return frames if frames else [data]


def imageset_contents(filename: str) -> dict:
    return {
        "images": [{"filename": filename, "idiom": "universal", "scale": "1x"}],
        "info":   {"author": "xcode", "version": 1},
    }


def main():
    project_root = Path(__file__).parent.parent
    sprites_dir  = project_root / "PokeWalker Watch App" / "Assets.xcassets" / "Sprites"
    sprites_dir.mkdir(parents=True, exist_ok=True)

    headers = {"User-Agent": "Mozilla/5.0 (PokeWalker sprite downloader)"}

    total = len(SPRITES)
    for idx, (species, url) in enumerate(SPRITES.items(), 1):
        print(f"[{idx:2}/{total}] {species:<12} ...", end=" ", flush=True)

        try:
            req  = urllib.request.Request(url, headers=headers)
            data = urllib.request.urlopen(req, timeout=15).read()
        except Exception as e:
            print(f"DOWNLOAD ERROR: {e}")
            continue

        try:
            frames = extract_frames(data)
        except Exception as e:
            print(f"PARSE ERROR: {e}")
            continue

        frame0 = frames[0]
        frame1 = frames[1] if len(frames) > 1 else frames[0]

        for suffix, png_bytes in [("walk_0", frame0), ("walk_1", frame1), ("static", frame0)]:
            name     = f"{species}_{suffix}"
            iset_dir = sprites_dir / f"{name}.imageset"
            iset_dir.mkdir(exist_ok=True)
            png_name = f"{name}.png"
            (iset_dir / png_name).write_bytes(png_bytes)
            (iset_dir / "Contents.json").write_text(
                json.dumps(imageset_contents(png_name), indent=2)
            )

        n_frames = len(frames)
        print(f"OK ({n_frames} frame{'s' if n_frames != 1 else ''})")

    print(f"\nDone — sprites written to:\n  {sprites_dir}")


if __name__ == "__main__":
    main()
