import Foundation

struct GameState: Codable {

    // MARK: - Active Pokémon & route
    var activePokemon: WalkerPokemon
    var currentRouteID: String

    // MARK: - Lifetime stats
    var totalWatts: Int         // cumulative, never resets (controls route unlocks)
    var lifetimeSteps: Int

    // MARK: - Session counters (reset daily)
    var sessionSteps: Int       // steps in the current session
    var sessionWatts: Int       // watts earned this session
    var sessionCatches: Int     // max 3 per day
    var sessionDowsingUses: Int // max 2 per day
    var bag: [Item]             // max 3 items
    var capturedThisSession: [WalkerPokemon]
    var lastSessionDate: Date   // zeroed to calendar midnight

    // MARK: - First launch flag
    var hasChosenStarter: Bool

    // MARK: - Derived helpers
    var currentRoute: Route {
        Route.all.first { $0.id == currentRouteID } ?? .refreshingField
    }

    var unlockedRoutes: [Route] {
        Route.all.filter { $0.wattsRequired <= totalWatts }
    }

    var canUseRadar: Bool {
        sessionCatches < 3 && sessionWatts >= 10
    }

    var canUseDowsing: Bool {
        sessionDowsingUses < 2 && sessionWatts >= 3 && bag.count < 3
    }

    // MARK: - Default state

    static var `default`: GameState {
        GameState(
            activePokemon: WalkerPokemon(species: .pikachu),
            currentRouteID: Route.refreshingField.id,
            totalWatts: 0,
            lifetimeSteps: 0,
            sessionSteps: 0,
            sessionWatts: 0,
            sessionCatches: 0,
            sessionDowsingUses: 0,
            bag: [],
            capturedThisSession: [],
            lastSessionDate: Calendar.current.startOfDay(for: Date()),
            hasChosenStarter: false
        )
    }
}
