import Foundation
import WatchKit
import Combine

// MARK: - Item use result

enum UseItemResult {
    case xpGranted(Int)
    case leveledUp
    case evolved(PokemonSpecies)
    case happinessUp(Int)
    case notApplicable
}

@MainActor
final class GameStateManager: ObservableObject {

    @Published var state: GameState {
        didSet { scheduleSave() }
    }

    /// Set by applyPedometerUpdate when the active pokemon levels up into an evolution.
    @Published var pendingEvolution: (from: PokemonSpecies, to: PokemonSpecies)? = nil

    private let stateKey = "gameState_v2"
    private var saveTask: Task<Void, Never>?

    /// Non-persisted baseline offset for the CMPedometer cumulative counter.
    /// When a day boundary is crossed while the pedometer is still running from the
    /// previous midnight, we record the current cumulative reading here so that future
    /// deltas only credit steps taken *today*. Reset to 0 whenever the pedometer is
    /// explicitly restarted from today's midnight (app launch / scene becoming active).
    private var pedometerOffset: Int = 0

    // MARK: - Init

    init() {
        if let data = UserDefaults.standard.data(forKey: "gameState_v2"),
           let saved = try? JSONDecoder().decode(GameState.self, from: data) {
            state = saved
        } else {
            state = .default
        }
        checkAndResetSessionIfNeeded()
    }

    // MARK: - Session management

    func checkAndResetSessionIfNeeded() {
        let todayStart = Calendar.current.startOfDay(for: Date())
        if state.lastSessionDate < todayStart {
            state.sessionSteps = 0
            state.lastSessionDate = todayStart
        }
        // Always reset the offset: this method is always called immediately before
        // pedometer.startTracking(from: todayStart), which restarts CMPedometer from
        // today's midnight. The new cumulative counter starts near 0, so the offset
        // must be 0 — even if applyPedometerUpdate previously set a non-zero offset
        // when a day boundary was crossed while the app was still running.
        pedometerOffset = 0
    }

    // MARK: - Pedometer integration

    /// Called whenever PedometerManager publishes a new step count.
    /// `steps` is cumulative from the pedometer's current session start — idempotent.
    func applyPedometerUpdate(steps: Int) {
        let todayStart = Calendar.current.startOfDay(for: Date())
        if state.lastSessionDate < todayStart {
            // Day boundary crossed while the pedometer was still running from the
            // previous midnight. `steps` is cumulative since yesterday's midnight,
            // so it includes yesterday's total. Record it as the offset so future
            // deltas only credit today-only steps, then reset the daily counters.
            // (The normal path — app waking up in the morning — goes through
            // checkAndResetSessionIfNeeded + pedometer.startTracking instead, which
            // restarts the pedometer from today's midnight and resets the offset to 0.)
            pedometerOffset = steps
            state.sessionSteps = 0
            state.lastSessionDate = todayStart
            // adjustedSteps below would be 0 here, so falling through vs returning
            // makes no difference — the guard kills the call either way.
            return
        }

        // Subtract the offset so `adjustedSteps` always represents today-only steps.
        let adjustedSteps = steps - pedometerOffset
        guard adjustedSteps > state.sessionSteps else { return }

        let addedSteps = adjustedSteps - state.sessionSteps
        // Reject implausibly large deltas — CMPedometer can return a corrupted cumulative
        // count after a workout session on watchOS. Legitimate values are bounded by a
        // full day's steps for a very active user; corrupted values are in the millions.
        guard addedSteps < 100_000 else { return }
        let totalStepsForWatts = state.lifetimeSteps + addedSteps
        let newTotalWatts = Int(Double(totalStepsForWatts / GameConstants.stepsPerWatt) * state.activePokemon.wattModifier)
        let addedWatts = max(0, newTotalWatts - state.totalWatts)

        state.sessionSteps = adjustedSteps
        state.lifetimeSteps += addedSteps
        state.totalWatts = newTotalWatts
        state.currentWatts += addedWatts

        // EXP: 1 per step
        if addedSteps > 0 {
            let leveledUp = state.activePokemon.applyExp(addedSteps)
            if leveledUp {
                syncActivePokemonInCollection()
                checkLevelEvolution()
            }
        }

        // Happiness: +1 per happinessStepInterval lifetime steps
        let interval = GameConstants.happinessStepInterval
        let prevMilestone = (state.lifetimeSteps - addedSteps) / interval
        let newMilestone  = state.lifetimeSteps / interval
        if newMilestone > prevMilestone {
            increaseHappiness(by: newMilestone - prevMilestone)
        }
    }

    // MARK: - Watts

    func spendWatts(_ amount: Int) {
        state.currentWatts = max(0, state.currentWatts - amount)
    }

    // MARK: - Catching

    func recordCatch(_ pokemon: WalkerPokemon) {
        state.allCaughtPokemon.append(pokemon)
        if pokemon.species.isLegendary {
            state.caughtLegendaries.insert(pokemon.species.rawValue)
        }
        WKInterfaceDevice.current().play(.success)
    }

    // MARK: - Dowsing

    func spendDowsingWatts() {
        spendWatts(GameConstants.dowsingCost)
    }

    func addItemToBag(_ item: Item) {
        state.bag.append(item)
    }

