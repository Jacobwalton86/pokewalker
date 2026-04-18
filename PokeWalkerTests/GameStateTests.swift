import XCTest

// MARK: - GameStateTests
//
// Tests for GameState derived properties:
//   • unlockedRoads reflects totalWatts
//   • canUseRadar / canUseDowsing threshold checks

final class GameStateTests: XCTestCase {

    private var state: GameState { GameState.default }

    // MARK: - unlockedRoads

    func testUnlockedRoadsAtZeroWattsContainsOnlyFreeRoads() {
        var gs = state
        gs.totalWatts = 0
        let unlocked = gs.unlockedRoads
        XCTAssertFalse(unlocked.isEmpty, "At least one road should be free")
        for road in unlocked {
            XCTAssertEqual(road.wattsRequired, 0, "\(road.id.rawValue) should not be unlocked at 0 watts")
        }
    }

    func testUnlockedRoadsGrowsWhenTotalWattsIncreases() {
        var gs = state
        gs.totalWatts = 0
        let countAt0 = gs.unlockedRoads.count
        gs.totalWatts = 500
        let countAt500 = gs.unlockedRoads.count
        XCTAssertGreaterThanOrEqual(countAt500, countAt0, "unlocked road count should not decrease as watts grow")
    }

    func testAllRoadsUnlockedAtMaxWatts() {
        var gs = state
        gs.totalWatts = Road.all.map(\.wattsRequired).max()!
        XCTAssertEqual(gs.unlockedRoads.count, Road.all.count, "all roads should be unlocked at peak watts")
    }

    func testUnlockedRoadsBoundaryIsInclusive() {
        // Find a road with a non-zero cost and verify it unlocks exactly at that threshold
        let paid = Road.all.first { $0.wattsRequired > 0 }!
        var gs = state

        gs.totalWatts = paid.wattsRequired - 1
        XCTAssertFalse(
            gs.unlockedRoads.contains(paid),
            "\(paid.id.rawValue) should be locked one watt below its threshold"
        )

        gs.totalWatts = paid.wattsRequired
        XCTAssertTrue(
            gs.unlockedRoads.contains(paid),
            "\(paid.id.rawValue) should unlock exactly at its watt threshold"
        )
    }

    // MARK: - canUseRadar

    func testCanUseRadarFalseWhenOneBelowCost() {
        var gs = state
        gs.currentWatts = GameConstants.radarCost - 1
        XCTAssertFalse(gs.canUseRadar)
    }

    func testCanUseRadarTrueAtExactCost() {
        var gs = state
        gs.currentWatts = GameConstants.radarCost
        XCTAssertTrue(gs.canUseRadar)
    }

    func testCanUseRadarTrueAboveCost() {
        var gs = state
        gs.currentWatts = GameConstants.radarCost + 100
        XCTAssertTrue(gs.canUseRadar)
    }

    func testCanUseRadarFalseAtZeroWatts() {
        var gs = state
        gs.currentWatts = 0
        XCTAssertFalse(gs.canUseRadar)
    }

    // MARK: - canUseDowsing

    func testCanUseDowsingFalseWhenOneBelowCost() {
        var gs = state
        gs.currentWatts = GameConstants.dowsingCost - 1
        XCTAssertFalse(gs.canUseDowsing)
    }

    func testCanUseDowsingTrueAtExactCost() {
        var gs = state
        gs.currentWatts = GameConstants.dowsingCost
        XCTAssertTrue(gs.canUseDowsing)
    }

    func testCanUseDowsingTrueAboveCost() {
        var gs = state
        gs.currentWatts = GameConstants.dowsingCost + 50
        XCTAssertTrue(gs.canUseDowsing)
    }

    // MARK: - currentRoad

    func testCurrentRoadMatchesCurrentRoadID() {
        let gs = state
        XCTAssertEqual(gs.currentRoad.id, gs.currentRoadID)
    }
}
