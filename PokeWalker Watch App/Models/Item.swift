import Foundation

// MARK: - Item effect category

enum ItemEffect: Equatable {
  case grantXP(Int)
  case levelUp
  case evolution
  case increaseHappiness(Int)
  case grantWatts(Int)
}

// MARK: - Item
//
// A single source of truth for all item data — mirrors how Pokedex.swift works.
// To add a new item: one .init(...) entry in Item.all — nothing else.
// Road loot weights live on the item itself; Road.itemPool derives from them automatically.

struct Item: Identifiable {

  let rawValue: String
  var id: String { rawValue }

  let displayName: String
  let effectDescription: String
  let effect: ItemEffect

  /// Asset catalog name for this item's sprite (e.g. "Items/firestone").
  /// Each item ships with its own imageset under Assets.xcassets/Items/.
  let spriteName: String

  /// Weight of this item in each road's loot pool.
  /// Roads not listed here do not drop this item.
  let roadDrops: [RoadID: Int]

  init(
    _ rawValue: String,
    _ displayName: String,
    _ effectDescription: String,
    _ effect: ItemEffect,
    roads: [RoadID: Int] = [:]
  ) {
    self.rawValue = rawValue
    self.displayName = displayName
    self.effectDescription = effectDescription
    self.effect = effect
    self.spriteName = "Items/\(rawValue)"
    self.roadDrops = roads
  }
}

// MARK: - Item catalog
//
// Add one line here to introduce a new item — no other file needs to change.
// Road weights are set via the roads: parameter on each item; Road.itemPool derives automatically.

extension Item {

  // ── single source of truth ────────────────────────────────────────────────
  static let all: [Item] = [

    // XP items
    Item(
      "xcandyS", "XP Candy S", "+100 XP", .grantXP(100),
      roads: [.viridianForest: 8, .route1: 8, .ceruleanCape: 8, .mtMoon: 8]),

    Item(
      "xcandyM", "XP Candy M", "+500 XP", .grantXP(500),
      roads: [.ceruleanCape: 4, .mtMoon: 4, .lavenderTower: 6, .vermilionDocks: 6, .safariZone: 4]),

    Item(
      "xcandyL", "XP Candy L", "+2000 XP", .grantXP(2000),
      roads: [.lavenderTower: 2, .vermilionDocks: 2, .safariZone: 3, .victoryRoad: 4]),

    Item(
      "rareCandy", "Rare Candy", "+1 Level", .levelUp,
      roads: [.victoryRoad: 1]),

    // Evolution stones
    Item(
      "firestone", "Fire Stone", "Use to Evolve", .evolution,
      roads: [.vermilionDocks: 1, .safariZone: 1, .victoryRoad: 1]),

    Item(
      "waterstone", "Water Stone", "Use to Evolve", .evolution,
      roads: [.ceruleanCape: 1, .vermilionDocks: 1, .safariZone: 1, .victoryRoad: 1]),

    Item(
      "thunderstone", "Thunder Stone", "Use to Evolve", .evolution,
      roads: [.lavenderTower: 1, .safariZone: 1, .victoryRoad: 1]),

    Item(
      "leafstone", "Leaf Stone", "Use to Evolve", .evolution,
      roads: [.route1: 1, .safariZone: 1, .victoryRoad: 1]),

    Item(
      "moonstone", "Moon Stone", "Use to Evolve", .evolution,
      roads: [.viridianForest: 1, .mtMoon: 1, .lavenderTower: 1, .victoryRoad: 1]),

    // Link Cable (replaces trade evolution)
    Item(
      "linkCable", "Link Cable", "Trade Evolution", .evolution,
      roads: [.victoryRoad: 1]),

    // Happiness gifts
    Item(
      "nugget", "Nugget", "+20 HAPPY", .increaseHappiness(20),
      roads: [.vermilionDocks: 3, .victoryRoad: 2]),

    Item(
      "stardust", "Stardust", "+10 HAPPY", .increaseHappiness(10),
      roads: [.ceruleanCape: 3, .mtMoon: 3, .lavenderTower: 3]),

    Item(
      "bigPearl", "Big Pearl", "+15 HAPPY", .increaseHappiness(15),
      roads: [.safariZone: 3, .victoryRoad: 2]),

    Item(
      "tinymushroom", "Tiny Mushroom", "+5 HAPPY", .increaseHappiness(5),
      roads: [.viridianForest: 3, .route1: 3]),

    // Watt batteries
    Item(
      "wattS", "Watt Battery S", "+10 W", .grantWatts(10),
      roads: [.viridianForest: 6, .route1: 6, .ceruleanCape: 6, .mtMoon: 6]),

    Item(
      "wattM", "Watt Battery M", "+50 W", .grantWatts(50),
      roads: [.ceruleanCape: 3, .lavenderTower: 4, .vermilionDocks: 4, .safariZone: 3]),

    Item(
      "wattL", "Watt Battery L", "+200 W", .grantWatts(200),
      roads: [.safariZone: 2, .victoryRoad: 3]),
  ]

