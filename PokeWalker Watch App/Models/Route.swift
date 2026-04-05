import Foundation

// MARK: - Road encounter

struct RoadEncounter: Codable, Identifiable {
    var id: String { species.rawValue }
    let species: PokemonSpecies
    let rarity: Rarity
}

// MARK: - Road

struct Road: Codable, Identifiable, Equatable {
    let id: String
    let name: String
    let wattsRequired: Int
    let encounters: [RoadEncounter]
    let itemPool: [RoadItemDrop]
    /// Optional legendary that can appear on this road (10 000+ daily steps, unique)
    let legendarySpecies: PokemonSpecies?

    static func == (lhs: Road, rhs: Road) -> Bool { lhs.id == rhs.id }

    // MARK: Step-tier encounter filtering

    /// Returns the encounter pool available at the given daily step count.
    /// - 0–999 steps:    only .veryCommon
    /// - 1000–4999 steps: .veryCommon + .common
    /// - 5000+ steps:     .veryCommon + .common + .rare
    /// Legendary encounters are handled separately via `legendarySpecies`.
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
        case "viridian_forest":  return "Roads/route_forests2"
        case "route_1":          return "Roads/route_plains2"
        case "cerulean_cape":    return "Roads/route_sea2"
        case "mt_moon":          return "Roads/route_caves2"
        case "lavender_tower":   return "Roads/route_towns2"
        case "vermilion_docks":  return "Roads/route_city2"
        case "safari_zone":      return "Roads/route_paths2"
        case "victory_road":     return "Roads/route_lakes2"
        default:                 return nil
        }
    }
}

// MARK: - Static road definitions

extension Road {

    static let all: [Road] = [
        viridianForest,
        route1,
        ceruleanCape,
        mtMoon,
        lavenderTower,
        vermilionDocks,
        safariZone,
        victoryRoad,
    ]

    // ── Road 1: Viridian Forest (0W) ──────────────────────────────────────────
    static let viridianForest = Road(
        id: "viridian_forest",
        name: "Viridian Forest",
        wattsRequired: 0,
        encounters: [
            // Very Common
            .init(species: .caterpie,  rarity: .veryCommon),
            .init(species: .weedle,    rarity: .veryCommon),
            .init(species: .pidgey,    rarity: .veryCommon),
            // Common
            .init(species: .oddish,    rarity: .common),
            .init(species: .pikachu,   rarity: .common),
            .init(species: .bellsprout, rarity: .common),
            .init(species: .paras,     rarity: .common),
            // Rare
            .init(species: .bulbasaur, rarity: .rare),
            .init(species: .scyther,   rarity: .rare),
            .init(species: .venonat,   rarity: .rare),
        ],
        itemPool: RoadItemDrop.viridianForestPool,
        legendarySpecies: nil
    )

    // ── Road 2: Route 1 (0W) ──────────────────────────────────────────────────
    static let route1 = Road(
        id: "route_1",
        name: "Route 1",
        wattsRequired: 0,
        encounters: [
            // Very Common
            .init(species: .pidgey,    rarity: .veryCommon),
            .init(species: .rattata,   rarity: .veryCommon),
            .init(species: .spearow,   rarity: .veryCommon),
            // Common
            .init(species: .ekans,     rarity: .common),
            .init(species: .vulpix,    rarity: .common),
            .init(species: .mankey,    rarity: .common),
            .init(species: .jigglypuff, rarity: .common),
            .init(species: .growlithe, rarity: .common),
            // Rare
            .init(species: .charmander, rarity: .rare),
            .init(species: .sandshrew, rarity: .rare),
            .init(species: .tauros,    rarity: .rare),
        ],
        itemPool: RoadItemDrop.route1Pool,
        legendarySpecies: nil
    )

    // ── Road 3: Cerulean Cape (0W) ────────────────────────────────────────────
    static let ceruleanCape = Road(
        id: "cerulean_cape",
        name: "Cerulean Cape",
        wattsRequired: 0,
        encounters: [
            // Very Common
            .init(species: .poliwag,   rarity: .veryCommon),
            .init(species: .tentacool, rarity: .veryCommon),
            .init(species: .slowpoke,  rarity: .veryCommon),
            // Common
            .init(species: .shellder,  rarity: .common),
            .init(species: .staryu,    rarity: .common),
            .init(species: .goldeen,   rarity: .common),
            .init(species: .seel,      rarity: .common),
            .init(species: .horsea,    rarity: .common),
            // Rare
            .init(species: .squirtle,  rarity: .rare),
            .init(species: .lapras,    rarity: .rare),
            .init(species: .psyduck,   rarity: .rare),
        ],
        itemPool: RoadItemDrop.ceruleanCapePool,
        legendarySpecies: .articuno
    )

