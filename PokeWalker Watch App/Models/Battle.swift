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
  case playerFled
  case caught(WalkerPokemon)
  case failed

  static func == (lhs: BattlePhase, rhs: BattlePhase) -> Bool {
    switch (lhs, rhs) {
    case (.idle, .idle): return true
    case (.fled, .fled): return true
    case (.playerFled, .playerFled): return true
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
    case 1: base = BattleConstants.catchProbHP1
    case 2: base = BattleConstants.catchProbHP2
    case 3: base = BattleConstants.catchProbHP3
    default: base = BattleConstants.catchProbHP4
    }
    let modifier: Double
    switch rarity {
    case .rare, .legendary: modifier = BattleConstants.catchModifierRare
    case .common: modifier = BattleConstants.catchModifierCommon
    case .veryCommon: modifier = BattleConstants.catchModifierVeryCommon
    }
    return min(base * modifier, BattleConstants.catchProbabilityCap)
  }

  /// Roll a wild Pokémon action (attack 40%, dodge 30%, run 30%).
  static func rollWildAction() -> WildAction {
    let roll = Double.random(in: 0..<1)
    switch roll {
    case 0..<BattleConstants.wildAttackThreshold: return .attack
    case BattleConstants.wildAttackThreshold..<BattleConstants.wildDodgeThreshold: return .dodge
    default: return .run
    }
  }

  /// Resolve a player action against the wild Pokémon's simultaneous response.
  ///
  /// Official Pokéwalker battle table:
  /// - Attack vs Attack:  both take 1 dmg
  /// - Attack vs Evade:   wild sidesteps + counterattacks → player takes 1, wild takes 0
  /// - Attack vs Run:     wild blocked mid-flee → wild takes 2 (critical), player takes 1
  /// - Evade  vs Attack:  player sidesteps + counterattacks → wild takes 1, player takes 0
  /// - Evade  vs Evade:   stare down — nothing happens
  /// - Evade  vs Run:     wild flees — no damage
  ///
  /// - Returns: updated wild HP, wild's response, optional catch result,
  ///   whether this was a critical hit, and whether the player takes damage this turn.
  static func resolvePlayerAction(
    _ action: PlayerAction,
    wildHP: Int,
    rarity: Rarity
  ) -> (
    newWildHP: Int, wildResponse: WildAction, catchResult: CatchResult?, criticalHit: Bool,
    playerTakesDamage: Bool
  ) {
    let wildResponse = rollWildAction()

    switch action {
    case .attack:
      switch wildResponse {
      case .attack:
        // Both attack simultaneously — each deals 1 damage
        return (max(0, wildHP - 1), .attack, nil, false, true)
      case .dodge:
        // Wild sidesteps the attack and counterattacks — player takes 1, wild takes 0
        return (wildHP, .dodge, nil, false, true)
      case .run:
        // Wild blocked mid-flee — critical hit, wild takes 2; player still takes 1
        return (max(0, wildHP - 2), .run, nil, true, true)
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

  /// Resolve a full encounter for the given road and session state.
  ///
  /// Flow:
  /// 1. Build the step-tier pool via `availableEncounters` (may include legendaries at 10k+ steps).
  /// 2. Legendary gate: if any uncaught legendary is in the pool and `legendaryRoll()` returns
  ///    true, pick uniformly among them — probability is fixed regardless of normal pool size.
  /// 3. Otherwise, pick from the non-legendary pool via weighted draw.
  ///
  /// `legendaryRoll` defaults to the real 1-in-`legendaryRollDenominator` roll; tests can
  /// inject `{ true }` or `{ false }` to exercise both branches deterministically.
  static func resolveEncounter(
    for road: Road,
    sessionSteps: Int,
    caughtLegendaries: Set<String>,
    legendaryRoll: () -> Bool = {
      Int.random(in: 0..<GameConstants.legendaryRollDenominator) == 0
    }
  ) -> RoadEncounter? {
    let pool = road.availableEncounters(sessionSteps: sessionSteps)
    let normalPool = pool.filter { $0.rarity != .legendary }
    let eligibleLegendaries = pool.filter {
      $0.rarity == .legendary && !caughtLegendaries.contains($0.species.rawValue)
    }

    if !eligibleLegendaries.isEmpty && legendaryRoll() {
      return eligibleLegendaries.randomElement()
    }
    return rollEncounter(from: normalPool)
  }

  private static func rollEncounter(from encounters: [RoadEncounter]) -> RoadEncounter? {
    guard !encounters.isEmpty else { return nil }
    var weighted: [RoadEncounter] = []
    for enc in encounters {
      let weight: Int
      switch enc.rarity {
      case .legendary, .rare: weight = GameConstants.encounterWeightRare
      case .common: weight = GameConstants.encounterWeightCommon
      case .veryCommon: weight = GameConstants.encounterWeightVeryCommon
      }
      weighted.append(contentsOf: repeatElement(enc, count: weight))
    }
    return weighted.randomElement()
  }
}
