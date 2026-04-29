# PokeWalker

An Apple Watch app that recreates the Pokéwalker experience from Pokémon HeartGold/SoulSilver. Walk to earn Watts, encounter wild Pokémon, find items, and evolve your team — all from your wrist.

<p align="center">
  <img src="screenshots/starter_screen.png" width="150">
  <img src="screenshots/walk_screen.png" width="150">
  <img src="screenshots/menu_screen.png" width="150">
  <img src="screenshots/battle_screen.png" width="150">
</p>
<p align="center">
  <img src="screenshots/dowsing_screen.png" width="150">
  <img src="screenshots/pokedex_screen.png" width="150">
  <img src="screenshots/info_screen.png" width="150">
</p>

## Requirements

- Xcode 26+
- watchOS 26+ target device or simulator
- Swift 6.0

## Building

The project uses [XcodeGen](https://github.com/yonaskolb/XcodeGen) to generate the `.xcodeproj` from `project.yml`.

```bash
brew install xcodegen
xcodegen generate
open PokeWalker.xcodeproj
```

Select the **PokeWalker Watch App** scheme and run on a watchOS simulator or device.

> **Running on a physical Apple Watch:** set `DEVELOPMENT_TEAM` in `project.yml` to your Apple Developer Team ID before generating the project.

## Testing

Unit tests cover the pure-Swift model layer (Pokédex integrity, EXP/level-up logic, watt modifiers, evolution helpers). They compile and run on macOS — no watchOS simulator required.

```bash
xcodegen generate   # if project.yml changed
xcodebuild test \
  -scheme PokeWalkerTests \
  -destination "platform=macOS,arch=arm64" \
  CODE_SIGNING_ALLOWED=NO
```

Seven test suites:
- **PokedexIntegrityTests** — all 151 Pokémon present, canonical names, valid evolution targets, obtainability graph, ascending level thresholds in 3-stage lines, legendary rarity invariants
- **WalkerPokemonTests** — EXP formula, multi-level jumps, watt modifier tiers, `canEvolveByLevel`, `possibleEvolutionsWithItem`
- **BattleEngineTests** — catch probability calculations with rarity modifiers
- **GameStateTests** — `unlockedRoads`, `canUseRadar`, `canUseDowsing` threshold logic
- **PokemonSpeciesTests** — species loading and `Codable` round-trips
- **RoadTests** — step-tier encounter filtering (0–999, 1 000–4 999, 5 000+)
- **ItemTests** — catalog completeness, effect correctness, `Codable` round-trips, road pool validity

## CI

Every push to `main` and every PR triggers two GitHub Actions jobs:

| Job | What it does |
|---|---|
| **Format Check** | Lints all Swift files with `swift-format`; fails if anything is not formatted |
| **Build & Test** | `xcodegen generate`, build the watchOS app, run unit tests on macOS |

## Project structure

```
PokeWalker Watch App/
├── App/                  # @main entry point and root ContentView
├── Models/               # Pure data layer — no SwiftUI imports
├── Managers/             # Observable state + CoreMotion integration
├── Views/                # Screen views, shared components, extensions
│   ├── Radar/            # Battle encounter screens
│   ├── Dowsing/          # Item-find screens
│   └── Shared/           # Reusable UI components
├── Extensions/           # Color palette and View style helpers
├── Resources/            # PressStart2P pixel font
└── Assets.xcassets/      # Sprites, menu icons, app icon
```

## Architecture

### Data layer (`Models/`)

| File | Role |
|---|---|
| `GameState.swift` | Single `Codable` struct — the sole source of truth for all persistent data |
| `WalkerPokemon.swift` | A mutable Pokémon instance: level, EXP, happiness, species |
| `PokemonSpecies.swift` | `PokemonSpecies` type: identity, evolutions, sprite names, Codable as plain string |
| `Pokedex.swift` | All 151 Gen-1 species data — one `.init(...)` entry per Pokémon, no duplication |
| `Battle.swift` | Pure stateless battle logic (`BattleEngine`) and phase/action enums |
| `Route.swift` | 8 roads with encounter pools, item pools, and step-tier unlock rules |
| `Item.swift` | 14 item types — `Item.all` is the single source of truth; each entry declares name, effect, and road loot weights in one `.init(...)` line |

**Rule:** models never import SwiftUI and carry no view state.

### State manager (`Managers/`)

`GameStateManager` is an `@MainActor ObservableObject` injected app-wide via `.environmentObject()`. It owns `GameState`, exposes mutating methods (`recordCatch`, `spendWatts`, `releasePokemon` …), and auto-saves to `UserDefaults` after every change with a 2-second debounced `Task`.

`PedometerManager` is also `@MainActor`. It wraps `CMPedometer` and publishes `sessionSteps`; the CoreMotion callbacks dispatch back to the main actor via `Task { @MainActor in … }`.

To add a new game action: add a `@MainActor` method to `GameStateManager` that mutates `state`.

### Navigation (`Views/MainView.swift`)

`MainView` is the single root view. It owns:

- `screen: WalkerScreen` — which screen is shown
- `pendingButton: GameButton?` — physical button events forwarded to child screens

The three Pokémon-style buttons at the bottom call `leftButtonTapped()` / `centerButtonTapped()` / `rightButtonTapped()`. These switch on `screen` and either change screen directly or set `pendingButton` (forwarded to radar/dowsing/team via `@Binding`).

To add a new screen: add a case to `WalkerScreen`, add a branch in `lcdContent`, and add button handling in the three `*ButtonTapped()` functions.

### Screen views (`Views/`)

Each screen is a self-contained `View` that receives:

- `@EnvironmentObject var gsm: GameStateManager` — for data
- `let onBack: () -> Void` — for back-navigation
- `@Binding var buttonEvent: GameButton?` — if it needs physical buttons (radar, team, dowsing)

Complex screens like `PokeRadarView` own a local `BattlePhase` state machine and drive all logic via `async Task + withAnimation`. There is no separate view model — just `@State` and SwiftUI bindings.

To modify a screen: the relevant view file is self-contained. Change `handleButtonEvent` for button behaviour, or the `handle*Action` methods for game logic.

### Shared components (`Views/Shared/`, `Extensions/`)

| Component | Purpose |
|---|---|
| `PixelSpriteView` | Renders sprite assets with `multiply` blend mode for the LCD look |
| `AnimatedSpriteView` | Alternates between two walk-cycle frames at 2 fps |
| `HPBarView` | 4-segment health bar used in battles |
| `ExpBarView` | Thin EXP progress bar |
| `WattCounterView` | Watt balance widget |
| `CrownSelector` | Generic Digital Crown wrapper — snap-to-index with haptics; used in Pokédex and road selection |
| `Color+Theme.swift` | Full LCD palette + semantic colour tokens |
| `View+PixelStyle.swift` | `.pixelFont(size:)` and `Image.pixelArt(width:height:)` helpers |

To add a colour or font helper: add it to the appropriate extension file.

## Game mechanics

### Watts
- Earned at a rate of 1 W per 20 steps, modified by active Pokémon happiness (×0.75–×1.25)
- Spent on Radar (10 W) and Dowsing (3 W)
- Cumulative lifetime Watts unlock higher roads

### Pokémon Radar
- Costs 10 W; rolls an encounter from the current road's pool
- Pool expands with daily step count: 0–999 steps = very common only; 1 000–4 999 = + common; 5 000+ = + rare
- Legendary: 5% chance at 10 000+ daily steps if that legendary is uncaught
- Battle is turn-based: ◀ Attack | ● Throw Ball | ▶ Dodge

### Dowsing
- Costs 3 W; 50% chance to find an item from the road's loot table

### Evolution
- Level-based: triggers automatically on level-up (walking or XP items)
- Item-based: use stones or Link Cable from the Team → Bag tab; stone evolutions are deterministic (Water Stone → Vaporeon, Thunder Stone → Jolteon, Fire Stone → Flareon)

### Roads
8 roads unlock progressively by lifetime Watts. Each road has its own encounter pool, item loot table, and an optional legendary.

| Road | Unlock | Legendary |
|---|---|---|
| Viridian Forest | 0 W | — |
| Route 1 | 0 W | — |
| Cerulean Cape | 0 W | Articuno |
| Mt. Moon | 500 W | Mew |
| Lavender Tower | 1 500 W | Zapdos |
| Vermilion Docks | 3 000 W | Moltres |
| Safari Zone | 6 000 W | — |
| Victory Road | 10 000 W | Mewtwo |

## Screens & controls

The three physical buttons are **◀** (left), **●** (center), and **▶** (right). Long-pressing **●** triggers a fourth action on screens that support it. The Digital Crown scrolls any screen that has a list.

### Walk screen
Default view — your Pokémon walks, steps and Watts accumulate.

| Button | Action |
|---|---|
| ◀ | Open menu (jumps to Parameters slot) |
| ● | Open menu (jumps to Pokédex slot) |
| ▶ | Open menu (jumps to Pokémon Radar slot) |

### Menu
Six icon slots: **Radar · Dowsing · Pokédex · Infos · In Team · Parameters**. Current Watt balance is shown at the top.

| Button | Action |
|---|---|
| ◀ | Previous slot (or back to walk if at slot 1) |
| ● | Enter selected screen |
| ▶ | Next slot (or back to walk if at slot 6) |

### Pokémon Radar
Costs 10 W. Rolls an encounter from the current road's pool, then starts a turn-based battle.

| Button | Action |
|---|---|
| ◀ | Attack |
| ● | Throw Ball (catch attempt) |
| ▶ | Dodge |
| ● hold | Flee |

Buttons lock during animations. After a catch / escape / flee result, any button returns to walk.

### Dowsing
Costs 3 W. A row of grass tufts hides one item; you have 5 attempts to find it.

| Button | Action |
|---|---|
| ◀ | Move cursor left |
| ● | Dig at cursor position |
| ▶ | Move cursor right |
| ● hold | Exit (forfeit remaining attempts) |

After an item appears, press ● to collect it and return to walk. If all attempts miss, any button exits.

### Pokédex
Two tabs — **DEX** lists all 151 species; **ITEMS** lists all items. Scroll with the Digital Crown.

| Button | DEX tab | ITEMS tab |
|---|---|---|
| ◀ | Back to menu | Switch to DEX tab |
| ● | Open species detail | Open item detail |
| ▶ | Switch to ITEMS tab | — |

In a detail view, press ◀ or ● to return to the list.

### Infos (Status)
Read-only stats for your active Pokémon. Scroll with the Digital Crown.

| Button | Action |
|---|---|
| ◀ | Back to menu |
| ● | Back to walk screen |

### In Team
Two tabs — **TEAM** lists all caught Pokémon; **BAG** lists held items. Scroll with the Digital Crown.

**TEAM tab**

| Button | Action |
|---|---|
| ◀ | Back to menu |
| ● | Set selected Pokémon as active → walk screen |
| ▶ | Switch to BAG tab |
| ● hold | Release selected Pokémon (confirmation required) |

**BAG tab**

| Button | Action |
|---|---|
| ◀ | Switch to TEAM tab |
| ● | Use selected item on active Pokémon |
| ● hold | Discard selected item (confirmation required) |

During a release/discard confirmation: ◀ / ▶ move the YES/NO cursor; ● confirms; ● hold cancels.

### Parameters
Road-selection hub.

| Button | Action |
|---|---|
| ◀ | Back to menu |
| ● | Open road selection |

**Road selection:** Digital Crown scrolls the list. ● confirms the highlighted road and returns to walk. ◀ cancels back to Parameters. Locked roads (insufficient lifetime Watts) cannot be selected.

### Evolution cutscene
Plays automatically when a Pokémon levels up and meets its evolution condition, or when an evolution item is used.

| Button | Action |
|---|---|
| ● | Dismiss and return to previous screen |

## Assets

Sprites are included in the repository inside `Assets.xcassets/Sprites/`. They follow the naming pattern `NNN_static`, `NNN_walk_0`, `NNN_walk_1` where `NNN` is the zero-padded Pokédex number (e.g. `001_static`).

The pixel font `PressStart2P-Regular.ttf` is present in `Resources/Fonts/`.

## Disclaimer

This is an unofficial fan project and is not affiliated with, endorsed by, or sponsored by Nintendo, Game Freak, or Creatures Inc. Pokémon and all related names, characters, and game mechanics are trademarks of Nintendo / Creatures Inc. / Game Freak. Pokémon sprites used in this app are © Nintendo / Game Freak. No commercial use is intended or implied.