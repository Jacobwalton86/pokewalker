# CLAUDE.md — PokeWalker

## Documentation maintenance

> [!IMPORTANT]
> **After every task — without exception — re-read `README.md` and `CLAUDE.md` and update any section that is no longer accurate.** Do not wait for the user to ask. A task is not complete until the docs reflect the current state of the code.

This applies whenever changes introduce a new architectural pattern, modify the navigation model, add a new subsystem, or establish a new design convention. This includes but is not limited to:

- New `@MainActor` managers or singletons
- New screen routing cases in `WalkerScreen`
- New data model types or relationships
- Changes to state persistence or save/load logic
- New colour tokens or font helpers
- New sprite naming conventions

Update only the sections that are directly relevant. Do not rewrite unrelated sections.

## What this project is

A watchOS-only SwiftUI app that emulates the Pokéwalker pedometer device from Pokémon HeartGold/SoulSilver. Walk → earn Watts → battle wild Pokémon → find items → evolve your team. There is no iOS companion app.

## Build

```bash
# Regenerate the Xcode project (required after editing project.yml)
xcodegen generate

# Build for simulator
xcodebuild -scheme "PokeWalker Watch App" \
  -destination "platform=watchOS Simulator,id=8B9C9950-5B5F-40B7-83A7-813676D06874" \
  build 2>&1 | tail -5
```

> **MANDATORY:** Run the build command after every code change — no exceptions. Do not report a task as complete unless the build output ends with `** BUILD SUCCEEDED **`. If it fails, fix all errors before responding to the user.

> **MANDATORY:** After every code change that touches `Models/`, `Constants.swift`, or `PokeWalkerTests/`, also run the test suite. Do not report a task as complete unless all tests pass.
>
> ```bash
> xcodebuild test -scheme PokeWalkerTests -destination "platform=macOS,arch=arm64" CODE_SIGNING_ALLOWED=NO 2>&1 | tail -5
> ```

Swift version: **6.0** (strict concurrency enabled). Xcode 26+, watchOS 26+ deployment target.

## Key architecture rules

1. **Models never import SwiftUI.** `GameState`, `WalkerPokemon`, `PokemonSpecies`, `Battle`, `Route`, `Item` are pure data — no view coupling.

2. **All state mutations go through `GameStateManager`.** It is `@MainActor` and `ObservableObject`. Add a method here to change game state; never mutate `gsm.state` directly from a view.

3. **`PedometerManager` is also `@MainActor`.** CoreMotion callbacks dispatch to the main actor via `Task { @MainActor in … }` — never with `DispatchQueue.main`.

4. **No `DispatchQueue` anywhere.** The codebase uses Swift Concurrency throughout. Use `Task { … }` + `await Task.sleep(for: …)` for delayed work.

5. **Pixel font helper.** Use `.pixelFont(size:)` (defined in `View+PixelStyle.swift`) instead of `.font(.custom("PressStart2P-Regular", size:))`.

6. **Colour palette.** All colours live in `Color+Theme.swift`. Use semantic tokens (`walkerAccent`, `lcdInk`, `lcdBg` …) rather than hardcoded values.

## Navigation model

`MainView` owns `screen: WalkerScreen` and routes all button presses. Physical buttons are forwarded to active screens via `@Binding var buttonEvent: GameButton?`. To add a screen:

1. Add a case to `WalkerScreen` in `MainView.swift`
2. Add a branch in `lcdContent(lcdInnerH:screenW:)`
3. Handle the three button methods (`leftButtonTapped`, `centerButtonTapped`, `rightButtonTapped`) and optionally `centerButtonLongPressed`

`GameButton` has four cases: `.left`, `.center`, `.right`, `.centerLong` (long-press on the center button). `centerLong` is currently used by the Team and Radar screens.

Some screens consume the right button internally for tab switching rather than navigating to a new screen — `PokedexView` uses right to switch between the DEX (Pokémon) and ITEMS tabs, with left stepping back through tabs before returning to the menu.

Screens can carry associated values — e.g. `.evolutionCutscene(from: PokemonSpecies, to: PokemonSpecies)` — when the screen needs parameters that shouldn't live in `GameStateManager`. Evolution cutscenes are triggered by `GameStateManager.pendingEvolution` and observed by `MainView`.

