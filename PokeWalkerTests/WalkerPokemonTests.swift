import XCTest

// MARK: - WalkerPokemonTests
//
// Tests for WalkerPokemon logic: EXP / level-up mechanics, happiness-based
// watt modifier tiers, and evolution helpers.

final class WalkerPokemonTests: XCTestCase {

    private var bulbasaur: WalkerPokemon {
        WalkerPokemon(species: Pokedex.all["bulbasaur"]!)
    }

    private var eevee: WalkerPokemon {
        WalkerPokemon(species: Pokedex.all["eevee"]!)
    }

    private var pikachu: WalkerPokemon {
        WalkerPokemon(species: Pokedex.all["pikachu"]!)
    }

    // MARK: - EXP formula

    func testExpForLevel1IsZero() {
        XCTAssertEqual(PokemonSpecies.expForLevel(1), 0)
    }

    func testExpForLevelIsMonotonicallyIncreasing() {
        for level in 1..<GameConstants.maxLevel {
            XCTAssertLessThan(
                PokemonSpecies.expForLevel(level),
                PokemonSpecies.expForLevel(level + 1),
                "expForLevel is not increasing at level \(level)"
            )
        }
    }

    func testExpForLevelFollowsMediumFastFormula() {
        // Medium Fast: n³
        XCTAssertEqual(PokemonSpecies.expForLevel(10),  1_000)
        XCTAssertEqual(PokemonSpecies.expForLevel(50), 125_000)
        XCTAssertEqual(PokemonSpecies.expForLevel(100), 1_000_000)
    }

    // MARK: - applyExp / level-up

    func testApplyExpGrantsXPWithoutLevelUp() {
        var mon = bulbasaur  // starts at level 5
        let before = mon.exp
        let levelled = mon.applyExp(10)
        XCTAssertFalse(levelled)
        XCTAssertEqual(mon.exp, before + 10)
        XCTAssertEqual(mon.level, 5)
    }

    func testApplyExpTriggersLevelUp() {
        var mon = bulbasaur  // starts at level 5
        mon.exp = PokemonSpecies.expForLevel(6) - 1
        let levelled = mon.applyExp(1)
        XCTAssertTrue(levelled)
        XCTAssertEqual(mon.level, 6)
    }

    func testApplyExpCarriesOverflowXPIntoNewLevel() {
        var mon = bulbasaur
        let targetExp = PokemonSpecies.expForLevel(6) + 50  // 50 XP into level 6
        mon.applyExp(targetExp - mon.exp)
        XCTAssertEqual(mon.level, 6)
        XCTAssertEqual(mon.exp, targetExp)
    }

    func testApplyExpHandlesMultipleLevelUpsAtOnce() {
        var mon = bulbasaur  // level 5
        // Give enough XP to jump to level 10
        let target = PokemonSpecies.expForLevel(10)
        mon.applyExp(target - mon.exp)
        XCTAssertEqual(mon.level, 10)
    }

    func testApplyExpDoesNotExceedMaxLevel() {
        var mon = WalkerPokemon(species: Pokedex.all["bulbasaur"]!, level: GameConstants.maxLevel)
        mon.applyExp(999_999)
        XCTAssertEqual(mon.level, GameConstants.maxLevel)
    }

    func testLevelProgressIsZeroAtLevelStart() {
        var mon = bulbasaur
        mon.exp = PokemonSpecies.expForLevel(mon.level)
        XCTAssertEqual(mon.levelProgress, 0.0, accuracy: 0.001)
    }

    func testLevelProgressIsOneAtNextLevelThreshold() {
        var mon = bulbasaur
        mon.exp = PokemonSpecies.expForLevel(mon.level + 1) - 1
        XCTAssertLessThan(mon.levelProgress, 1.0)
        XCTAssertGreaterThan(mon.levelProgress, 0.9)
    }

    // MARK: - Watt modifier tiers

    func testWattModifierHighHappiness() {
        var mon = bulbasaur
        mon.happiness = GameConstants.happinessTierHigh  // 200
        XCTAssertEqual(mon.wattModifier, 1.25, accuracy: 0.001)
    }

    func testWattModifierMedHighHappiness() {
        var mon = bulbasaur
        mon.happiness = GameConstants.happinessTierMedHigh  // 150
        XCTAssertEqual(mon.wattModifier, 1.10, accuracy: 0.001)
    }

    func testWattModifierMidHappiness() {
        var mon = bulbasaur
        mon.happiness = GameConstants.happinessTierMid  // 100
        XCTAssertEqual(mon.wattModifier, 1.00, accuracy: 0.001)
    }

