#!/usr/bin/env python3
# /// script
# requires-python = ">=3.11"
# dependencies = ["Pillow", "requests"]
# ///
"""
Downloads all 151 Gen-1 Pokéwalker sprites from Bulbagarden Archives,
extracts both APNG walk frames, and writes them into the Xcode
Assets.xcassets structure expected by the app.

Also downloads:
  - Single item sprite → Assets.xcassets/UI/item_sprite.imageset/
  - Road preview images → Assets.xcassets/Roads/

Output per pokemon (inside Assets.xcassets/Sprites/):
  NNN_static.imageset/   — frame 0 (stand)
  NNN_walk_0.imageset/   — frame 0 (walk step A)
  NNN_walk_1.imageset/   — frame 1 (walk step B)

Uses the Bulbagarden MediaWiki API to resolve actual file URLs.
Gender handling: prefers _m variant, falls back to genderless.
"""

import io
import json
import time
import shutil
from pathlib import Path

import requests
from PIL import Image

API = "https://archives.bulbagarden.net/w/api.php"
HEADERS = {"User-Agent": "Mozilla/5.0 (PokeWalker/2.0 sprite downloader)"}
ITEM_SPRITE_URL = (
    "https://archives.bulbagarden.net/media/upload/archive/c/cb/"
    "20250725183746%21Pok%C3%A9walker_Item.png"
)

# All 151 Gen-1 pokemon: pokedex_number → (rawValue, has_gender_diff)
# has_gender_diff=True means we try _m first, then fall back to genderless
GEN1: list[tuple[int, str, bool]] = [
    (1,   "bulbasaur",   True),
    (2,   "ivysaur",     True),
    (3,   "venusaur",    True),
    (4,   "charmander",  True),
    (5,   "charmeleon",  True),
    (6,   "charizard",   True),
    (7,   "squirtle",    True),
    (8,   "wartortle",   True),
    (9,   "blastoise",   True),
    (10,  "caterpie",    False),
    (11,  "metapod",     False),
    (12,  "butterfree",  True),
    (13,  "weedle",      False),
    (14,  "kakuna",      False),
    (15,  "beedrill",    True),
    (16,  "pidgey",      True),
    (17,  "pidgeotto",   True),
    (18,  "pidgeot",     True),
    (19,  "rattata",     True),
    (20,  "raticate",    True),
    (21,  "spearow",     True),
    (22,  "fearow",      True),
    (23,  "ekans",       False),
    (24,  "arbok",       False),
    (25,  "pikachu",     True),
    (26,  "raichu",      True),
    (27,  "sandshrew",   False),
    (28,  "sandslash",   False),
    (29,  "nidoranf",    False),
    (30,  "nidorina",    False),
    (31,  "nidoqueen",   False),
    (32,  "nidoranm",    False),
    (33,  "nidorino",    False),
    (34,  "nidoking",    False),
    (35,  "clefairy",    True),
    (36,  "clefable",    True),
    (37,  "vulpix",      True),
    (38,  "ninetales",   True),
    (39,  "jigglypuff",  False),
    (40,  "wigglytuff",  True),
    (41,  "zubat",       True),
    (42,  "golbat",      True),
    (43,  "oddish",      False),
    (44,  "gloom",       True),
    (45,  "vileplume",   True),
    (46,  "paras",       True),
    (47,  "parasect",    True),
    (48,  "venonat",     False),
    (49,  "venomoth",    True),
    (50,  "diglett",     False),
    (51,  "dugtrio",     False),
    (52,  "meowth",      False),
    (53,  "persian",     True),
    (54,  "psyduck",     True),
    (55,  "golduck",     True),
    (56,  "mankey",      False),
    (57,  "primeape",    False),
    (58,  "growlithe",   True),
    (59,  "arcanine",    True),
    (60,  "poliwag",     False),
    (61,  "poliwhirl",   False),
    (62,  "poliwrath",   False),
    (63,  "abra",        True),
    (64,  "kadabra",     True),
    (65,  "alakazam",    True),
    (66,  "machop",      False),
    (67,  "machoke",     False),
    (68,  "machamp",     False),
    (69,  "bellsprout",  False),
    (70,  "weepinbell",  False),
    (71,  "victreebel",  True),
    (72,  "tentacool",   True),
    (73,  "tentacruel",  True),
    (74,  "geodude",     True),
    (75,  "graveler",    True),
    (76,  "golem",       True),
    (77,  "ponyta",      True),
    (78,  "rapidash",    True),
    (79,  "slowpoke",    True),
    (80,  "slowbro",     True),
    (81,  "magnemite",   False),
    (82,  "magneton",    False),
    (83,  "farfetchd",   False),
    (84,  "doduo",       True),
    (85,  "dodrio",      True),
    (86,  "seel",        False),
    (87,  "dewgong",     False),
    (88,  "grimer",      False),
    (89,  "muk",         False),
    (90,  "shellder",    False),
    (91,  "cloyster",    False),
    (92,  "gastly",      False),
    (93,  "haunter",     False),
    (94,  "gengar",      True),
    (95,  "onix",        True),
    (96,  "drowzee",     True),
    (97,  "hypno",       True),
    (98,  "krabby",      True),
    (99,  "kingler",     True),
    (100, "voltorb",     False),
    (101, "electrode",   False),
    (102, "exeggcute",   False),
    (103, "exeggutor",   True),
    (104, "cubone",      False),
    (105, "marowak",     True),
    (106, "hitmonlee",   False),
    (107, "hitmonchan",  False),
    (108, "lickitung",   True),
    (109, "koffing",     False),
    (110, "weezing",     False),
    (111, "rhyhorn",     True),
    (112, "rhydon",      True),
    (113, "chansey",     False),
    (114, "tangela",     False),
    (115, "kangaskhan",  False),
    (116, "horsea",      False),
    (117, "seadra",      False),
    (118, "goldeen",     True),
    (119, "seaking",     True),
    (120, "staryu",      False),
    (121, "starmie",     False),
    (122, "mrmime",      True),
    (123, "scyther",     True),
    (124, "jynx",        False),
    (125, "electabuzz",  True),
    (126, "magmar",      True),
    (127, "pinsir",      True),
    (128, "tauros",      False),
    (129, "magikarp",    True),
    (130, "gyarados",    True),
    (131, "lapras",      True),
    (132, "ditto",       False),
    (133, "eevee",       True),
    (134, "vaporeon",    True),
    (135, "jolteon",     True),
    (136, "flareon",     True),
    (137, "porygon",     False),
    (138, "omanyte",     True),
    (139, "omastar",     True),
    (140, "kabuto",      True),
    (141, "kabutops",    True),
    (142, "aerodactyl",  True),
    (143, "snorlax",     True),
    (144, "articuno",    True),
    (145, "zapdos",      False),
    (146, "moltres",     False),
    (147, "dratini",     True),
    (148, "dragonair",   True),
    (149, "dragonite",   True),
    (150, "mewtwo",      True),
    (151, "mew",         False),
]


