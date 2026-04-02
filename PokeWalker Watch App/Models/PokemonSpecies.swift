import Foundation

enum Rarity: String, Codable, CaseIterable {
    case rare
    case common
    case veryCommon
}

enum PokemonSpecies: String, Codable, CaseIterable, Identifiable {
    // Refreshing Field
    case pikachu
    case meowth
    case rattata
    case ekans
    case jigglypuff
    case magikarp
    // Noisy Forest
    case natu
    case bellsprout
    case hoothoot
    case caterpie
    case metapod
    case exeggcute
    // Rugged Road
    case onix
    case magby
    case machop
    case ponyta
    case geodude
    // Beautiful Beach
    case psyduck
    case staryu
    case poliwag
    case slowpoke
    case sunkern
    // Suburban Area
    case magnemite
    case elekid
    case murkrow
    // Dim Cave
    case gastly
    case smoochum
    case zubat
    // Blue Lake
    case dratini
    case shellder
    case krabby
    case tentacool
    // Town Outskirts
    case abra
    case voltorb
    case grimer
    case koffing
    case furret

    var id: String { rawValue }

    var displayName: String {
        switch self {
        case .pikachu:   return "Pikachu"
        case .meowth:    return "Meowth"
        case .rattata:   return "Rattata"
        case .ekans:     return "Ekans"
        case .jigglypuff: return "Jigglypuff"
        case .magikarp:  return "Magikarp"
        case .natu:      return "Natu"
        case .bellsprout: return "Bellsprout"
        case .hoothoot:  return "Hoothoot"
        case .caterpie:  return "Caterpie"
        case .metapod:   return "Metapod"
        case .exeggcute: return "Exeggcute"
        case .onix:      return "Onix"
        case .magby:     return "Magby"
        case .machop:    return "Machop"
        case .ponyta:    return "Ponyta"
        case .geodude:   return "Geodude"
        case .psyduck:   return "Psyduck"
        case .staryu:    return "Staryu"
        case .poliwag:   return "Poliwag"
        case .slowpoke:  return "Slowpoke"
        case .sunkern:   return "Sunkern"
        case .magnemite: return "Magnemite"
        case .elekid:    return "Elekid"
        case .murkrow:   return "Murkrow"
        case .gastly:    return "Gastly"
        case .smoochum:  return "Smoochum"
        case .zubat:     return "Zubat"
        case .dratini:   return "Dratini"
        case .shellder:  return "Shellder"
        case .krabby:    return "Krabby"
        case .tentacool: return "Tentacool"
        case .abra:      return "Abra"
        case .voltorb:   return "Voltorb"
        case .grimer:    return "Grimer"
        case .koffing:   return "Koffing"
        case .furret:    return "Furret"
        }
    }

    var pokedexNumber: Int {
        switch self {
        case .caterpie:  return 10
        case .metapod:   return 11
        case .ekans:     return 23
        case .jigglypuff: return 39
        case .zubat:     return 41
        case .geodude:   return 74
        case .ponyta:    return 77
        case .slowpoke:  return 79
        case .magnemite: return 81
        case .tentacool: return 72
        case .krabby:    return 98
        case .exeggcute: return 102
        case .grimer:    return 88
        case .gastly:    return 92
        case .onix:      return 95
        case .voltorb:   return 100
        case .koffing:   return 109
        case .dratini:   return 147
        case .rattata:   return 19
        case .meowth:    return 52
        case .psyduck:   return 54
        case .poliwag:   return 60
        case .abra:      return 63
        case .machop:    return 66
        case .bellsprout: return 69
        case .shellder:  return 90
        case .magikarp:  return 129
        case .pikachu:   return 25
        case .sunkern:   return 191
        case .natu:      return 177
        case .murkrow:   return 198
        case .hoothoot:  return 163
        case .furret:    return 162
        case .elekid:    return 239
        case .magby:     return 240
        case .smoochum:  return 238
        case .staryu:    return 120
        }
    }

    /// EXP needed to reach a given level (Medium Fast: n³)
    static func expForLevel(_ level: Int) -> Int {
        guard level > 1 else { return 0 }
        return level * level * level
    }

    // MARK: Sprite asset names (namespace-prefixed for Assets.xcassets/Sprites/)
    var spriteName: String  { "Sprites/\(rawValue)_static" }
    var walkFrame0: String  { "Sprites/\(rawValue)_walk_0" }
    var walkFrame1: String  { "Sprites/\(rawValue)_walk_1" }

    // MARK: Starter choices shown on first launch
    static let starterChoices: [PokemonSpecies] = [
        .pikachu, .rattata, .jigglypuff, .bellsprout, .hoothoot, .natu
    ]
}
