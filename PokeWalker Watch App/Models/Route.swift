import Foundation

// MARK: - Road ID
//
// Type-safe road identifiers. The rawValue matches the string previously stored in GameState,
// so existing saves decode without migration.
// To add a new road: add a case here, then add one entry to Road.all below.
// Add encounters by setting roads: [...] on the relevant PokemonSpecies entries in Pokedex.swift.

enum RoadID: String, Codable, Hashable {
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
    let previewImageName: String?
    let wattsRequired: Int

    static func == (lhs: Road, rhs: Road) -> Bool { lhs.id == rhs.id }

    // MARK: Item pool (derived from Item.all — no manual maintenance)

    /// Loot table for this road, assembled from the roadDrops declared on each Item.
    /// To add an item to this pool, set its roads: weight in Item.all.
    var itemPool: [RoadItemDrop] {
        Item.all.compactMap { item in
            guard let weight = item.roadDrops[self.id] else { return nil }
            return RoadItemDrop(item: item, weight: weight)
        }
    }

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

}

// MARK: - Static road definitions
//
// To add a new road: add a case to RoadID above, then add one entry here.
// All road data lives in this single array — name, preview image, watts cost, and item pool.

extension Road {

    static let all: [Road] = [
        Road(id: .viridianForest, name: "Viridian Forest", previewImageName: "route_forests2", wattsRequired: 0),
        Road(id: .route1,         name: "Route 1",         previewImageName: "route_plains2",  wattsRequired: 0),
        Road(id: .ceruleanCape,   name: "Cerulean Cape",   previewImageName: "route_sea2",     wattsRequired: 0),
        Road(id: .mtMoon,         name: "Mt. Moon",        previewImageName: "route_caves2",   wattsRequired: 500),
        Road(id: .lavenderTower,  name: "Lavender Tower",  previewImageName: "route_towns2",   wattsRequired: 1500),
        Road(id: .vermilionDocks, name: "Vermilion Docks", previewImageName: "route_city2",    wattsRequired: 3000),
        Road(id: .safariZone,     name: "Safari Zone",     previewImageName: "route_paths2",   wattsRequired: 6000),
        Road(id: .victoryRoad,    name: "Victory Road",    previewImageName: "route_lakes2",   wattsRequired: 10000),
    ]
}
