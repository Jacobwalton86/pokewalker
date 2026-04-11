import Foundation

// MARK: - Road ID
//
// Type-safe road identifiers. The rawValue matches the string previously stored in GameState,
// so existing saves decode without migration.
// To add a new road: add a case here, add the Road static definition below, and add
// encounters by setting roads: [...] on the relevant PokemonSpecies entries in Pokedex.swift.

enum RoadID: String, Codable, Hashable, CaseIterable {
    case viridianForest  = "viridian_forest"
    case route1          = "route_1"
    case ceruleanCape    = "cerulean_cape"
    case mtMoon          = "mt_moon"
    case lavenderTower   = "lavender_tower"
    case vermilionDocks  = "vermilion_docks"
    case safariZone      = "safari_zone"
    case victoryRoad     = "victory_road"
}

// MARK: - Road encounter

struct RoadEncounter: Codable, Identifiable {
    var id: String { species.rawValue }
    let species: PokemonSpecies
    let rarity: Rarity
}

// MARK: - Road

struct Road: Codable, Identifiable, Equatable {
    let id: RoadID
    let name: String
    let wattsRequired: Int
    let itemPool: [RoadItemDrop]

    static func == (lhs: Road, rhs: Road) -> Bool { lhs.id == rhs.id }

    // MARK: Legendary (derived from Pokedex — no duplication)

    /// The Pokémon that can appear via the legendary-roll mechanic on this road.
    /// Defined on the species' PokemonEntry.legendaryRoad in Pokedex.swift.
    var legendarySpecies: PokemonSpecies? {
        Pokedex.all.values.first { $0.isLegendary && $0.roads[self.id] == .legendary }
    }

    // MARK: Encounter pool (derived from Pokedex)

    /// All wild Pokémon that can appear on this road, built from Pokedex.all.
    /// To add a Pokémon, set roads: [.thisRoadID: .rarity] on its PokemonEntry.
    var encounters: [RoadEncounter] {
        Pokedex.all.values.compactMap { species in
            guard let rarity = species.roads[self.id] else { return nil }
            return RoadEncounter(species: species, rarity: rarity)
        }
    }

    // MARK: Step-tier encounter filtering

    /// - 0–999 steps:    only .veryCommon
    /// - 1000–4999 steps: .veryCommon + .common
    /// - 5000+ steps:     .veryCommon + .common + .rare
    func availableEncounters(sessionSteps: Int) -> [RoadEncounter] {
        switch sessionSteps {
        case ..<GameConstants.stepTierCommon:
            return encounters.filter { $0.rarity == .veryCommon }
        case ..<GameConstants.stepTierRare:
            return encounters.filter { $0.rarity == .veryCommon || $0.rarity == .common }
        default:
            return encounters.filter { $0.rarity != .legendary }
        }
    }

    // MARK: Road preview image asset name

    var previewImageName: String? {
        switch id {
        case .viridianForest:  return "route_forests2"
        case .route1:          return "route_plains2"
        case .ceruleanCape:    return "route_sea2"
        case .mtMoon:          return "route_caves2"
        case .lavenderTower:   return "route_towns2"
        case .vermilionDocks:  return "route_city2"
        case .safariZone:      return "route_paths2"
        case .victoryRoad:     return "route_lakes2"
        }
    }
}

// MARK: - Static road definitions

extension Road {

    static let all: [Road] = [
        viridianForest, route1, ceruleanCape, mtMoon,
        lavenderTower, vermilionDocks, safariZone, victoryRoad,
    ]

    static let viridianForest = Road(id: .viridianForest, name: "Viridian Forest", wattsRequired: 0,    itemPool: RoadItemDrop.viridianForestPool)
    static let route1         = Road(id: .route1,         name: "Route 1",         wattsRequired: 0,    itemPool: RoadItemDrop.route1Pool)
    static let ceruleanCape   = Road(id: .ceruleanCape,   name: "Cerulean Cape",   wattsRequired: 0,    itemPool: RoadItemDrop.ceruleanCapePool)
    static let mtMoon         = Road(id: .mtMoon,         name: "Mt. Moon",        wattsRequired: 500,  itemPool: RoadItemDrop.mtMoonPool)
    static let lavenderTower  = Road(id: .lavenderTower,  name: "Lavender Tower",  wattsRequired: 1500, itemPool: RoadItemDrop.lavenderTowerPool)
    static let vermilionDocks = Road(id: .vermilionDocks, name: "Vermilion Docks", wattsRequired: 3000, itemPool: RoadItemDrop.vermilionDocksPool)
    static let safariZone     = Road(id: .safariZone,     name: "Safari Zone",     wattsRequired: 6000, itemPool: RoadItemDrop.safariZonePool)
    static let victoryRoad    = Road(id: .victoryRoad,    name: "Victory Road",    wattsRequired: 10000, itemPool: RoadItemDrop.victoryRoadPool)
}
