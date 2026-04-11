import Foundation

struct GameState: Codable {

    // MARK: - Active Pokémon & road
    var activePokemon: WalkerPokemon
    var currentRoadID: RoadID

    // MARK: - Lifetime stats
    var totalWatts: Int          // cumulative earned, never decreases (controls road unlocks)
    var lifetimeSteps: Int

    // MARK: - Persistent currency
    var currentWatts: Int        // spendable balance, persists across days (never resets)

    // MARK: - Session counters (reset daily at midnight)
    var sessionSteps: Int        // steps today — used for encounter tier calculation only
    var lastSessionDate: Date    // zeroed to calendar midnight

    // MARK: - Pokemon collection (persistent)
    var allCaughtPokemon: [WalkerPokemon]   // all ever-caught pokemon
    var caughtLegendaries: Set<String>       // rawValues of caught legendary species (for uniqueness)

    // MARK: - Bag (unlimited)
    var bag: [Item]

    // MARK: - First launch flag
    var hasChosenStarter: Bool

    // MARK: - Derived helpers

    var currentRoad: Road {
        Road.all.first { $0.id == currentRoadID } ?? Road.viridianForest
    }

    var unlockedRoads: [Road] {
        Road.all.filter { $0.wattsRequired <= totalWatts }
    }

    var canUseRadar: Bool {
        currentWatts >= GameConstants.radarCost
    }

    var canUseDowsing: Bool {
        currentWatts >= GameConstants.dowsingCost
    }

    // MARK: - Default state

    static var `default`: GameState {
        GameState(
            activePokemon: WalkerPokemon(species: Pokedex.all["bulbasaur"]!),
            currentRoadID: RoadID.viridianForest,
            totalWatts: 0,
            lifetimeSteps: 0,
            currentWatts: GameConstants.starterWatts,
            sessionSteps: 0,
            lastSessionDate: Calendar.current.startOfDay(for: Date()),
            allCaughtPokemon: [],
            caughtLegendaries: [],
            bag: [],
            hasChosenStarter: false
        )
    }
}
