import Foundation
import WatchKit
import Combine

final class GameStateManager: ObservableObject {

    @Published var state: GameState {
        didSet { scheduleSave() }
    }

    private let stateKey = "gameState_v1"
    private var saveWorkItem: DispatchWorkItem?

    // MARK: - Init

    init() {
        if let data = UserDefaults.standard.data(forKey: "gameState_v1"),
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
            resetSession(to: todayStart)
        }
    }

    private func resetSession(to date: Date) {
        state.sessionSteps = 0
        state.sessionWatts = 0
        state.sessionCatches = 0
        state.sessionDowsingUses = 0
        state.capturedThisSession = []
        state.bag = []
        state.lastSessionDate = date
    }

    // MARK: - Pedometer integration

    /// Called whenever PedometerManager publishes a new step count.
    /// Uses the cumulative total from session start — idempotent, no drift.
    func applyPedometerUpdate(steps: Int) {
        checkAndResetSessionIfNeeded()
        guard steps != state.sessionSteps else { return }

        let addedSteps = max(0, steps - state.sessionSteps)
        let newSessionWatts = Int(Double(steps / 20) * state.activePokemon.wattModifier)
        let addedWatts = max(0, newSessionWatts - state.sessionWatts)

        state.sessionSteps = steps
        state.sessionWatts = newSessionWatts
        state.lifetimeSteps += addedSteps
        state.totalWatts += addedWatts

        // EXP: 1 per step, capped to +1 level per session
        if addedSteps > 0 {
            state.activePokemon.applyExp(addedSteps)
        }
    }

    // MARK: - Mutations

    func spendWatts(_ amount: Int) {
        state.sessionWatts = max(0, state.sessionWatts - amount)
    }

    func recordCatch(_ pokemon: WalkerPokemon) {
        state.capturedThisSession.append(pokemon)
        state.sessionCatches += 1
        WKInterfaceDevice.current().play(.success)
    }

    func replaceTeamMember(at index: Int, with pokemon: WalkerPokemon) {
        guard index < state.capturedThisSession.count else { return }
        state.capturedThisSession[index] = pokemon
        WKInterfaceDevice.current().play(.success)
    }

    func recordDowsingUse() {
        state.sessionDowsingUses += 1
        spendWatts(3)
    }

    func addItemToBag(_ item: Item) {
        guard state.bag.count < 3 else { return }
        state.bag.append(item)
    }

    func setRoute(_ route: Route) {
        guard state.unlockedRoutes.contains(route) else { return }
        state.currentRouteID = route.id
    }

    func setActivePokemon(_ pokemon: WalkerPokemon) {
        state.activePokemon = pokemon
    }

    func completeStarterSelection(species: PokemonSpecies) {
        state.activePokemon = WalkerPokemon(species: species, level: 5, happiness: 100)
        state.hasChosenStarter = true
    }

    func resetForNewStarter() {
        state.hasChosenStarter = false
    }

    func increaseHappiness(by amount: Int = 1) {
        state.activePokemon.happiness = min(255, state.activePokemon.happiness + amount)
    }

    // MARK: - Persistence

    private func scheduleSave() {
        saveWorkItem?.cancel()
        let item = DispatchWorkItem { [weak self] in self?.save() }
        saveWorkItem = item
        DispatchQueue.main.asyncAfter(deadline: .now() + 2, execute: item)
    }

    func save() {
        guard let data = try? JSONEncoder().encode(state) else { return }
        UserDefaults.standard.set(data, forKey: stateKey)
    }
}

// MARK: - Convenience accessors

extension GameStateManager {
    var activePokemon: WalkerPokemon { state.activePokemon }
    var currentRoute: Route          { state.currentRoute }
    var sessionWatts: Int            { state.sessionWatts }
    var sessionSteps: Int            { state.sessionSteps }
}
