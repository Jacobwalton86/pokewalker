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
    /// Wild at HP 0 automatically flees, so catch is only attempted at HP 1–4.
    static func catchProbability(wildHP: Int, rarity: Rarity) -> Double {
        let base: Double
        switch wildHP {
        case 1:  base = BattleConstants.catchProbHP1
        case 2:  base = BattleConstants.catchProbHP2
        case 3:  base = BattleConstants.catchProbHP3
        default: base = BattleConstants.catchProbHP4
        }
        let modifier: Double
        switch rarity {
        case .rare, .legendary: modifier = BattleConstants.catchModifierRare
        case .common:           modifier = BattleConstants.catchModifierCommon
        case .veryCommon:       modifier = BattleConstants.catchModifierVeryCommon
        }
        return min(base * modifier, BattleConstants.catchProbabilityCap)
    }

    /// Roll a wild Pokémon action (attack 40%, dodge 30%, run 30%).
    static func rollWildAction() -> WildAction {
        let roll = Double.random(in: 0..<1)
        switch roll {
        case 0..<BattleConstants.wildAttackThreshold:                              return .attack
        case BattleConstants.wildAttackThreshold..<BattleConstants.wildDodgeThreshold: return .dodge
        default:                                                                    return .run
        }
    }

    /// Resolve a player action against the wild Pokémon's simultaneous response.
    ///
    /// Official Pokéwalker battle table:
    /// - Attack vs Attack:  both take 1 dmg (player crit possible → wild takes 2)
    /// - Attack vs Evade:   wild dodges + counterattacks → player takes 1, wild takes 0
    /// - Attack vs Run:     wild flees but deals 1 dmg to player; player's hit lands (1 or 2 crit)
    /// - Evade  vs Attack:  player counterattacks for 1 dmg, takes none
    /// - Evade  vs Evade:   stare down — nothing happens
    /// - Evade  vs Run:     wild just runs, no damage
    ///
    /// - Returns: updated wild HP, wild's response, optional catch result,
    ///   whether the player scored a critical hit, and whether the player takes damage this turn.
    static func resolvePlayerAction(
        _ action: PlayerAction,
        wildHP: Int,
        rarity: Rarity
    ) -> (newWildHP: Int, wildResponse: WildAction, catchResult: CatchResult?, criticalHit: Bool, playerTakesDamage: Bool) {
        let wildResponse = rollWildAction()

        switch action {
        case .attack:
            let isCrit = Double.random(in: 0..<1) < BattleConstants.criticalHitChance
            switch wildResponse {
            case .attack:
                // Both attack simultaneously — player deals 1 (or 2 crit), wild deals 1 to player
                let damage = isCrit ? 2 : 1
                return (max(0, wildHP - damage), .attack, nil, isCrit, true)
            case .dodge:
                // Wild evades player's attack and counterattacks — player takes 1, wild takes 0
                return (wildHP, .dodge, nil, false, true)
            case .run:
                // Wild tries to run but is blocked by the player's attack.
                // Wild takes a fixed 2 damage; player still takes 1 hit. Wild does NOT flee.
                return (max(0, wildHP - 2), .run, nil, false, true)
            }

        case .dodge:
            switch wildResponse {
            case .attack:
                // Player evades wild attack and counterattacks — player takes 0, wild takes 1
                return (max(0, wildHP - 1), .attack, nil, false, false)
            case .dodge:
                // Both evade — "stare down", nothing happens
                return (wildHP, .dodge, nil, false, false)
            case .run:
                // Wild runs away — no damage to either
                return (wildHP, .run, nil, false, false)
            }

        case .catchPokemon:
            let probability = catchProbability(wildHP: wildHP, rarity: rarity)
            let caught = Double.random(in: 0..<1) < probability
            return (wildHP, wildResponse, caught ? .success : .failure, false, false)
        }
    }

    /// Pick a random encounter from a route's pool, weighted by rarity.
    static func rollEncounter(from encounters: [RoadEncounter]) -> RoadEncounter? {
        guard !encounters.isEmpty else { return nil }
        var weighted: [RoadEncounter] = []
        for enc in encounters {
            let weight: Int
            switch enc.rarity {
            case .legendary:  weight = 1
            case .rare:       weight = 1
            case .common:     weight = 3
            case .veryCommon: weight = 6
            }
            weighted.append(contentsOf: repeatElement(enc, count: weight))
        }
        return weighted.randomElement()
    }
}
