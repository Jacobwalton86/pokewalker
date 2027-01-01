#!/bin/bash
set -e
python3 -m pip install --quiet pillow --break-system-packages || python3 -m pip install --quiet pillow
python3 scripts/make_icon.py
ls -l "PokeWalker Watch App/Assets.xcassets/AppIcon.appiconset/pokeball.png"
