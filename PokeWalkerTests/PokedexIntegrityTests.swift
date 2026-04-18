import XCTest

// MARK: - PokedexIntegrityTests
//
// Validates the static Pokédex data in Pokedex.swift:
//   • all 151 Gen-1 Pokémon are present with no duplicates
//   • every displayName matches the canonical English name
//   • every evolution target key resolves to a real entry
//   • every Pokémon is obtainable (catchable, starter, or evolved from one)
//   • in 3-stage level-evolution lines the second threshold > first
//   • legendary / rarity invariants hold

final class PokedexIntegrityTests: XCTestCase {

    // MARK: - Ground-truth canonical names (Gen 1, #001-151)
    // Update this table when adding new entries; a mismatch here means a typo
    // in Pokedex.swift (either the rawValue that drives auto-capitalisation, or
    // an explicit name: override).
    private let expectedNames: [Int: String] = [
         1: "Bulbasaur",    2: "Ivysaur",     3: "Venusaur",
         4: "Charmander",   5: "Charmeleon",  6: "Charizard",
         7: "Squirtle",     8: "Wartortle",   9: "Blastoise",
        10: "Caterpie",    11: "Metapod",    12: "Butterfree",
        13: "Weedle",      14: "Kakuna",     15: "Beedrill",
        16: "Pidgey",      17: "Pidgeotto",  18: "Pidgeot",
        19: "Rattata",     20: "Raticate",
        21: "Spearow",     22: "Fearow",
        23: "Ekans",       24: "Arbok",
        25: "Pikachu",     26: "Raichu",
        27: "Sandshrew",   28: "Sandslash",
        29: "Nidoran♀",    30: "Nidorina",   31: "Nidoqueen",
        32: "Nidoran♂",    33: "Nidorino",   34: "Nidoking",
        35: "Clefairy",    36: "Clefable",
        37: "Vulpix",      38: "Ninetales",
        39: "Jigglypuff",  40: "Wigglytuff",
        41: "Zubat",       42: "Golbat",
        43: "Oddish",      44: "Gloom",      45: "Vileplume",
        46: "Paras",       47: "Parasect",
        48: "Venonat",     49: "Venomoth",
        50: "Diglett",     51: "Dugtrio",
        52: "Meowth",      53: "Persian",
        54: "Psyduck",     55: "Golduck",
        56: "Mankey",      57: "Primeape",
        58: "Growlithe",   59: "Arcanine",
        60: "Poliwag",     61: "Poliwhirl",  62: "Poliwrath",
        63: "Abra",        64: "Kadabra",    65: "Alakazam",
        66: "Machop",      67: "Machoke",    68: "Machamp",
        69: "Bellsprout",  70: "Weepinbell", 71: "Victreebel",
        72: "Tentacool",   73: "Tentacruel",
        74: "Geodude",     75: "Graveler",   76: "Golem",
        77: "Ponyta",      78: "Rapidash",
        79: "Slowpoke",    80: "Slowbro",
        81: "Magnemite",   82: "Magneton",
        83: "Farfetch'd",
        84: "Doduo",       85: "Dodrio",
        86: "Seel",        87: "Dewgong",
        88: "Grimer",      89: "Muk",
        90: "Shellder",    91: "Cloyster",
        92: "Gastly",      93: "Haunter",    94: "Gengar",
        95: "Onix",
        96: "Drowzee",     97: "Hypno",
        98: "Krabby",      99: "Kingler",
       100: "Voltorb",    101: "Electrode",
       102: "Exeggcute",  103: "Exeggutor",
       104: "Cubone",     105: "Marowak",
       106: "Hitmonlee",  107: "Hitmonchan",
       108: "Lickitung",
       109: "Koffing",    110: "Weezing",
       111: "Rhyhorn",    112: "Rhydon",
       113: "Chansey",
       114: "Tangela",
       115: "Kangaskhan",
       116: "Horsea",     117: "Seadra",
       118: "Goldeen",    119: "Seaking",
       120: "Staryu",     121: "Starmie",
       122: "Mr. Mime",
       123: "Scyther",
       124: "Jynx",
       125: "Electabuzz",
       126: "Magmar",
       127: "Pinsir",
       128: "Tauros",
       129: "Magikarp",   130: "Gyarados",
       131: "Lapras",
       132: "Ditto",
       133: "Eevee",
       134: "Vaporeon",   135: "Jolteon",   136: "Flareon",
       137: "Porygon",
       138: "Omanyte",    139: "Omastar",
       140: "Kabuto",     141: "Kabutops",
       142: "Aerodactyl",
       143: "Snorlax",
       144: "Articuno",   145: "Zapdos",    146: "Moltres",
       147: "Dratini",    148: "Dragonair", 149: "Dragonite",
       150: "Mewtwo",
       151: "Mew",
    ]

    // MARK: - Completeness

    func testContainsExactly151Pokemon() {
        XCTAssertEqual(Pokedex.all.count, 151, "Expected exactly 151 entries in Pokedex.all")
    }