## Adding a new Pokémon

Add a single `.init(...)` entry to the array in `Pokedex.swift`. No other file needs changing:

- `rawValue` (String key), Pokédex number, optional `name:` override
- `levels:` wild level range; `evo:` / `branchEvos:` evolution wiring (uses String keys — no forward-reference issues)
- `roads:` encounter pool entries, e.g. `[.viridianForest: .common]`; use `.legendary` rarity for the legendary-roll slot
- `isStarter: true` to include in starter selection; `isLegendary: true` to mark as legendary

### Evolution conditions

`EvolutionCondition` currently supports four cases — use whichever fits the Pokémon:

| Case | Meaning |
|---|---|
| `.level(Int)` | Evolves automatically when the level threshold is reached |
| `.item(Item)` | Requires a specific item (stone, link cable) to be used |
| `.happiness(Int)` | Evolves when happiness reaches the threshold *(not yet wired — see below)* |
| `.happinessAtTime(Int, HourRange)` | Happiness + specific hour window (e.g. night = `HourRange(start:20, end:4)`) *(not yet wired)* |

The `.happiness` and `.happinessAtTime` cases are defined and display correctly in the Pokédex, but automatic checking (analogous to `checkLevelEvolution()`) is not implemented yet. When you add one, also add a `checkHappinessEvolution()` method in `GameStateManager` that is called after `increaseHappiness(by:)`.

## Adding a new item

Add a single `.init(...)` entry to the `Item.all` array in `Item.swift`. No other file needs changing:

```swift
Item("myNewItem", "Display Name", "Effect hint", .grantXP(50),
     roads: [.viridianForest: 3, .route1: 2])
```

- First string: `rawValue` (unique key, used for `Codable` save/load)
- Second string: `displayName` (shown in the bag UI)
- Third string: `effectDescription` (brief hint shown under the name)
- Fourth argument: `ItemEffect` — one of `.grantXP(Int)`, `.levelUp`, `.evolution`, `.increaseHappiness(Int)`
- `roads:` — map of `RoadID → weight` for the loot pool; omit roads where this item should not appear. `Road.itemPool` is derived automatically from this data.

Then add a named shortcut at the bottom of the `extension Item` block so it can be referenced with dot syntax:

```swift
static var myNewItem: Item { catalog["myNewItem"]! }
```

Per-item sprite assets live in `Assets.xcassets/Items/`. Each item ships with its own `<rawValue>.imageset/` folder (currently all show the same placeholder sprite). Drop a PNG into the matching imageset folder when a unique sprite is ready — no code changes needed.

## Adding a new game action

1. Add a `func` to `GameStateManager` that mutates `state`
2. Call it from the relevant view
3. Save is automatic (debounced 2 s `Task`)

## Assets

Sprites are included in the repository in `Assets.xcassets/Sprites/`. Naming pattern: `NNN_static`, `NNN_walk_0`, `NNN_walk_1` (zero-padded Pokédex number). The pixel font `PressStart2P-Regular.ttf` is in `Resources/Fonts/`.

To regenerate or update sprites, use `uv run scripts/download_sprites.py` (never `pip install` or `python` directly). If new libraries need to be installed, use `uv add [library-name]`.

## Python scripts

Any Python tooling in this repo must be run via `uv`:

```bash
uv run scripts/download_sprites.py
```

Never use `pip install` globally or invoke `python`/`python3` directly.

## Tests

Unit tests live in `PokeWalkerTests/` and compile on macOS (no simulator needed). Run them with:

```bash
xcodebuild test -scheme PokeWalkerTests -destination "platform=macOS,arch=arm64" CODE_SIGNING_ALLOWED=NO
```

The test target includes `PokeWalker Watch App/Models/` and `Constants.swift` directly — **no `@testable import`**, the types are compiled into the test bundle. `PokemonSpecies._evolution` and `._branchEvolutions` are `internal` (not `private`) so tests can validate raw evolution keys.

