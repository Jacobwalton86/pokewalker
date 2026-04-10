import Foundation
import WatchKit
import Combine

// MARK: - Item use result

enum UseItemResult {
    case xpGranted(Int)
    case leveledUp
    case evolved(PokemonSpecies)
    case eeveeChoice([PokemonSpecies])   // caller must present choice UI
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
    }

    // MARK: - Pedometer integration

    /// Called whenever PedometerManager publishes a new step count.
    /// Cumulative from session start — idempotent.
    func applyPedometerUpdate(steps: Int) {
        checkAndResetSessionIfNeeded()
        guard steps > state.sessionSteps else { return }

        let addedSteps = steps - state.sessionSteps
        // Reject implausibly large deltas — CMPedometer can return a corrupted cumulative
        // count after a workout session on watchOS. Legitimate values are bounded by a
        // full day's steps for a very active user; corrupted values are in the millions.
        guard addedSteps < 100_000 else { return }
        let totalStepsForWatts = state.lifetimeSteps + addedSteps
        let newTotalWatts = Int(Double(totalStepsForWatts / GameConstants.stepsPerWatt) * state.activePokemon.wattModifier)
        let addedWatts = max(0, newTotalWatts - state.totalWatts)

        state.sessionSteps = steps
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
            if options.isEmpty { return .notApplicable }
            if state.activePokemon.species == .eevee && options.count > 1 {
                // Do NOT consume yet — caller will call evolveActivePokemon after choice
                return .eeveeChoice(options)
            }
            state.bag.remove(at: index)
            evolveActivePokemon(into: options[0])
            return .evolved(options[0])

        case .linkCable:
            let options = state.activePokemon.possibleEvolutionsWithItem(item)
            if options.isEmpty { return .notApplicable }
            state.bag.remove(at: index)
            evolveActivePokemon(into: options[0])
            return .evolved(options[0])

        case .collectible:
            return .notApplicable
        }
    }

    /// Called after Eevee stone choice is made. Consumes the stone and evolves.
    func useEvolutionStoneOnEevee(_ stone: Item, into species: PokemonSpecies) {
        if let index = state.bag.firstIndex(of: stone) {
            state.bag.remove(at: index)
        }
        evolveActivePokemon(into: species)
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
        state.activePokemon.happiness = min(GameConstants.maxHappiness, state.activePokemon.happiness + amount)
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
