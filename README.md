# pokewalker
Architecture overview

The app is a pure SwiftUI watchOS app with a clear layered structure:

Data layer (Models/)
| File | Role |
|---|---|
| Game​State​.swift | Plain Codable struct — the single source of truth for all persistent data (active pokemon, steps, watts, bag, captured team, etc.) |
| Walker​Pokemon​.swift | A single pokemon with mutable level, hp, happiness, EXP |
| Pokemon​Species​.swift | Immutable catalogue of all species (sprite names, stats, display names) |
| Battle.swift | Pure logic — Battle​Engine (no state), Battle​Phase enum (all battle UI states), Player​Action/Wild​Action enums |
| Route​.swift / Item.swift | Immutable catalogues with encounter pools and item lists |

Rule: models never import SwiftUI and hold no view state.

State manager (Managers/GameStateManager.swift)
Game​State​Manager is an Observable​Object injected app-wide via .environment​Object(). It owns the Game​State struct, exposes mutating methods (record​Catch, spend​Watts, replace​Team​Member…), and auto-saves to User​Defaults after every change with a 2-second debounce. Pedometer​Manager feeds step counts into it via apply​Pedometer​Update.

To add a new game action (e.g., "use item"): add a method here that mutates state, nothing else.

Navigation (Views/MainView.swift)
Main​View is the single root view. It owns:
• screen: ​Walker​Screen — which screen is shown
• pending​Button: ​Game​Button? — physical button events forwarded to child screens

The three Poké​Buttons at the bottom all call left​Button​Tapped() / center​Button​Tapped() / right​Button​Tapped(). These switch on screen and either change screen directly (simple navigation) or set pending​Button (forwarded to radar/dowsing/team via @​Binding).

To add a new screen: add a case to Walker​Screen, add a case in lcd​Content, add button handling in the three *​Button​Tapped() functions.

Screen views (Views/)
Each screen is a self-contained View that receives:
• @​Environment​Object var gsm: ​Game​State​Manager for data
• let on​Back: () -> ​Void for back-navigation
• @​Binding var button​Event: ​Game​Button? if it needs physical buttons (radar, team, dowsing)

Complex screens like Poke​Radar​View own their own local state machine (Battle​Phase) and pure logic flow entirely via async Task + with​Animation. There is no Combine, no view model class — just @​State and SwiftUI bindings.

To modify a screen's logic: the relevant view file is self-contained. Change handle​Button​Event for button behaviour, or the handle​*​Action methods for game logic.

Shared components (Views​/​Shared/, Extensions/)
Pixel​Sprite​View, HPBar​View, Exp​Bar​View, Watt​Counter​View — small reusable building blocks. Color​+​Theme​.swift centralises all LCD palette colours. View+PixelStyle.swift adds .pixel​Font(size:) and .pixel​Art(width​:height:) helpers.

To add a new colour or font helper: add it to the appropriate extension file and it's available everywhere.