    // MARK: - Road

    func setRoad(_ road: Road) {
        guard state.unlockedRoads.contains(road) else { return }
        state.currentRoadID = road.id
    }

    // MARK: - Active pokemon switching

    func switchActivePokemon(to pokemon: WalkerPokemon) {
        state.activePokemon = pokemon
    }

    // MARK: - Item usage

    /// Use the given bag item on the active pokemon.
    /// Removes the item from the bag if consumed.
    @discardableResult
    func useItemOnActivePokemon(_ item: Item) -> UseItemResult {
        guard let index = state.bag.firstIndex(of: item) else { return .notApplicable }

        switch item.effect {

        case .grantXP(let xp):
            state.bag.remove(at: index)
            let leveled = state.activePokemon.applyExp(xp)
            syncActivePokemonInCollection()
            if leveled {
                checkLevelEvolution()
                return .leveledUp
            }
            return .xpGranted(xp)

        case .levelUp:
            state.bag.remove(at: index)
            if state.activePokemon.level < GameConstants.maxLevel {
                state.activePokemon.level += 1
                state.activePokemon.exp = PokemonSpecies.expForLevel(state.activePokemon.level)
            }
            syncActivePokemonInCollection()
            checkLevelEvolution()
            return .leveledUp

        case .evolutionStone:
            let options = state.activePokemon.possibleEvolutionsWithItem(item)
            guard let target = options.first else { return .notApplicable }
            state.bag.remove(at: index)
            evolveActivePokemon(into: target)
            return .evolved(target)

        case .linkCable:
            let options = state.activePokemon.possibleEvolutionsWithItem(item)
            if options.isEmpty { return .notApplicable }
            state.bag.remove(at: index)
            evolveActivePokemon(into: options[0])
            return .evolved(options[0])

        case .increaseHappiness(let amount):
            state.bag.remove(at: index)
            increaseHappiness(by: amount)
            return .happinessUp(amount)
        }
    }

    // MARK: - Evolution

    /// Evolve the active pokemon into the given species.
    /// Replaces the species in both `activePokemon` and `allCaughtPokemon` (first matching id).
    func evolveActivePokemon(into species: PokemonSpecies) {
        state.activePokemon.species = species
        syncActivePokemonInCollection()
    }

    // MARK: - Release

    /// Removes a pokemon from the team. Cannot release the last pokemon.
    /// If the released pokemon is the active one, switches to the first remaining.
    func releasePokemon(_ pokemon: WalkerPokemon) {
        guard state.allCaughtPokemon.count > 1 else { return }
        state.allCaughtPokemon.removeAll { $0.id == pokemon.id }
        if state.activePokemon.id == pokemon.id {
            state.activePokemon = state.allCaughtPokemon[0]
        }
    }

    /// Removes one copy of the given item from the bag.
    func discardItem(_ item: Item) {
        if let idx = state.bag.firstIndex(of: item) {
            state.bag.remove(at: idx)
        }
    }

    // MARK: - Starter

    func completeStarterSelection(species: PokemonSpecies) {
        let starter = WalkerPokemon(species: species, level: GameConstants.starterLevel, happiness: GameConstants.starterHappiness)
        state.activePokemon = starter
        state.allCaughtPokemon = [starter]
        state.hasChosenStarter = true
        // Anchor the pedometer baseline to right now so no steps accumulated
        // before starter selection (including any backfill after permission grant)
        // are credited as EXP or watts.
        state.lastSessionDate = Date()
        state.sessionSteps = 0
    }

    func resetForNewStarter() {
        state = .default
    }

    func increaseHappiness(by amount: Int = 1) {
        state.activePokemon.happiness = max(GameConstants.minHappiness, min(GameConstants.maxHappiness, state.activePokemon.happiness + amount))
        syncActivePokemonInCollection()
    }

    // MARK: - Persistence

    private func scheduleSave() {
        saveTask?.cancel()
        saveTask = Task {
            try? await Task.sleep(for: .seconds(2))
            guard !Task.isCancelled else { return }
            save()
        }
    }

    func save() {
        guard let data = try? JSONEncoder().encode(state) else { return }
        UserDefaults.standard.set(data, forKey: stateKey)
    }

    // MARK: - Private helpers

    /// Keep the copy of activePokemon in allCaughtPokemon in sync.
    private func syncActivePokemonInCollection() {
        if let i = state.allCaughtPokemon.firstIndex(where: { $0.id == state.activePokemon.id }) {
            state.allCaughtPokemon[i] = state.activePokemon
        }
    }

    /// Check if the active pokemon qualifies for a level-based evolution after gaining XP/levels.
    private func checkLevelEvolution() {
        guard state.activePokemon.canEvolveByLevel(),
              let evo = state.activePokemon.species.evolution,
              case .level = evo.condition else { return }
        pendingEvolution = (from: state.activePokemon.species, to: evo.into)
    }
}

// MARK: - Convenience accessors

extension GameStateManager {
    var activePokemon: WalkerPokemon { state.activePokemon }
    var currentRoad: Road            { state.currentRoad }
    var currentWatts: Int            { state.currentWatts }
    var sessionSteps: Int            { state.sessionSteps }
}