def api_get_url(filename: str) -> str | None:
    """Query the MediaWiki API to get the direct download URL for a file."""
    try:
        resp = requests.get(
            API,
            params={
                "action": "query",
                "titles": f"File:{filename}",
                "prop": "imageinfo",
                "iiprop": "url",
                "format": "json",
            },
            headers=HEADERS,
            timeout=15,
        )
        data = resp.json()
        pages = data.get("query", {}).get("pages", {})
        for page in pages.values():
            if "missing" in page:
                return None
            imageinfo = page.get("imageinfo", [])
            if imageinfo:
                return imageinfo[0].get("url")
    except Exception:
        pass
    return None


def resolve_sprite_url(dex: int, gender_diff: bool) -> str | None:
    """Try male variant first, then genderless."""
    candidates = []
    if gender_diff:
        candidates.append(f"Spr_4pw_{dex:03d}_m.png")
    candidates.append(f"Spr_4pw_{dex:03d}.png")
    for candidate in candidates:
        url = api_get_url(candidate)
        if url:
            return url
    return None


def extract_frames(data: bytes) -> list[bytes]:
    """Extract frames from an APNG/PNG using Pillow."""
    img = Image.open(io.BytesIO(data))
    frames: list[bytes] = []
    try:
        while True:
            buf = io.BytesIO()
            frame = img.copy()
            if frame.mode not in ("P", "RGBA", "RGB"):
                frame = frame.convert("RGBA")
            frame.save(buf, format="PNG", optimize=True)
            frames.append(buf.getvalue())
            img.seek(img.tell() + 1)
    except EOFError:
        pass
    return frames if frames else [data]