Seven test suites:
- **PokedexIntegrityTests** — all 151 Pokémon present, valid names, evolution targets, obtainability, legendary invariants
- **WalkerPokemonTests** — EXP formula, multi-level jumps, watt modifier tiers, `canEvolveByLevel`, `possibleEvolutionsWithItem`
- **BattleEngineTests** — catch probability calculations with rarity modifiers
- **GameStateTests** — `unlockedRoads`, `canUseRadar`, `canUseDowsing` threshold logic
- **PokemonSpeciesTests** — species loading and `Codable` round-trips
- **RoadTests** — step-tier encounter filtering (0–999, 1 000–4 999, 5 000+)
- **ItemTests** — catalog completeness (all cases have non-empty names/descriptions), effect correctness per item, `Codable` round-trips, road pool validity

When adding a new Pokémon or evolution path, run the tests to check Pokédex integrity. When adding a new item, run the tests to verify catalog completeness.

## What is NOT implemented

- No companion iOS app

## Constants

All semantic values live in `Constants.swift` — three namespaces:

| Namespace | What it covers |
|---|---|
| `GameConstants` | Watt costs, step thresholds, happiness tiers, level cap, starter values, dowsing odds |
| `BattleConstants` | HP segments, hit probabilities, wild-action weights, catch probabilities, animation offsets and timing (`animationMoveMs`, `animationReturnMs`, `animationFlashMs`) |
| `SpriteConstants` | Sprite aspect ratio (`aspectRatio`, `inverseAspectRatio`), standard/small/tiny fixed dimensions |

**Rule:** if a number has a name in the game design (watt cost, happiness threshold, etc.) it belongs in `Constants.swift`. Pure layout values (padding, corner radius, divider thickness) stay inline — naming them adds noise without clarity.

## Responsive sprite sizing

`SpriteConstants` stores **fixed pixel dimensions** calibrated for the smallest supported Apple Watch face (~136 pt wide, 38 mm). They work on all current sizes but will appear proportionally smaller on the Ultra.

The **correct pattern** for new screens that show sprites is to size them from a `GeometryReader` instead:

```swift
GeometryReader { geo in
    let spriteW = geo.size.width * 0.55
    let spriteH = spriteW / SpriteConstants.aspectRatio
    PixelSpriteView(imageName: species.spriteName, width: spriteW, height: spriteH)
}
```

The main walking screen already follows this pattern. Use fixed `SpriteConstants` sizes only in compact list rows (`tinyWidth/tinyHeight`) or when a proportional layout isn't practical.

## Shared UI components

`Views/Shared/` contains reusable building blocks:

- **`WindowedListView`** — three-row scrollable list (prev/selected/next) used by TeamView, PokedexView, and RouteSelectView. Always place it inside a `CrownSelector` so digital crown rotation drives `selectedIndex`. Signature: `WindowedListView(count:selectedIndex:rowHeight:row:)`.
- **`CrownSelector`** — owns digital crown focus and drives a `selectedIndex` binding.
- **`PixelSpriteView` / `AnimatedSpriteView`** — renders sprite assets with pixel-perfect interpolation.
- **`HPBarView` / `ExpBarView` / `WattCounterView`** — HUD elements used in battle and status screens.

## Common pitfalls

- **Don't capture `self` in a background closure and update `@Published` properties directly.** Always hop to `@MainActor` via `Task { @MainActor in … }`.
- **`BattlePhase` is a local state machine in `PokeRadarView`, not in `GameStateManager`** — battle data is transient, not persisted.
- **Stone evolutions are deterministic** — each stone maps to exactly one target (e.g. Water Stone → Vaporeon). There is no choice screen; `useItemOnActivePokemon` resolves the target via `possibleEvolutionsWithItem` and evolves immediately.
- **`state.activePokemon` must always be kept in sync with `allCaughtPokemon`** via `syncActivePokemonInCollection()` after any mutation.
- **Evolution cutscenes use `pendingEvolution`, not a screen parameter alone.** `GameStateManager` sets `pendingEvolution` when a level-up triggers evolution; `MainView` observes it and transitions to `.evolutionCutscene(from:to:)`. Clear `pendingEvolution` after the cutscene completes.
