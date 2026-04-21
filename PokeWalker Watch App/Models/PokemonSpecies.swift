import Foundation

// MARK: - Rarity

enum Rarity: String, Codable, CaseIterable {
  case veryCommon
  case common
  case rare
  case legendary  // reserved for the special legendary-roll path; never in normal pools
}

// MARK: - Hour range (for time-gated evolution conditions)

/// A contiguous hour window expressed in 24-hour time.
/// If `end < start` the range wraps past midnight (e.g. start:20, end:4 covers 8 pm–4 am).
struct HourRange: Codable, Equatable {
  let start: Int  // 0–23
  let end: Int    // 0–23

  func contains(hour: Int) -> Bool {
    start <= end ? (start...end).contains(hour) : hour >= start || hour <= end
  }
}

// MARK: - Evolution condition

enum EvolutionCondition: Codable, Equatable {
  case level(Int)
  case item(Item)
  /// Evolves when the Pokémon's happiness reaches the given threshold.
  /// Checked automatically after happiness gains and level-ups.
  case happiness(Int)
  /// Evolves when happiness reaches the threshold AND the current hour falls within the range.
  /// Use for day/night split evolutions (e.g. Espeon = day, Umbreon = night).
  case happinessAtTime(Int, HourRange)
}

// MARK: - PokemonSpecies
//
// One type for everything: identity, data, and serialization.
// Adding a new Pokémon means one entry in Pokedex.all — nothing else.

struct PokemonSpecies: Identifiable {

  let rawValue: String
  var id: String { rawValue }

  let pokedexNumber: Int
  let isLegendary: Bool
  let isStarter: Bool
  let wildLevelRange: ClosedRange<Int>
  let roads: [RoadID: Rarity]

  // Stored as strings to avoid circular initialization (species referencing other species)
  private let _displayName: String?
  let _evolution: (into: String, condition: EvolutionCondition)?
  let _branchEvolutions: [(into: String, stone: Item)]

  init(
    _ rawValue: String,
    _ pokedexNumber: Int,
    name: String? = nil,
    legendary: Bool = false,
    starter: Bool = false,
    levels: ClosedRange<Int>,
    evo: (into: String, condition: EvolutionCondition)? = nil,
    branchEvos: [(into: String, stone: Item)] = [],
    roads: [RoadID: Rarity] = [:]
  ) {
    self.rawValue = rawValue
    self.pokedexNumber = pokedexNumber
    self._displayName = name
    self.isLegendary = legendary
    self.isStarter = starter
    self.wildLevelRange = levels
    self._evolution = evo
    self._branchEvolutions = branchEvos
    self.roads = roads
  }

  // MARK: - Computed attributes

  var displayName: String {
    _displayName ?? (rawValue.prefix(1).uppercased() + rawValue.dropFirst())
  }

  /// The single evolution target, resolved to a PokemonSpecies at call time.
  var evolution: (into: PokemonSpecies, condition: EvolutionCondition)? {
    guard let e = _evolution, let into = Pokedex.all[e.into] else { return nil }
    return (into, e.condition)
  }

  /// Stone-based branching evolutions (Eevee etc.), resolved at call time.
  var branchEvolutions: [(into: PokemonSpecies, stone: Item)] {
    _branchEvolutions.compactMap { b in
      guard let into = Pokedex.all[b.into] else { return nil }
      return (into, b.stone)
    }
  }

  // MARK: - Sprite asset names

  var spriteName: String { String(format: "Sprites/%03d_static", pokedexNumber) }
  var walkFrame0: String { String(format: "Sprites/%03d_walk_0", pokedexNumber) }
  var walkFrame1: String { String(format: "Sprites/%03d_walk_1", pokedexNumber) }

  // MARK: - EXP formula (Medium Fast: n³)

  static func expForLevel(_ level: Int) -> Int {
    guard level > 1 else { return 0 }
    return level * level * level
  }

  // MARK: - Starters

  static var starterChoices: [PokemonSpecies] {
    Pokedex.all.values
      .filter { $0.isStarter }
      .sorted { $0.pokedexNumber < $1.pokedexNumber }
  }
}

// MARK: - Equatable & Hashable (identity = rawValue)

extension PokemonSpecies: Equatable {
  static func == (lhs: PokemonSpecies, rhs: PokemonSpecies) -> Bool {
    lhs.rawValue == rhs.rawValue
  }
}

extension PokemonSpecies: Hashable {
  func hash(into hasher: inout Hasher) {
    hasher.combine(rawValue)
  }
}

// MARK: - Codable (serialises as a plain string for save compatibility)

extension PokemonSpecies: Codable {
  init(from decoder: Decoder) throws {
    let raw = try decoder.singleValueContainer().decode(String.self)
    guard let species = Pokedex.all[raw] else {
      throw DecodingError.dataCorruptedError(
        in: try decoder.singleValueContainer(),
        debugDescription: "Unknown species '\(raw)' — add it to Pokedex.swift"
      )
    }
    self = species
  }
  func encode(to encoder: Encoder) throws {
    var c = encoder.singleValueContainer()
    try c.encode(rawValue)
  }
}
