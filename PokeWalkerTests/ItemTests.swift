import XCTest

// MARK: - ItemTests
//
// Validates Item.all catalog completeness and correctness.
// All assertions go through the public API (displayName, effectDescription, effect, spriteName).

final class ItemTests: XCTestCase {

    // MARK: - Catalog completeness

    func testAllItemsHaveNonEmptyDisplayName() {
        for item in Item.all {
            XCTAssertFalse(item.displayName.isEmpty, "\(item.rawValue) has an empty displayName")
        }
    }

    func testAllItemsHaveNonEmptyEffectDescription() {
        for item in Item.all {
            XCTAssertFalse(item.effectDescription.isEmpty, "\(item.rawValue) has an empty effectDescription")
        }
    }

    func testAllItemsHaveNonEmptySpriteName() {
        for item in Item.all {
            XCTAssertFalse(item.spriteName.isEmpty, "\(item.rawValue) has an empty spriteName")
        }
    }

    func testAllItemsHaveUniqueRawValues() {
        let rawValues = Item.all.map(\.rawValue)
        XCTAssertEqual(rawValues.count, Set(rawValues).count, "Duplicate rawValues in Item.all")
    }

    func testCatalogContainsAllItems() {
        for item in Item.all {
            XCTAssertNotNil(Item.catalog[item.rawValue], "Item.catalog missing entry for \(item.rawValue)")
        }
        XCTAssertEqual(Item.catalog.count, Item.all.count, "Item.catalog count differs from Item.all count")
    }

    // MARK: - Sprite naming convention

    func testSpriteNamesFollowItemsPrefix() {
        for item in Item.all {
            XCTAssertTrue(
                item.spriteName.hasPrefix("Items/"),
                "\(item.rawValue) spriteName '\(item.spriteName)' does not start with 'Items/'"
            )
        }
    }

    // MARK: - XP items

    func testXCandySGrantsCorrectXP() {
        XCTAssertEqual(Item.xcandyS.effect, .grantXP(100))
    }

    func testXCandyMGrantsCorrectXP() {
        XCTAssertEqual(Item.xcandyM.effect, .grantXP(500))
    }

    func testXCandyLGrantsCorrectXP() {
        XCTAssertEqual(Item.xcandyL.effect, .grantXP(2000))
    }

    func testRareCandyEffectIsLevelUp() {
        XCTAssertEqual(Item.rareCandy.effect, .levelUp)
    }

    // MARK: - Evolution stones

    func testAllStonesHaveEvolutionStoneEffect() {
        let stones: [Item] = [.firestone, .waterstone, .thunderstone, .leafstone, .moonstone]
        for stone in stones {
            XCTAssertEqual(stone.effect, .evolutionStone, "\(stone.rawValue) should be .evolutionStone")
        }
    }

    // MARK: - Link Cable

    func testLinkCableEffectIsLinkCable() {
        XCTAssertEqual(Item.linkCable.effect, .linkCable)
    }

    // MARK: - Happiness items

    func testNuggetGrantsCorrectHappiness() {
        XCTAssertEqual(Item.nugget.effect, .increaseHappiness(20))
    }

    func testStardustGrantsCorrectHappiness() {
        XCTAssertEqual(Item.stardust.effect, .increaseHappiness(10))
    }

    func testBigPearlGrantsCorrectHappiness() {
        XCTAssertEqual(Item.bigPearl.effect, .increaseHappiness(15))
    }

    func testTinymushroomGrantsCorrectHappiness() {
        XCTAssertEqual(Item.tinymushroom.effect, .increaseHappiness(5))
    }

    // MARK: - Codable round-trip

    func testItemCodableRoundTrip() throws {
        for item in Item.all {
            let encoded = try JSONEncoder().encode(item)
            let decoded = try JSONDecoder().decode(Item.self, from: encoded)
            XCTAssertEqual(decoded, item, "\(item.rawValue) failed Codable round-trip")
        }
    }

    func testUnknownRawValueThrowsOnDecode() {
        let data = try! JSONEncoder().encode("not_a_real_item")
        XCTAssertThrowsError(try JSONDecoder().decode(Item.self, from: data))
    }

    // MARK: - Road drop coverage

    func testEveryRoadHasAtLeastOneItemDrop() {
        for road in Road.all {
            XCTAssertFalse(road.itemPool.isEmpty, "\(road.id.rawValue) has no items in its loot pool")
        }
    }

    func testEveryRoadItemPoolHasPositiveTotalWeight() {
        for road in Road.all {
            let total = road.itemPool.reduce(0) { $0 + $1.weight }
            XCTAssertGreaterThan(total, 0, "\(road.id.rawValue) item pool has zero total weight")
        }
    }

    func testAllRoadDropWeightsArePositive() {
        for item in Item.all {
            for (road, weight) in item.roadDrops {
                XCTAssertGreaterThan(weight, 0,
                    "\(item.rawValue) has non-positive weight (\(weight)) on \(road.rawValue)")
            }
        }
    }

    func testXCandySAppearsInEarlyRoads() {
        let pool = Road.all.first { $0.id == .viridianForest }!.itemPool
        XCTAssertTrue(pool.contains { $0.item == .xcandyS }, "viridianForest should drop xcandyS")
    }

    func testRareCandyOnlyAppearsOnVictoryRoad() {
        for road in Road.all {
            let drops = road.itemPool.filter { $0.item == .rareCandy }
            if road.id == .victoryRoad {
                XCTAssertFalse(drops.isEmpty, "victoryRoad should drop rareCandy")
            } else {
                XCTAssertTrue(drops.isEmpty, "\(road.id.rawValue) should not drop rareCandy")
            }
        }
    }

    func testLinkCableOnlyAppearsOnVictoryRoad() {
        for road in Road.all {
            let drops = road.itemPool.filter { $0.item == .linkCable }
            if road.id == .victoryRoad {
                XCTAssertFalse(drops.isEmpty, "victoryRoad should drop linkCable")
            } else {
                XCTAssertTrue(drops.isEmpty, "\(road.id.rawValue) should not drop linkCable")
            }
        }
    }
}
