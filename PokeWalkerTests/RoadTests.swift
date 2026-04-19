import XCTest

// MARK: - RoadTests
//
// Tests for Road.availableEncounters(sessionSteps:) step-tier filtering
// and RoadItemDrop.roll edge cases.

final class RoadTests: XCTestCase {

  // MARK: - Helpers

  /// A road guaranteed to have encounters at all non-legendary rarities.
  /// Victory Road is the most populated road in the game.
  private var road: Road { Road.all.last! }

  // MARK: - availableEncounters: step-tier filtering

  func testAt0StepsOnlyVeryCommonEncountersReturned() {
    let result = road.availableEncounters(sessionSteps: 0)
    let nonVeryCommon = result.filter { $0.rarity != .veryCommon }
    XCTAssertTrue(
      nonVeryCommon.isEmpty,
      "Expected only .veryCommon at 0 steps, got \(nonVeryCommon.map(\.rarity))")
  }

  func testAt999StepsOnlyVeryCommonEncountersReturned() {
    // 999 is one below the common threshold — veryCommon only
    let result = road.availableEncounters(sessionSteps: GameConstants.stepTierCommon - 1)
    let nonVeryCommon = result.filter { $0.rarity != .veryCommon }
    XCTAssertTrue(nonVeryCommon.isEmpty, "Expected only .veryCommon just below common threshold")
  }

  func testAt1000StepsRareEncountersExcluded() {
    // At common threshold: veryCommon + common allowed, rare/legendary excluded
    let result = road.availableEncounters(sessionSteps: GameConstants.stepTierCommon)
    let tooRare = result.filter { $0.rarity == .rare || $0.rarity == .legendary }
    XCTAssertTrue(tooRare.isEmpty, "rare and legendary must be absent at exactly stepTierCommon")
  }

  func testAt4999StepsRareEncountersExcluded() {
    // 4999 is one below the rare threshold — still no rare or legendary
    let result = road.availableEncounters(sessionSteps: GameConstants.stepTierRare - 1)
    let tooRare = result.filter { $0.rarity == .rare || $0.rarity == .legendary }
    XCTAssertTrue(tooRare.isEmpty, "rare and legendary must be absent just below stepTierRare")
  }

  func testAt5000StepsLegendaryEncountersExcluded() {
    // Rare threshold to legendary threshold: veryCommon + common + rare, still no legendary
    let result = road.availableEncounters(sessionSteps: GameConstants.stepTierRare)
    let legendary = result.filter { $0.rarity == .legendary }
    XCTAssertTrue(legendary.isEmpty, "legendary must be absent below legendaryStepThreshold")
  }

  func testJustBelowLegendaryThresholdExcludesLegendary() {
    let result = road.availableEncounters(sessionSteps: GameConstants.legendaryStepThreshold - 1)
    let legendary = result.filter { $0.rarity == .legendary }
    XCTAssertTrue(legendary.isEmpty, "legendary must be absent just below legendaryStepThreshold")
  }

  func testAtLegendaryThresholdIncludesLegendary() {
    // Victory Road has Mewtwo — it must appear in the pool at 10k+ steps
    let result = road.availableEncounters(sessionSteps: GameConstants.legendaryStepThreshold)
    let legendary = result.filter { $0.rarity == .legendary }
    XCTAssertFalse(legendary.isEmpty, "legendary must be present at legendaryStepThreshold")
  }

  func testAboveLegendaryThresholdIncludesAllRarities() {
    let result = road.availableEncounters(sessionSteps: GameConstants.legendaryStepThreshold)
    let rarities = Set(result.map(\.rarity))
    XCTAssertTrue(
      rarities.contains(.veryCommon), "veryCommon must be present above legendary threshold")
    XCTAssertTrue(rarities.contains(.common), "common must be present above legendary threshold")
    XCTAssertTrue(rarities.contains(.rare), "rare must be present above legendary threshold")
    XCTAssertTrue(
      rarities.contains(.legendary), "legendary must be present above legendary threshold")
  }

  func testPoolGrowsOrStaysEqualAsStepsIncrease() {
    let tier0 = road.availableEncounters(sessionSteps: 0)
    let tier1000 = road.availableEncounters(sessionSteps: GameConstants.stepTierCommon)
    let tier5000 = road.availableEncounters(sessionSteps: GameConstants.stepTierRare)
    XCTAssertLessThanOrEqual(
      tier0.count, tier1000.count, "pool should not shrink at step tier 1000")
    XCTAssertLessThanOrEqual(
      tier1000.count, tier5000.count, "pool should not shrink at step tier 5000")
  }

  // MARK: - availableEncounters: all roads have non-empty pools

  func testEveryRoadHasAtLeastOneEncounter() {
    for road in Road.all {
      XCTAssertFalse(
        road.encounters.isEmpty,
        "\(road.id.rawValue) has no encounters at all"
      )
    }
  }

  // MARK: - Road.all completeness

  func testRoadAllContainsAnEntryForEveryRoadID() {
    let definedIDs = Set(Road.all.map(\.id))
    for id in RoadID.allCases {
      XCTAssertTrue(definedIDs.contains(id), "Road.all missing entry for RoadID.\(id.rawValue)")
    }
  }

  func testRoadIDsAreUnique() {
    let ids = Road.all.map(\.id)
    let unique = Set(ids)
    XCTAssertEqual(ids.count, unique.count, "Road.all contains duplicate RoadIDs")
  }

  func testWattsRequiredIsNonDecreasing() {
    // Roads are ordered from easiest to hardest — watts costs must be non-decreasing
    let costs = Road.all.map(\.wattsRequired)
    for i in 1..<costs.count {
      XCTAssertGreaterThanOrEqual(
        costs[i], costs[i - 1],
        "Road at index \(i) has lower wattsRequired (\(costs[i])) than its predecessor (\(costs[i - 1]))"
      )
    }
  }

  // MARK: - RoadItemDrop.roll

  func testRollReturnsNilForEmptyPool() {
    XCTAssertNil(RoadItemDrop.roll(from: []))
  }

  func testRollAlwaysReturnsItemFromSingleEntryPool() {
    let pool = [RoadItemDrop(item: .xcandyS, weight: 1)]
    for _ in 0..<20 {
      XCTAssertEqual(RoadItemDrop.roll(from: pool), .xcandyS)
    }
  }

  func testRollNeverReturnsNilForNonEmptyPool() {
    // Run enough times that a nil return would be extremely unlikely to slip through
    for road in Road.all {
      for _ in 0..<10 {
        XCTAssertNotNil(
          RoadItemDrop.roll(from: road.itemPool),
          "\(road.id.rawValue) item pool roll returned nil unexpectedly"
        )
      }
    }
  }

  func testRollOnlyReturnsItemsFromThePool() {
    let pool: [RoadItemDrop] = [
      .init(item: .xcandyS, weight: 5),
      .init(item: .xcandyM, weight: 3),
    ]
    let allowed: Set<Item> = [.xcandyS, .xcandyM]
    for _ in 0..<50 {
      if let item = RoadItemDrop.roll(from: pool) {
        XCTAssertTrue(allowed.contains(item), "roll returned \(item) which is not in the pool")
      }
    }
  }
}

// RoadID must conform to CaseIterable to drive testRoadAllContainsAnEntryForEveryRoadID.
extension RoadID: CaseIterable {
  public static var allCases: [RoadID] {
    [
      .viridianForest, .route1, .ceruleanCape, .mtMoon,
      .lavenderTower, .vermilionDocks, .safariZone, .victoryRoad,
    ]
  }
}