  // ── O(1) lookup by rawValue ───────────────────────────────────────────────

  static let catalog: [String: Item] = Dictionary(
    uniqueKeysWithValues: all.map { ($0.rawValue, $0) }
  )

  // ── Named shortcuts — used by Pokedex.swift evolution wiring and views ────
  // Syntax (.thunderstone, .waterstone …) stays identical to the old enum.

  static var xcandyS: Item { catalog["xcandyS"]! }
  static var xcandyM: Item { catalog["xcandyM"]! }
  static var xcandyL: Item { catalog["xcandyL"]! }
  static var rareCandy: Item { catalog["rareCandy"]! }
  static var firestone: Item { catalog["firestone"]! }
  static var waterstone: Item { catalog["waterstone"]! }
  static var thunderstone: Item { catalog["thunderstone"]! }
  static var leafstone: Item { catalog["leafstone"]! }
  static var moonstone: Item { catalog["moonstone"]! }
  static var linkCable: Item { catalog["linkCable"]! }
  static var nugget: Item { catalog["nugget"]! }
  static var stardust: Item { catalog["stardust"]! }
  static var bigPearl: Item { catalog["bigPearl"]! }
  static var tinymushroom: Item { catalog["tinymushroom"]! }
  static var wattS: Item { catalog["wattS"]! }
  static var wattM: Item { catalog["wattM"]! }
  static var wattL: Item { catalog["wattL"]! }
}

// MARK: - Equatable & Hashable (identity = rawValue)

extension Item: Equatable {
  static func == (lhs: Item, rhs: Item) -> Bool { lhs.rawValue == rhs.rawValue }
}

extension Item: Hashable {
  func hash(into hasher: inout Hasher) { hasher.combine(rawValue) }
}

// MARK: - Codable (serialises as a plain string, mirrors PokemonSpecies)

extension Item: Codable {
  init(from decoder: Decoder) throws {
    let container = try decoder.singleValueContainer()
    let raw = try container.decode(String.self)
    guard let item = Item.catalog[raw] else {
      throw DecodingError.dataCorruptedError(
        in: container,
        debugDescription: "Unknown item '\(raw)' — add it to Item.all in Item.swift"
      )
    }
    self = item
  }
  func encode(to encoder: Encoder) throws {
    var c = encoder.singleValueContainer()
    try c.encode(rawValue)
  }
}

// MARK: - Weighted item drop (for road loot tables)

struct RoadItemDrop: Codable, Identifiable {
  let item: Item
  let weight: Int

  var id: String { item.rawValue }

  /// Pick a random item from a weighted pool
  static func roll(from pool: [RoadItemDrop]) -> Item? {
    guard !pool.isEmpty else { return nil }
    let total = pool.reduce(0) { $0 + $1.weight }
    guard total > 0 else { return nil }
    var roll = Int.random(in: 0..<total)
    for drop in pool {
      roll -= drop.weight
      if roll < 0 { return drop.item }
    }
    return pool.last?.item
  }
}