    // ── Road 4: Mt. Moon (500W) ────────────────────────────────────────────────
    static let mtMoon = Road(
        id: "mt_moon",
        name: "Mt. Moon",
        wattsRequired: 500,
        encounters: [
            // Very Common
            .init(species: .zubat,     rarity: .veryCommon),
            .init(species: .geodude,   rarity: .veryCommon),
            .init(species: .diglett,   rarity: .veryCommon),
            // Common
            .init(species: .onix,      rarity: .common),
            .init(species: .clefairy,  rarity: .common),
            .init(species: .jigglypuff, rarity: .common),
            .init(species: .cubone,    rarity: .common),
            .init(species: .paras,     rarity: .common),
            // Rare
            .init(species: .omanyte,   rarity: .rare),
            .init(species: .kabuto,    rarity: .rare),
            .init(species: .magnemite, rarity: .rare),
        ],
        itemPool: RoadItemDrop.mtMoonPool,
        legendarySpecies: .mew
    )

    // ── Road 5: Lavender Tower (1500W) ────────────────────────────────────────
    static let lavenderTower = Road(
        id: "lavender_tower",
        name: "Lavender Tower",
        wattsRequired: 1500,
        encounters: [
            // Very Common
            .init(species: .gastly,    rarity: .veryCommon),
            .init(species: .drowzee,   rarity: .veryCommon),
            .init(species: .abra,      rarity: .veryCommon),
            // Common
            .init(species: .grimer,    rarity: .common),
            .init(species: .krabby,    rarity: .common),
            .init(species: .voltorb,   rarity: .common),
            .init(species: .nidoranf,  rarity: .common),
            // Rare
            .init(species: .jynx,      rarity: .rare),
            .init(species: .ditto,     rarity: .rare),
            .init(species: .chansey,   rarity: .rare),
        ],
        itemPool: RoadItemDrop.lavenderTowerPool,
        legendarySpecies: .zapdos
    )

    // ── Road 6: Vermilion Docks (3000W) ───────────────────────────────────────
    static let vermilionDocks = Road(
        id: "vermilion_docks",
        name: "Vermilion Docks",
        wattsRequired: 3000,
        encounters: [
            // Very Common
            .init(species: .magikarp,  rarity: .veryCommon),
            .init(species: .meowth,    rarity: .veryCommon),
            .init(species: .koffing,   rarity: .veryCommon),
            // Common
            .init(species: .machop,    rarity: .common),
            .init(species: .farfetchd, rarity: .common),
            .init(species: .doduo,     rarity: .common),
            .init(species: .tangela,   rarity: .common),
            // Rare
            .init(species: .pinsir,    rarity: .rare),
            .init(species: .porygon,   rarity: .rare),
            .init(species: .eevee,     rarity: .rare),
        ],
        itemPool: RoadItemDrop.vermilionDocksPool,
        legendarySpecies: .moltres
    )

    // ── Road 7: Safari Zone (6000W) ───────────────────────────────────────────
    static let safariZone = Road(
        id: "safari_zone",
        name: "Safari Zone",
        wattsRequired: 6000,
        encounters: [
            // Very Common
            .init(species: .nidoranf,  rarity: .veryCommon),
            .init(species: .nidoranm,  rarity: .veryCommon),
            .init(species: .rhyhorn,   rarity: .veryCommon),
            // Common
            .init(species: .ponyta,    rarity: .common),
            .init(species: .kangaskhan, rarity: .common),
            .init(species: .exeggcute, rarity: .common),
            .init(species: .mrmime,    rarity: .common),
            // Rare
            .init(species: .scyther,   rarity: .rare),
            .init(species: .dratini,   rarity: .rare),
            .init(species: .electabuzz, rarity: .rare),
            .init(species: .magmar,    rarity: .rare),
        ],
        itemPool: RoadItemDrop.safariZonePool,
        legendarySpecies: nil
    )

    // ── Road 8: Victory Road (10000W) ─────────────────────────────────────────
    static let victoryRoad = Road(
        id: "victory_road",
        name: "Victory Road",
        wattsRequired: 10000,
        encounters: [
            // Very Common
            .init(species: .onix,      rarity: .veryCommon),
            .init(species: .hitmonlee, rarity: .veryCommon),
            .init(species: .hitmonchan, rarity: .veryCommon),
            // Common
            .init(species: .lickitung, rarity: .common),
            .init(species: .machop,    rarity: .common),
            .init(species: .golbat,    rarity: .common),
            .init(species: .mankey,    rarity: .common),
            // Rare
            .init(species: .snorlax,   rarity: .rare),
            .init(species: .aerodactyl, rarity: .rare),
            .init(species: .dratini,   rarity: .rare),
        ],
        itemPool: RoadItemDrop.victoryRoadPool,
        legendarySpecies: .mewtwo
    )
}