    func testWattModifierLowHappiness() {
        var mon = bulbasaur
        mon.happiness = GameConstants.happinessTierLow  // 50
        XCTAssertEqual(mon.wattModifier, 0.90, accuracy: 0.001)
    }

    func testWattModifierBelowLowHappiness() {
        var mon = bulbasaur
        mon.happiness = GameConstants.happinessTierLow - 1  // 49
        XCTAssertEqual(mon.wattModifier, 0.75, accuracy: 0.001)
    }

    func testWattModifierAtZeroHappiness() {
        var mon = bulbasaur
        mon.happiness = 0
        XCTAssertEqual(mon.wattModifier, 0.75, accuracy: 0.001)
    }

    // MARK: - canEvolveByLevel

    func testCanEvolveByLevelReturnsFalseBeforeThreshold() {
        var mon = bulbasaur  // evolves at 16; starts at level 5
        mon.level = 15
        XCTAssertFalse(mon.canEvolveByLevel())
    }

    func testCanEvolveByLevelReturnsTrueAtThreshold() {
        var mon = bulbasaur
        mon.level = 16  // bulbasaur → ivysaur at level 16
        XCTAssertTrue(mon.canEvolveByLevel())
    }

    func testCanEvolveByLevelReturnsFalseForItemEvolution() {
        // pikachu evolves via Thunder Stone, not by level
        var mon = pikachu
        mon.level = 99
        XCTAssertFalse(mon.canEvolveByLevel())
    }

    func testCanEvolveByLevelReturnsFalseForFinalForm() {
        // venusaur has no evolution
        let venusaur = WalkerPokemon(species: Pokedex.all["venusaur"]!, level: 99)
        XCTAssertFalse(venusaur.canEvolveByLevel())
    }

    // MARK: - possibleEvolutionsWithItem

    func testSingleStoneEvolutionReturnsOneTarget() {
        let targets = pikachu.possibleEvolutionsWithItem(.thunderstone)
        XCTAssertEqual(targets.count, 1)
        XCTAssertEqual(targets.first?.rawValue, "raichu")
    }

    func testWrongStoneReturnsEmpty() {
        let targets = pikachu.possibleEvolutionsWithItem(.firestone)
        XCTAssertTrue(targets.isEmpty)
    }

    func testBranchEvolutionReturnsAllOptions() {
        // Eevee can evolve into Vaporeon, Jolteon, or Flareon
        let water   = eevee.possibleEvolutionsWithItem(.waterstone).map(\.rawValue)
        let thunder = eevee.possibleEvolutionsWithItem(.thunderstone).map(\.rawValue)
        let fire    = eevee.possibleEvolutionsWithItem(.firestone).map(\.rawValue)

        XCTAssertEqual(water,   ["vaporeon"])
        XCTAssertEqual(thunder, ["jolteon"])
        XCTAssertEqual(fire,    ["flareon"])
    }

    func testLinkCableEvolutionReturnsTarget() {
        let kadabra = WalkerPokemon(species: Pokedex.all["kadabra"]!, level: 30)
        let targets = kadabra.possibleEvolutionsWithItem(.linkCable)
        XCTAssertEqual(targets.count, 1)
        XCTAssertEqual(targets.first?.rawValue, "alakazam")
    }

    func testItemOnFinalFormReturnsEmpty() {
        let raichu = WalkerPokemon(species: Pokedex.all["raichu"]!, level: 30)
        XCTAssertTrue(raichu.possibleEvolutionsWithItem(.thunderstone).isEmpty)
    }

    // MARK: - Initialiser

    func testInitialExpMatchesStartingLevel() {
        // The default init sets level = 5; exp must equal expForLevel(5) = 125.
        let mon = bulbasaur
        XCTAssertEqual(mon.exp, PokemonSpecies.expForLevel(mon.level),
                       "initial exp should match expForLevel(startingLevel)")
    }

    func testInitWithExplicitLevelSetsMatchingExp() {
        let mon = WalkerPokemon(species: Pokedex.all["bulbasaur"]!, level: 20)
        XCTAssertEqual(mon.exp, PokemonSpecies.expForLevel(20))
    }

    // MARK: - levelProgress at max level

    func testLevelProgressAtMaxLevelIsInValidRange() {
        // At max level exp can still accumulate, but the progress value must stay non-negative.
        let mon = WalkerPokemon(species: Pokedex.all["bulbasaur"]!, level: GameConstants.maxLevel)
        XCTAssertGreaterThanOrEqual(mon.levelProgress, 0.0)
    }
}
