import Foundation

// MARK: - Item effect category

enum ItemEffect {
    case grantXP(Int)
    case levelUp
    case evolutionStone
    case linkCable
    case increaseHappiness(Int)
}

// MARK: - Item enum

enum Item: String, Codable, CaseIterable, Identifiable {

    // XP items
    case xcandyS        // +100 XP
    case xcandyM        // +500 XP
    case xcandyL        // +2000 XP
    case rareCandy      // +1 level

    // Evolution stones
    case firestone
    case waterstone
    case thunderstone
    case leafstone
    case moonstone

    // Link Cable (replaces trade evolution)
    case linkCable

    // Happiness gifts (give to active Pokémon)
    case nugget
    case stardust
    case bigPearl
    case tinymushroom

    var id: String { rawValue }

    var displayName: String {
        switch self {
        case .xcandyS:     return "XP Candy S"
        case .xcandyM:     return "XP Candy M"
        case .xcandyL:     return "XP Candy L"
        case .rareCandy:   return "Rare Candy"
        case .firestone:   return "Fire Stone"
        case .waterstone:  return "Water Stone"
        case .thunderstone: return "Thunder Stone"
        case .leafstone:   return "Leaf Stone"
        case .moonstone:   return "Moon Stone"
        case .linkCable:   return "Link Cable"
        case .nugget:      return "Nugget"
        case .stardust:    return "Stardust"
        case .bigPearl:    return "Big Pearl"
        case .tinymushroom: return "Tiny Mushroom"
        }
    }

    var effectDescription: String {
        switch self {
        case .xcandyS:     return "+100 XP"
        case .xcandyM:     return "+500 XP"
        case .xcandyL:     return "+2000 XP"
        case .rareCandy:   return "+1 Level"
        case .firestone:   return "Fire Stone"
        case .waterstone:  return "Water Stone"
        case .thunderstone: return "Thunder Stone"
        case .leafstone:   return "Leaf Stone"
        case .moonstone:   return "Moon Stone"
        case .linkCable:   return "Trade Evolution"
        case .nugget:      return "+20 HAPPY"
        case .stardust:    return "+10 HAPPY"
        case .bigPearl:    return "+15 HAPPY"
        case .tinymushroom: return "+5 HAPPY"
        }
    }

    var effect: ItemEffect {
        switch self {
        case .xcandyS:     return .grantXP(100)
        case .xcandyM:     return .grantXP(500)
        case .xcandyL:     return .grantXP(2000)
        case .rareCandy:   return .levelUp
        case .firestone, .waterstone, .thunderstone, .leafstone, .moonstone:
            return .evolutionStone
        case .linkCable:   return .linkCable
        case .nugget:       return .increaseHappiness(20)
        case .stardust:     return .increaseHappiness(10)
        case .bigPearl:     return .increaseHappiness(15)
        case .tinymushroom: return .increaseHappiness(5)
        }
    }

    /// All items share the single Pokéwalker item sprite
    var spriteName: String { "UI/item_sprite" }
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

// MARK: - Road item pools

extension RoadItemDrop {

    // Weights: xcandyS=8, xcandyM=4, xcandyL=2, rareCandy=1,
    //          any stone=1, linkCable=1, collectibles=3

    static let viridianForestPool: [RoadItemDrop] = [
        .init(item: .xcandyS,    weight: 8),
        .init(item: .tinymushroom, weight: 3),
        .init(item: .moonstone,  weight: 1),
    ]

    static let route1Pool: [RoadItemDrop] = [
        .init(item: .xcandyS,    weight: 8),
        .init(item: .tinymushroom, weight: 3),
        .init(item: .leafstone,  weight: 1),
    ]

    static let ceruleanCapePool: [RoadItemDrop] = [
        .init(item: .xcandyS,    weight: 8),
        .init(item: .xcandyM,    weight: 4),
        .init(item: .waterstone, weight: 1),
        .init(item: .stardust,   weight: 3),
    ]

    static let mtMoonPool: [RoadItemDrop] = [
        .init(item: .xcandyS,    weight: 8),
        .init(item: .xcandyM,    weight: 4),
        .init(item: .moonstone,  weight: 1),
        .init(item: .stardust,   weight: 3),
    ]

    static let lavenderTowerPool: [RoadItemDrop] = [
        .init(item: .xcandyM,    weight: 6),
        .init(item: .xcandyL,    weight: 2),
        .init(item: .thunderstone, weight: 1),
        .init(item: .moonstone,  weight: 1),
        .init(item: .stardust,   weight: 3),
    ]

    static let vermilionDocksPool: [RoadItemDrop] = [
        .init(item: .xcandyM,    weight: 6),
        .init(item: .xcandyL,    weight: 2),
        .init(item: .firestone,  weight: 1),
        .init(item: .waterstone, weight: 1),
        .init(item: .nugget,     weight: 3),
    ]

    static let safariZonePool: [RoadItemDrop] = [
        .init(item: .xcandyM,    weight: 4),
        .init(item: .xcandyL,    weight: 3),
        .init(item: .firestone,  weight: 1),
        .init(item: .waterstone, weight: 1),
        .init(item: .thunderstone, weight: 1),
        .init(item: .leafstone,  weight: 1),
        .init(item: .bigPearl,   weight: 3),
    ]

    static let victoryRoadPool: [RoadItemDrop] = [
        .init(item: .xcandyL,    weight: 4),
        .init(item: .rareCandy,  weight: 1),
        .init(item: .firestone,  weight: 1),
        .init(item: .waterstone, weight: 1),
        .init(item: .thunderstone, weight: 1),
        .init(item: .leafstone,  weight: 1),
        .init(item: .moonstone,  weight: 1),
        .init(item: .linkCable,  weight: 1),
        .init(item: .nugget,     weight: 2),
        .init(item: .bigPearl,   weight: 2),
    ]
}
