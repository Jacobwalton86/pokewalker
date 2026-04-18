import XCTest

// MARK: - PokemonSpeciesTests
//
// Tests for PokemonSpecies helpers:
//   • sprite asset name formatting
//   • displayName auto-capitalisation
//   • starterChoices ordering
//   • Codable round-trip (save/load compatibility)

final class PokemonSpeciesTests: XCTestCase {

    // MARK: - Sprite name formatting

    func testSpriteNameIsPaddedToThreeDigits() {
        // Bulbasaur (#1) → "Sprites/001_static"
        let bulbasaur = Pokedex.all["bulbasaur"]!
        XCTAssertEqual(bulbasaur.spriteName, "Sprites/001_static")
        XCTAssertEqual(bulbasaur.walkFrame0,  "Sprites/001_walk_0")
        XCTAssertEqual(bulbasaur.walkFrame1,  "Sprites/001_walk_1")
    }

    func testSpriteNameForDoubleDigitNumber() {
        // Caterpie (#10) → "Sprites/010_static"
        let caterpie = Pokedex.all.values.first { $0.pokedexNumber == 10 }!
        XCTAssertEqual(caterpie.spriteName, "Sprites/010_static")
    }

    func testSpriteNameForTripleDigitNumber() {
        // Mew (#151) → "Sprites/151_static"
        let mew = Pokedex.all.values.first { $0.pokedexNumber == 151 }!
        XCTAssertEqual(mew.spriteName, "Sprites/151_static")
        XCTAssertEqual(mew.walkFrame0,  "Sprites/151_walk_0")
        XCTAssertEqual(mew.walkFrame1,  "Sprites/151_walk_1")
    }

    // MARK: - displayName auto-capitalisation

    func testDisplayNameCapitalisesRawValueWhenNoOverride() {
        // "bulbasaur" has no name: override → displayName should be "Bulbasaur"
        let bulbasaur = Pokedex.all["bulbasaur"]!
        XCTAssertEqual(bulbasaur.displayName, "Bulbasaur")
    }

    // MARK: - starterChoices

    func testStarterChoicesIsNonEmpty() {
        XCTAssertFalse(PokemonSpecies.starterChoices.isEmpty, "There must be at least one starter")
    }

    func testStarterChoicesContainsOnlyStarters() {
        for species in PokemonSpecies.starterChoices {
            XCTAssertTrue(species.isStarter, "\(species.rawValue) is in starterChoices but isStarter is false")
        }
    }

    func testStarterChoicesAreSortedByPokedexNumber() {
        let numbers = PokemonSpecies.starterChoices.map(\.pokedexNumber)
        XCTAssertEqual(numbers, numbers.sorted(), "starterChoices must be sorted by Pokédex number")
    }

    func testAllStartersAppearInStarterChoices() {
        let starterKeys = Set(Pokedex.all.values.filter(\.isStarter).map(\.rawValue))
        let choiceKeys  = Set(PokemonSpecies.starterChoices.map(\.rawValue))
        XCTAssertEqual(starterKeys, choiceKeys, "starterChoices must include every species marked isStarter")
    }

    // MARK: - Codable round-trip

    func testCodableRoundTripPreservesIdentity() throws {
        let original = Pokedex.all["pikachu"]!
        let data     = try JSONEncoder().encode(original)
        let decoded  = try JSONDecoder().decode(PokemonSpecies.self, from: data)
        XCTAssertEqual(decoded, original)
        XCTAssertEqual(decoded.rawValue,      original.rawValue)
        XCTAssertEqual(decoded.pokedexNumber, original.pokedexNumber)
    }

    func testEncodingProducesRawValueString() throws {
        let eevee = Pokedex.all["eevee"]!
        let data  = try JSONEncoder().encode(eevee)
        let json  = try XCTUnwrap(String(data: data, encoding: .utf8))
        XCTAssertEqual(json, "\"eevee\"", "PokemonSpecies should encode as a plain string rawValue")
    }

    func testDecodingUnknownRawValueThrows() {
        let data = Data("\"notapokemon\"".utf8)
        XCTAssertThrowsError(
            try JSONDecoder().decode(PokemonSpecies.self, from: data),
            "Decoding an unknown species key should throw DecodingError"
        )
    }

    func testCodableRoundTripForEverySpecies() throws {
        // Ensure save/load works for all 151 entries — a regression guard for Pokedex changes
        for species in Pokedex.all.values {
            let data    = try JSONEncoder().encode(species)
            let decoded = try JSONDecoder().decode(PokemonSpecies.self, from: data)
            XCTAssertEqual(decoded.rawValue, species.rawValue, "\(species.rawValue) failed round-trip")
        }
    }
}