    func testAllGen1NumbersPresent() {
        for number in 1...151 {
            let found = Pokedex.all.values.contains { $0.pokedexNumber == number }
            XCTAssertTrue(found, "Missing Pokédex entry #\(number)")
        }
    }

    func testNoDuplicatePokedexNumbers() {
        let numbers = Pokedex.all.values.map(\.pokedexNumber)
        let duplicates = Dictionary(grouping: numbers, by: { $0 })
            .filter { $0.value.count > 1 }
            .keys.sorted()
        XCTAssertTrue(duplicates.isEmpty, "Duplicate Pokédex numbers: \(duplicates)")
    }

    // MARK: - Names

    func testDisplayNamesMatchCanonical() {
        for (number, expected) in expectedNames {
            guard let species = Pokedex.all.values.first(where: { $0.pokedexNumber == number }) else {
                XCTFail("#\(number) missing — caught by testAllGen1NumbersPresent")
                continue
            }
            XCTAssertEqual(
                species.displayName, expected,
                "#\(number) \(species.rawValue): expected '\(expected)', got '\(species.displayName)'"
            )
        }
    }

    // MARK: - Evolution target validity

    func testAllEvolutionTargetsExist() {
        for species in Pokedex.all.values {
            if let evo = species._evolution {
                XCTAssertNotNil(
                    Pokedex.all[evo.into],
                    "\(species.rawValue): evolution target '\(evo.into)' not found in Pokedex.all"
                )
            }
            for branch in species._branchEvolutions {
                XCTAssertNotNil(
                    Pokedex.all[branch.into],
                    "\(species.rawValue): branch evolution target '\(branch.into)' not found in Pokedex.all"
                )
            }
        }
    }

    // MARK: - Obtainability
    //
    // A Pokémon is obtainable if it:
    //   (a) has at least one road entry (can be caught in the wild), OR
    //   (b) is marked as a starter, OR
    //   (c) can be evolved from an obtainable Pokémon
    // Expand transitively until the reachable set stabilises.

    func testAllPokemonObtainable() {
        var reachable = Set(
            Pokedex.all.values
                .filter { !$0.roads.isEmpty || $0.isStarter }
                .map(\.rawValue)
        )

        var changed = true
        while changed {
            changed = false
            for species in Pokedex.all.values where reachable.contains(species.rawValue) {
                if let evo = species._evolution, !reachable.contains(evo.into) {
                    reachable.insert(evo.into); changed = true
                }
                for branch in species._branchEvolutions where !reachable.contains(branch.into) {
                    reachable.insert(branch.into); changed = true
                }
            }
        }

        let unreachable = Pokedex.all.keys.filter { !reachable.contains($0) }.sorted()
        XCTAssertTrue(
            unreachable.isEmpty,
            "Pokémon not catchable and not reachable through evolution: \(unreachable)"
        )
    }

    // MARK: - Level-evolution ordering in 3-stage lines
    //
    // For A --(level X)--> B --(level Y)--> C, require Y > X.
    // Lines where a stage uses an item (Abra→Kadabra→Alakazam) are skipped.

    func testLevelEvolutionOrderInThreeStageLinesIsAscending() {
        for speciesA in Pokedex.all.values {
            guard
                let evoA = speciesA._evolution,
                case .level(let levelA) = evoA.condition,
                let speciesB = Pokedex.all[evoA.into],
                let evoB = speciesB._evolution,
                case .level(let levelB) = evoB.condition
            else { continue }

            XCTAssertGreaterThan(
                levelB, levelA,
                "\(speciesA.rawValue) evolves at \(levelA), " +
                "but \(speciesB.rawValue) evolves at \(levelB) — " +
                "second threshold must be strictly higher than first"
            )
        }
    }

    // MARK: - Legendary / rarity invariants

    func testEachRoadHasAtMostOneLegendarySlot() {
        for road in Road.all {
            let legends = Pokedex.all.values.filter {
                $0.isLegendary && $0.roads[road.id] == .legendary
            }
            XCTAssertLessThanOrEqual(
                legends.count, 1,
                "\(road.id.rawValue) has \(legends.count) legendary entries (max 1)"
            )
        }
    }

    func testNonLegendaryNeverUsesLegendaryRarity() {
        for species in Pokedex.all.values where !species.isLegendary {
            for (roadID, rarity) in species.roads {
                XCTAssertNotEqual(
                    rarity, .legendary,
                    "\(species.rawValue) is non-legendary but uses .legendary rarity on \(roadID.rawValue)"
                )
            }
        }
    }

    func testLegendarySpeciesAlwaysHasLegendaryRarity() {
        for species in Pokedex.all.values where species.isLegendary {
            for (roadID, rarity) in species.roads {
                XCTAssertEqual(
                    rarity, .legendary,
                    "\(species.rawValue) is legendary but uses .\(rarity.rawValue) rarity on \(roadID.rawValue)"
                )
            }
        }
    }
}