def write_imageset(parent_dir: Path, name: str, png_bytes: bytes) -> None:
    """Write a single .imageset with the given PNG bytes."""
    iset = parent_dir / f"{name}.imageset"
    iset.mkdir(parents=True, exist_ok=True)
    png_name = f"{name}.png"
    (iset / png_name).write_bytes(png_bytes)
    contents = {
        "images": [{"filename": png_name, "idiom": "universal", "scale": "1x"}],
        "info": {"author": "xcode", "version": 1},
    }
    (iset / "Contents.json").write_text(json.dumps(contents, indent=2))


def remove_legacy_imagesets(sprites_dir: Path) -> None:
    """Remove old name-based imagesets (e.g. pikachu_static.imageset)."""
    for iset in sprites_dir.glob("*.imageset"):
        # Old imagesets use names like "pikachu_static", not "025_static"
        stem = iset.name.replace(".imageset", "")
        parts = stem.rsplit("_", 1)
        if len(parts) == 2 and not parts[0].isdigit():
            print(f"  Removing legacy imageset: {iset.name}")
            shutil.rmtree(iset)


def download_item_sprite(ui_dir: Path) -> None:
    """Download the single Pokéwalker item sprite."""
    print("\n[Item sprite]", end=" ", flush=True)
    try:
        resp = requests.get(ITEM_SPRITE_URL, headers=HEADERS, timeout=15)
        resp.raise_for_status()
        write_imageset(ui_dir, "item_sprite", resp.content)
        print("OK")
    except Exception as e:
        print(f"ERROR: {e}")


def download_road_images(roads_dir: Path) -> None:
    """Download Pokéwalker route preview images from Bulbagarden."""
    print("\n[Road preview images]")
    try:
        resp = requests.get(
            API,
            params={
                "action": "query",
                "list": "categorymembers",
                "cmtitle": "Category:Pokéwalker route images",
                "cmlimit": "50",
                "cmtype": "file",
                "format": "json",
            },
            headers=HEADERS,
            timeout=15,
        )
        members = resp.json().get("query", {}).get("categorymembers", [])
    except Exception as e:
        print(f"  ERROR fetching category: {e}")
        return

    for member in members:
        title = member.get("title", "")
        filename = title.replace("File:", "")
        url = api_get_url(filename)
        if not url:
            continue
        stem = Path(filename).stem.lower().replace(" ", "_").replace("'", "")
        print(f"  {filename} ...", end=" ", flush=True)
        try:
            img_resp = requests.get(url, headers=HEADERS, timeout=15)
            img_resp.raise_for_status()
            write_imageset(roads_dir, stem, img_resp.content)
            print("OK")
        except Exception as e:
            print(f"ERROR: {e}")
        time.sleep(0.1)


def main():
    project_root = Path(__file__).parent.parent
    assets_dir = project_root / "PokeWalker Watch App" / "Assets.xcassets"
    sprites_dir = assets_dir / "Sprites"
    ui_dir = assets_dir / "UI"
    roads_dir = assets_dir / "Roads"

    sprites_dir.mkdir(parents=True, exist_ok=True)
    ui_dir.mkdir(parents=True, exist_ok=True)
    roads_dir.mkdir(parents=True, exist_ok=True)

    # Remove legacy name-based imagesets first
    remove_legacy_imagesets(sprites_dir)

    total = len(GEN1)
    for idx, (dex, name, gender_diff) in enumerate(GEN1, 1):
        prefix = f"{dex:03d}"
        print(f"[{idx:3}/{total}] #{dex:03d} {name:<12} ...", end=" ", flush=True)

        # Check if already downloaded (skip re-download)
        if (sprites_dir / f"{prefix}_static.imageset").exists():
            print("skip (already exists)")
            continue

        url = resolve_sprite_url(dex, gender_diff)
        if not url:
            print("ERROR: URL not found")
            continue

        try:
            resp = requests.get(url, headers=HEADERS, timeout=15)
            resp.raise_for_status()
            data = resp.content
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

        write_imageset(sprites_dir, f"{prefix}_static",  frame0)
        write_imageset(sprites_dir, f"{prefix}_walk_0",  frame0)
        write_imageset(sprites_dir, f"{prefix}_walk_1",  frame1)

        n = len(frames)
        print(f"OK ({n} frame{'s' if n != 1 else ''})")
        time.sleep(0.1)  # be polite to the server

    download_item_sprite(ui_dir)
    download_road_images(roads_dir)

    print(f"\nDone.\n  Sprites → {sprites_dir}\n  UI      → {ui_dir}\n  Roads   → {roads_dir}")


if __name__ == "__main__":
    main()
