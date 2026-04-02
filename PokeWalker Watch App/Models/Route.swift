import Foundation

struct RouteEncounter: Codable, Identifiable {
    var id: String { species.rawValue }
    let species: PokemonSpecies
    let rarity: Rarity
}

struct Route: Codable, Identifiable, Equatable {
    let id: String
    let name: String
    let wattsRequired: Int
    let encounters: [RouteEncounter]
    let itemPool: [Item]

    static func == (lhs: Route, rhs: Route) -> Bool { lhs.id == rhs.id }
}

// MARK: - Static route definitions

extension Route {
    static let all: [Route] = [
        refreshingField,
        noisyForest,
        ruggedRoad,
        beautifulBeach,
        suburbanArea,
        dimCave,
        blueLake,
        townOutskirts
    ]

    static let refreshingField = Route(
        id: "refreshing_field",
        name: "Refreshing Field",
        wattsRequired: 0,
        encounters: [
            .init(species: .pikachu,   rarity: .rare),
            .init(species: .jigglypuff, rarity: .rare),
            .init(species: .ekans,     rarity: .common),
            .init(species: .meowth,    rarity: .common),
            .init(species: .rattata,   rarity: .veryCommon),
            .init(species: .magikarp,  rarity: .veryCommon)
        ],
        itemPool: Item.refreshingFieldPool
    )

    static let noisyForest = Route(
        id: "noisy_forest",
        name: "Noisy Forest",
        wattsRequired: 0,
        encounters: [
            .init(species: .natu,      rarity: .rare),
            .init(species: .exeggcute, rarity: .rare),
            .init(species: .bellsprout, rarity: .common),
            .init(species: .metapod,   rarity: .common),
            .init(species: .hoothoot,  rarity: .veryCommon),
            .init(species: .caterpie,  rarity: .veryCommon)
        ],
        itemPool: Item.noisyForestPool
    )

    static let ruggedRoad = Route(
        id: "rugged_road",
        name: "Rugged Road",
        wattsRequired: 50,
        encounters: [
            .init(species: .ponyta,  rarity: .rare),
            .init(species: .magby,   rarity: .rare),
            .init(species: .machop,  rarity: .common),
            .init(species: .onix,    rarity: .common),
            .init(species: .geodude, rarity: .veryCommon),
            .init(species: .hoothoot, rarity: .veryCommon)
        ],
        itemPool: Item.ruggedRoadPool
    )

    static let beautifulBeach = Route(
        id: "beautiful_beach",
        name: "Beautiful Beach",
        wattsRequired: 200,
        encounters: [
            .init(species: .staryu,   rarity: .rare),
            .init(species: .slowpoke, rarity: .rare),
            .init(species: .psyduck,  rarity: .common),
            .init(species: .sunkern,  rarity: .common),
            .init(species: .poliwag,  rarity: .veryCommon),
            .init(species: .magikarp, rarity: .veryCommon)
        ],
        itemPool: Item.beautifulBeachPool
    )

    static let suburbanArea = Route(
        id: "suburban_area",
        name: "Suburban Area",
        wattsRequired: 500,
        encounters: [
            .init(species: .elekid,    rarity: .rare),
            .init(species: .murkrow,   rarity: .rare),
            .init(species: .magnemite, rarity: .common),
            .init(species: .rattata,   rarity: .common),
            .init(species: .hoothoot,  rarity: .veryCommon),
            .init(species: .meowth,    rarity: .veryCommon)
        ],
        itemPool: Item.suburbanAreaPool
    )

    static let dimCave = Route(
        id: "dim_cave",
        name: "Dim Cave",
        wattsRequired: 1000,
        encounters: [
            .init(species: .smoochum, rarity: .rare),
            .init(species: .gastly,   rarity: .rare),
            .init(species: .machop,   rarity: .common),
            .init(species: .onix,     rarity: .common),
            .init(species: .zubat,    rarity: .veryCommon),
            .init(species: .geodude,  rarity: .veryCommon)
        ],
        itemPool: Item.dimCavePool
    )

    static let blueLake = Route(
        id: "blue_lake",
        name: "Blue Lake",
        wattsRequired: 2000,
        encounters: [
            .init(species: .dratini,  rarity: .rare),
            .init(species: .shellder, rarity: .rare),
            .init(species: .krabby,   rarity: .common),
            .init(species: .tentacool, rarity: .common),
            .init(species: .poliwag,  rarity: .veryCommon),
            .init(species: .magikarp, rarity: .veryCommon)
        ],
        itemPool: Item.blueLakePool
    )

    static let townOutskirts = Route(
        id: "town_outskirts",
        name: "Town Outskirts",
        wattsRequired: 3000,
        encounters: [
            .init(species: .abra,    rarity: .rare),
            .init(species: .voltorb, rarity: .rare),
            .init(species: .grimer,  rarity: .common),
            .init(species: .koffing, rarity: .common),
            .init(species: .rattata, rarity: .veryCommon),
            .init(species: .furret,  rarity: .veryCommon)
        ],
        itemPool: Item.townOutskirtsPool
    )
}
