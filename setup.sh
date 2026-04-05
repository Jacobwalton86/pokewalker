#!/bin/bash
set -e

echo "=== PokeWalker Setup ==="
echo ""

# 1. Install xcodegen if missing
if ! command -v xcodegen &> /dev/null; then
    echo "Installing xcodegen via Homebrew..."
    if ! command -v brew &> /dev/null; then
        echo "ERROR: Homebrew not found. Install it from https://brew.sh then re-run this script."
        exit 1
    fi
    brew install xcodegen
fi

echo "Generating Xcode project..."
xcodegen generate

echo ""
echo "=== Done! ==="
echo ""
echo "Next steps:"
echo "  1. Download the Press Start 2P font:"
echo "     https://fonts.google.com/specimen/Press+Start+2P"
echo "     → Place PressStart2P-Regular.ttf in:"
echo "       'PokeWalker Watch App/Resources/Fonts/'"
echo ""
echo "  2. Add Pokémon sprites to Assets.xcassets/Sprites/"
echo "     Name each file: {species}_walk_0.png, {species}_walk_1.png, {species}_static.png"
echo "     Species names (lowercase): pikachu, rattata, meowth, ekans, jigglypuff, magikarp,"
echo "       natu, bellsprout, hoothoot, caterpie, metapod, exeggcute"
echo "     Source: The Spriters Resource → HeartGold/SoulSilver → Pokéwalker"
echo "     Or use the PokeAPI sprite URL: https://pokeapi.co/api/v2/pokemon/{id}/"
echo ""
echo "  3. Open PokeWalker.xcodeproj in Xcode"
echo "  4. Set your Development Team in Signing & Capabilities"
echo "  5. Build to Apple Watch (requires physical device for CMPedometer)"
echo ""
echo "  Simulator note: Pedometer returns 0 on simulator — use a physical watch for real testing."
