import XCTest

// MARK: - BattleEngineTests
//
// Tests for BattleEngine pure functions.
// rollWildAction() and resolvePlayerAction() use Double.random internally and
// cannot be tested deterministically without a seam — only catchProbability,
// which is fully deterministic, is covered here.

final class BattleEngineTests: XCTestCase {

    // MARK: - catchProbability: HP scaling

    func testCatchProbabilityDecreasesAsHPIncreases() {
        let rarities: [Rarity] = [.veryCommon, .common, .rare, .legendary]
        for rarity in rarities {
            let p1 = BattleEngine.catchProbability(wildHP: 1, rarity: rarity)
            let p2 = BattleEngine.catchProbability(wildHP: 2, rarity: rarity)
            let p3 = BattleEngine.catchProbability(wildHP: 3, rarity: rarity)
            let p4 = BattleEngine.catchProbability(wildHP: 4, rarity: rarity)
            XCTAssertGreaterThanOrEqual(p1, p2, "\(rarity): HP1 should be ≥ HP2")
            XCTAssertGreaterThanOrEqual(p2, p3, "\(rarity): HP2 should be ≥ HP3")
            XCTAssertGreaterThanOrEqual(p3, p4, "\(rarity): HP3 should be ≥ HP4")
        }
    }

    // MARK: - catchProbability: rarity modifier ordering

    func testCatchProbabilityVeryCommonHigherThanCommon() {
        for hp in 1...4 {
            let veryCommon = BattleEngine.catchProbability(wildHP: hp, rarity: .veryCommon)
            let common     = BattleEngine.catchProbability(wildHP: hp, rarity: .common)
            XCTAssertGreaterThan(veryCommon, common, "veryCommon should beat common at HP \(hp)")
        }
    }

    func testCatchProbabilityRareLowerThanCommon() {
        for hp in 1...4 {
            let common = BattleEngine.catchProbability(wildHP: hp, rarity: .common)
            let rare   = BattleEngine.catchProbability(wildHP: hp, rarity: .rare)
            XCTAssertLessThan(rare, common, "rare should be below common at HP \(hp)")
        }
    }

    func testCatchProbabilityLegendarySameAsRare() {
        // legendary and rare share the same catch modifier
        for hp in 1...4 {
            XCTAssertEqual(
                BattleEngine.catchProbability(wildHP: hp, rarity: .legendary),
                BattleEngine.catchProbability(wildHP: hp, rarity: .rare),
                accuracy: 0.0001,
                "legendary and rare should have the same probability at HP \(hp)"
            )
        }
    }

    // MARK: - catchProbability: exact values

    func testCatchProbabilityHP1Common() {
        // 0.90 × 1.0 = 0.90
        XCTAssertEqual(
            BattleEngine.catchProbability(wildHP: 1, rarity: .common),
            0.90, accuracy: 0.0001
        )
    }

    func testCatchProbabilityHP2Common() {
        // 0.65 × 1.0 = 0.65
        XCTAssertEqual(
            BattleEngine.catchProbability(wildHP: 2, rarity: .common),
            0.65, accuracy: 0.0001
        )
    }

    func testCatchProbabilityHP3Common() {
        // 0.40 × 1.0 = 0.40
        XCTAssertEqual(
            BattleEngine.catchProbability(wildHP: 3, rarity: .common),
            0.40, accuracy: 0.0001
        )
    }

    func testCatchProbabilityHP4Common() {
        // 0.20 × 1.0 = 0.20
        XCTAssertEqual(
            BattleEngine.catchProbability(wildHP: 4, rarity: .common),
            0.20, accuracy: 0.0001
        )
    }

    func testCatchProbabilityHP1Rare() {
        // 0.90 × 0.5 = 0.45
        XCTAssertEqual(
            BattleEngine.catchProbability(wildHP: 1, rarity: .rare),
            0.45, accuracy: 0.0001
        )
    }

    // MARK: - catchProbability: cap is applied

    func testCatchProbabilityCapAppliedForVeryCommonHP1() {
        // 0.90 × 1.5 = 1.35 → capped at 0.95
        let prob = BattleEngine.catchProbability(wildHP: 1, rarity: .veryCommon)
        XCTAssertEqual(prob, BattleConstants.catchProbabilityCap, accuracy: 0.0001)
    }

    func testCatchProbabilityNeverExceedsCap() {
        for hp in 1...4 {
            for rarity in Rarity.allCases {
                let prob = BattleEngine.catchProbability(wildHP: hp, rarity: rarity)
                XCTAssertLessThanOrEqual(
                    prob,
                    BattleConstants.catchProbabilityCap,
                    "probability \(prob) exceeds cap at HP \(hp), rarity \(rarity)"
                )
            }
        }
    }

    // MARK: - catchProbability: result is a valid probability

    func testCatchProbabilityIsNonNegative() {
        for hp in 1...4 {
            for rarity in Rarity.allCases {
                XCTAssertGreaterThanOrEqual(
                    BattleEngine.catchProbability(wildHP: hp, rarity: rarity),
                    0.0,
                    "negative probability at HP \(hp), rarity \(rarity)"
                )
            }
        }
    }
}
