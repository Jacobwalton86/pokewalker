import Foundation

// MARK: - Enumerations

enum PlayerAction {
    case attack, dodge, catchPokemon
}

enum WildAction {
    case attack, dodge, run
}

enum CatchResult {
    case success, failure
}

enum BattlePhase: Equatable {
    case idle
    case encounterStarted(wildPokemon: WalkerPokemon)
    case playerTurn(wildHP: Int)
    case wildTurn(wildAction: WildAction, wildHP: Int)
    case catchAttempt(result: CatchResult, wildPokemon: WalkerPokemon)
    case fled
    case caught(WalkerPokemon)
    case failed

    static func == (lhs: BattlePhase, rhs: BattlePhase) -> Bool {
        switch (lhs, rhs) {
        case (.idle, .idle): return true
        case (.fled, .fled): return true
        case (.failed, .failed): return true
        case (.playerTurn(let a), .playerTurn(let b)): return a == b
        default: return false
        }
    }
}

// MARK: - Pure Battle Logic

struct BattleEngine {

    /// Catch probability for a given HP bar count and rarity.
    static func catchProbability(wildHP: Int, rarity: Rarity) -> Double {
        let base: Double
        switch wildHP {
        case 1:    base = 0.85
        case 2:    base = 0.50
        case 3:    base = 0.20
        default:   base = 0.05   // 4 or above
        }
        let modifier: Double
        switch rarity {
        case .rare:       modifier = 0.5
        case .common:     modifier = 1.0
        case .veryCommon: modifier = 1.5
        }
        return min(base * modifier, 0.95)
    }

    /// Roll a wild Pokémon action (attack 40%, dodge 30%, run 30%).
    static func rollWildAction() -> WildAction {
        let roll = Double.random(in: 0..<1)
        switch roll {
        case 0..<0.40: return .attack
        case 0.40..<0.70: return .dodge
        default:          return .run
        }
    }

    /// Resolve a player action.
    /// - Returns: updated wild HP, the wild's response action, and whether the player's
    ///   attack was negated (wild dodged).
    static func resolvePlayerAction(
        _ action: PlayerAction,
        wildHP: Int,
        rarity: Rarity
    ) -> (newWildHP: Int, wildResponse: WildAction, catchResult: CatchResult?) {
        let wildResponse = rollWildAction()

        switch action {
        case .attack:
            // Wild dodge negates the attack
            let hpReduction = (wildResponse == .dodge) ? 0 : 1
            return (max(0, wildHP - hpReduction), wildResponse, nil)

        case .dodge:
            // Player dodges; wild attacks but effect is negated this turn
            return (wildHP, wildResponse, nil)

        case .catchPokemon:
            let probability = catchProbability(wildHP: wildHP, rarity: rarity)
            let caught = Double.random(in: 0..<1) < probability
            return (wildHP, wildResponse, caught ? .success : .failure)
        }
    }

    /// Pick a random encounter from a route's pool, weighted by rarity.
    static func rollEncounter(from encounters: [RouteEncounter]) -> RouteEncounter? {
        guard !encounters.isEmpty else { return nil }
        var weighted: [RouteEncounter] = []
        for enc in encounters {
            let weight: Int
            switch enc.rarity {
            case .rare:       weight = 1
            case .common:     weight = 3
            case .veryCommon: weight = 6
            }
            weighted.append(contentsOf: repeatElement(enc, count: weight))
        }
        return weighted.randomElement()
    }
}
