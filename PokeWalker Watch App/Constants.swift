import Foundation

// MARK: - Game rules

enum GameConstants {

  // MARK: Watt costs
  static let radarCost = 10
  static let dowsingCost = 3

  // MARK: Starter
  static let starterWatts = 100
  static let starterHappiness = 100
  static let starterLevel = 5

  // MARK: Watt generation
  /// Steps per Watt earned (before happiness modifier)
  static let stepsPerWatt = 20

  // MARK: Level cap
  static let maxLevel = 100

  // MARK: Happiness range
  static let minHappiness = 0
  static let maxHappiness = 255

  // MARK: Happiness tiers (for watt modifier)
  static let happinessTierHigh: Int = 200  // modifier ×1.25
  static let happinessTierMedHigh: Int = 150  // modifier ×1.10
  static let happinessTierMid: Int = 100  // modifier ×1.00
  static let happinessTierLow: Int = 50  // modifier ×0.90
  // below tierLow → modifier ×0.75

  // MARK: Happiness changes
  /// Lifetime steps between each +1 happiness tick from walking
  static let happinessStepInterval: Int = 1_000
  static let happinessPerBattleWin: Int = 2
  static let happinessPerCatch: Int = 3
  static let happinessBattleLoss: Int = 5  // subtracted on player defeat

  // MARK: Step tier thresholds (encounter pool unlock)
  static let stepTierCommon = 1_000
  static let stepTierRare = 5_000
  static let stepTierLegendary = 10_000

  /// 1-in-N chance of a legendary appearing when threshold and conditions are met
  static let legendaryRollDenominator = 20

  // MARK: Encounter pool weights (non-legendary encounters only)
  static let encounterWeightRare = 3
  static let encounterWeightCommon = 6
  static let encounterWeightVeryCommon = 12

  // MARK: Radar defaults
  static let wildInitialHP = 4

  // MARK: Dowsing
  static let dowsingTufts = 6  // grass tufts in a row
  static let dowsingAttempts = 2  // checks before the session ends
}

// MARK: - Battle rules

enum BattleConstants {

  // MARK: HP
  static let maxHP = 4

  // MARK: Wild action weights (attack / dodge / run)
  static let wildAttackThreshold = 0.40
  static let wildDodgeThreshold = 0.70  // cumulative; above → run

  // MARK: Catch probabilities by HP
  static let catchProbHP1: Double = 0.90
  static let catchProbHP2: Double = 0.65
  static let catchProbHP3: Double = 0.40
  static let catchProbHP4: Double = 0.20  // HP 4 or above

  // MARK: Rarity modifiers for catch probability
  static let catchModifierCommon: Double = 1.0
  static let catchModifierVeryCommon: Double = 1.5
  static let catchModifierRare: Double = 0.5

  // MARK: Catch probability cap
  static let catchProbabilityCap: Double = 0.95

  // MARK: Animation offsets (points; sign = direction toward opponent)
  static let playerAttackOffset: CGFloat = -14
  static let playerDodgeOffset: CGFloat = 14
  static let wildAttackOffset: CGFloat = 12
  static let wildDodgeOffset: CGFloat = -10
  static let wildRunOffset: CGFloat = -14

  // MARK: Animation timing (milliseconds)
  static let animationMoveMs = 120   // easeOut lunge duration
  static let animationReturnMs = 100  // easeIn return duration
  static let animationFlashMs = 220   // hit-sprite visible duration (overlaps return)
}

// MARK: - Sprite & layout

enum SpriteConstants {

  // MARK: Aspect ratio (all Gen-1 Pokéwalker sprites are 64×48 source pixels)
  static let aspectRatio: CGFloat = 64.0 / 48.0  // ≈ 1.333

  // MARK: Fixed sizes used in sub-screens
  //
  // Apple Watch screen widths span ~136 pt (38 mm) to ~205 pt (Ultra 2 49 mm).
  // The values below are chosen to fit the smallest supported face while
  // remaining readable on the largest.
  //
  // NOTE: The main walking screen is already fully responsive (GeometryReader).
  // Future screens that show sprites should prefer computing size proportionally
  // from the available GeometryReader width rather than using these constants.
  // See CLAUDE.md → "Responsive sprite sizing" for the recommended pattern.
  static let standardWidth: CGFloat = 56
  static let standardHeight: CGFloat = 48

  static let smallWidth: CGFloat = 48
  static let smallHeight: CGFloat = 40

  /// Used in team rows where sprites appear in a dense list
  static let tinyWidth: CGFloat = 20
  static let tinyHeight: CGFloat = 18

  /// Inverse aspect ratio (height/width); use to derive height from width without division.
  static let inverseAspectRatio: CGFloat = 48.0 / 64.0  // ≈ 0.75
}
