import Foundation

// MARK: - Rarity

enum Rarity: String, Codable, CaseIterable {
    case veryCommon
    case common
    case rare
    case legendary   // never in normal weighted roll; special check only
}

// MARK: - Evolution condition

enum EvolutionCondition: Codable, Equatable {
    case level(Int)
    case item(Item)
}

// MARK: - PokemonSpecies

enum PokemonSpecies: String, Codable, CaseIterable, Identifiable {

    // Gen 1 — #001–151
    case bulbasaur, ivysaur, venusaur
    case charmander, charmeleon, charizard
    case squirtle, wartortle, blastoise
    case caterpie, metapod, butterfree
    case weedle, kakuna, beedrill
    case pidgey, pidgeotto, pidgeot
    case rattata, raticate
    case spearow, fearow
    case ekans, arbok
    case pikachu, raichu
    case sandshrew, sandslash
    case nidoranf, nidorina, nidoqueen
    case nidoranm, nidorino, nidoking
    case clefairy, clefable
    case vulpix, ninetales
    case jigglypuff, wigglytuff
    case zubat, golbat
    case oddish, gloom, vileplume
    case paras, parasect
    case venonat, venomoth
    case diglett, dugtrio
    case meowth, persian
    case psyduck, golduck
    case mankey, primeape
    case growlithe, arcanine
    case poliwag, poliwhirl, poliwrath
    case abra, kadabra, alakazam
    case machop, machoke, machamp
    case bellsprout, weepinbell, victreebel
    case tentacool, tentacruel
    case geodude, graveler, golem
    case ponyta, rapidash
    case slowpoke, slowbro
    case magnemite, magneton
    case farfetchd
    case doduo, dodrio
    case seel, dewgong
    case grimer, muk
    case shellder, cloyster
    case gastly, haunter, gengar
    case onix
    case drowzee, hypno
    case krabby, kingler
    case voltorb, electrode
    case exeggcute, exeggutor
    case cubone, marowak
    case hitmonlee, hitmonchan
    case lickitung
    case koffing, weezing
    case rhyhorn, rhydon
    case chansey
    case tangela
    case kangaskhan
    case horsea, seadra
    case goldeen, seaking
    case staryu, starmie
    case mrmime
    case scyther
    case jynx
    case electabuzz
    case magmar
    case pinsir
    case tauros
    case magikarp, gyarados
    case lapras
    case ditto
    case eevee, vaporeon, jolteon, flareon
    case porygon
    case omanyte, omastar
    case kabuto, kabutops
    case aerodactyl
    case snorlax
    case articuno, zapdos, moltres
    case dratini, dragonair, dragonite
    case mewtwo
    case mew

    var id: String { rawValue }

    // MARK: - Pokédex number

    var pokedexNumber: Int {
        switch self {
        case .bulbasaur:   return 1
        case .ivysaur:     return 2
        case .venusaur:    return 3
        case .charmander:  return 4
        case .charmeleon:  return 5
        case .charizard:   return 6
        case .squirtle:    return 7
        case .wartortle:   return 8
        case .blastoise:   return 9
        case .caterpie:    return 10
        case .metapod:     return 11
        case .butterfree:  return 12
        case .weedle:      return 13
        case .kakuna:      return 14
        case .beedrill:    return 15
        case .pidgey:      return 16
        case .pidgeotto:   return 17
        case .pidgeot:     return 18
        case .rattata:     return 19
        case .raticate:    return 20
        case .spearow:     return 21
        case .fearow:      return 22
        case .ekans:       return 23
        case .arbok:       return 24
        case .pikachu:     return 25
        case .raichu:      return 26
        case .sandshrew:   return 27
        case .sandslash:   return 28
        case .nidoranf:    return 29
        case .nidorina:    return 30
        case .nidoqueen:   return 31
        case .nidoranm:    return 32
        case .nidorino:    return 33
        case .nidoking:    return 34
        case .clefairy:    return 35
        case .clefable:    return 36
        case .vulpix:      return 37
        case .ninetales:   return 38
        case .jigglypuff:  return 39
        case .wigglytuff:  return 40
        case .zubat:       return 41
        case .golbat:      return 42
        case .oddish:      return 43
        case .gloom:       return 44
        case .vileplume:   return 45
        case .paras:       return 46
        case .parasect:    return 47
        case .venonat:     return 48
        case .venomoth:    return 49
        case .diglett:     return 50
        case .dugtrio:     return 51
        case .meowth:      return 52
        case .persian:     return 53
        case .psyduck:     return 54
        case .golduck:     return 55
        case .mankey:      return 56
        case .primeape:    return 57
        case .growlithe:   return 58
        case .arcanine:    return 59
        case .poliwag:     return 60
        case .poliwhirl:   return 61
        case .poliwrath:   return 62
        case .abra:        return 63
        case .kadabra:     return 64
        case .alakazam:    return 65
        case .machop:      return 66
        case .machoke:     return 67
        case .machamp:     return 68
        case .bellsprout:  return 69
        case .weepinbell:  return 70
        case .victreebel:  return 71
        case .tentacool:   return 72
        case .tentacruel:  return 73
        case .geodude:     return 74
        case .graveler:    return 75
        case .golem:       return 76
        case .ponyta:      return 77
        case .rapidash:    return 78
        case .slowpoke:    return 79
        case .slowbro:     return 80
        case .magnemite:   return 81
        case .magneton:    return 82
        case .farfetchd:   return 83
        case .doduo:       return 84
        case .dodrio:      return 85
        case .seel:        return 86
        case .dewgong:     return 87
        case .grimer:      return 88
        case .muk:         return 89
        case .shellder:    return 90
        case .cloyster:    return 91
        case .gastly:      return 92
        case .haunter:     return 93
        case .gengar:      return 94
        case .onix:        return 95
        case .drowzee:     return 96
        case .hypno:       return 97
        case .krabby:      return 98
        case .kingler:     return 99
        case .voltorb:     return 100
        case .electrode:   return 101
        case .exeggcute:   return 102
        case .exeggutor:   return 103
        case .cubone:      return 104
        case .marowak:     return 105
        case .hitmonlee:   return 106
        case .hitmonchan:  return 107
        case .lickitung:   return 108
        case .koffing:     return 109
        case .weezing:     return 110
        case .rhyhorn:     return 111
        case .rhydon:      return 112
        case .chansey:     return 113
        case .tangela:     return 114
        case .kangaskhan:  return 115
        case .horsea:      return 116
        case .seadra:      return 117
        case .goldeen:     return 118
        case .seaking:     return 119
        case .staryu:      return 120
        case .starmie:     return 121
        case .mrmime:      return 122
        case .scyther:     return 123
        case .jynx:        return 124
        case .electabuzz:  return 125
        case .magmar:      return 126
        case .pinsir:      return 127
        case .tauros:      return 128
        case .magikarp:    return 129
        case .gyarados:    return 130
        case .lapras:      return 131
        case .ditto:       return 132
        case .eevee:       return 133
        case .vaporeon:    return 134
        case .jolteon:     return 135
        case .flareon:     return 136
        case .porygon:     return 137
        case .omanyte:     return 138
        case .omastar:     return 139
        case .kabuto:      return 140
        case .kabutops:    return 141
        case .aerodactyl:  return 142
        case .snorlax:     return 143
        case .articuno:    return 144
        case .zapdos:      return 145
        case .moltres:     return 146
        case .dratini:     return 147
        case .dragonair:   return 148
        case .dragonite:   return 149
        case .mewtwo:      return 150
        case .mew:         return 151
        }
    }

    // MARK: - Display name

    var displayName: String {
        switch self {
        case .nidoranf:  return "Nidoran♀"
        case .nidoranm:  return "Nidoran♂"
        case .farfetchd: return "Farfetch'd"
        case .mrmime:    return "Mr. Mime"
        default:
            return rawValue.prefix(1).uppercased() + rawValue.dropFirst()
        }
    }

    // MARK: - Sprite asset names (number-based, matching downloaded imagesets)

    var spriteName: String  { String(format: "Sprites/%03d_static", pokedexNumber) }
    var walkFrame0: String  { String(format: "Sprites/%03d_walk_0",  pokedexNumber) }
    var walkFrame1: String  { String(format: "Sprites/%03d_walk_1",  pokedexNumber) }

    // MARK: - Legendary flag

    var isLegendary: Bool {
        switch self {
        case .articuno, .zapdos, .moltres, .mewtwo, .mew: return true
        default: return false
        }
    }

    // MARK: - EXP formula (Medium Fast: n³)

    static func expForLevel(_ level: Int) -> Int {
        guard level > 1 else { return 0 }
        return level * level * level
    }

    // MARK: - Starter choices

    static let starterChoices: [PokemonSpecies] = [.bulbasaur, .charmander, .squirtle]

    // MARK: - Evolution

    /// Single evolution path (nil for Eevee — handled separately).
    var evolution: (into: PokemonSpecies, condition: EvolutionCondition)? {
        switch self {
        // ── Starters ──────────────────────────────────────────
        case .bulbasaur:    return (.ivysaur,    .level(16))
        case .ivysaur:      return (.venusaur,   .level(32))
        case .charmander:   return (.charmeleon, .level(16))
        case .charmeleon:   return (.charizard,  .level(36))
        case .squirtle:     return (.wartortle,  .level(16))
        case .wartortle:    return (.blastoise,  .level(36))
        // ── Bug line ──────────────────────────────────────────
        case .caterpie:     return (.metapod,    .level(7))
        case .metapod:      return (.butterfree, .level(10))
        case .weedle:       return (.kakuna,     .level(7))
        case .kakuna:       return (.beedrill,   .level(10))
        // ── Bird line ─────────────────────────────────────────
        case .pidgey:       return (.pidgeotto,  .level(18))
        case .pidgeotto:    return (.pidgeot,    .level(36))
        // ── Rodents ───────────────────────────────────────────
        case .rattata:      return (.raticate,   .level(20))
        case .spearow:      return (.fearow,     .level(20))
        // ── Poison ────────────────────────────────────────────
        case .ekans:        return (.arbok,      .level(22))
        // ── Electric (stone) ──────────────────────────────────
        case .pikachu:      return (.raichu,     .item(.thunderstone))
        // ── Ground ────────────────────────────────────────────
        case .sandshrew:    return (.sandslash,  .level(22))
        // ── Nidoran ───────────────────────────────────────────
        case .nidoranf:     return (.nidorina,   .level(16))
        case .nidorina:     return (.nidoqueen,  .item(.moonstone))
        case .nidoranm:     return (.nidorino,   .level(16))
        case .nidorino:     return (.nidoking,   .item(.moonstone))
        // ── Fairy/Normal (stone) ──────────────────────────────
        case .clefairy:     return (.clefable,   .item(.moonstone))
        case .vulpix:       return (.ninetales,  .item(.firestone))
        case .jigglypuff:   return (.wigglytuff, .item(.moonstone))
        // ── Poison bat ────────────────────────────────────────
        case .zubat:        return (.golbat,     .level(22))
        // ── Grass (stone) ─────────────────────────────────────
        case .oddish:       return (.gloom,      .level(21))
        case .gloom:        return (.vileplume,  .item(.leafstone))
        // ── Bug/Grass ─────────────────────────────────────────
        case .paras:        return (.parasect,   .level(24))
        case .venonat:      return (.venomoth,   .level(31))
        // ── Ground ────────────────────────────────────────────
        case .diglett:      return (.dugtrio,    .level(26))
        // ── Normal ────────────────────────────────────────────
        case .meowth:       return (.persian,    .level(28))
        // ── Water/Psychic ─────────────────────────────────────
        case .psyduck:      return (.golduck,    .level(33))
        case .mankey:       return (.primeape,   .level(28))
        case .growlithe:    return (.arcanine,   .item(.firestone))
        // ── Water ─────────────────────────────────────────────
        case .poliwag:      return (.poliwhirl,  .level(25))
        case .poliwhirl:    return (.poliwrath,  .item(.waterstone))
        // ── Psychic (trade → Link Cable) ──────────────────────
        case .abra:         return (.kadabra,    .level(16))
        case .kadabra:      return (.alakazam,   .item(.linkCable))
        // ── Fighting (trade → Link Cable) ─────────────────────
        case .machop:       return (.machoke,    .level(28))
        case .machoke:      return (.machamp,    .item(.linkCable))
        // ── Grass (stone) ─────────────────────────────────────
        case .bellsprout:   return (.weepinbell, .level(21))
        case .weepinbell:   return (.victreebel, .item(.leafstone))
        // ── Water/Poison ──────────────────────────────────────
        case .tentacool:    return (.tentacruel, .level(30))
        // ── Rock (trade → Link Cable) ─────────────────────────
        case .geodude:      return (.graveler,   .level(25))
        case .graveler:     return (.golem,      .item(.linkCable))
        // ── Fire ──────────────────────────────────────────────
        case .ponyta:       return (.rapidash,   .level(40))
        // ── Water/Psychic ─────────────────────────────────────
        case .slowpoke:     return (.slowbro,    .level(37))
        // ── Electric ──────────────────────────────────────────
        case .magnemite:    return (.magneton,   .level(30))
        // ── Water ─────────────────────────────────────────────
        case .doduo:        return (.dodrio,     .level(31))
        case .seel:         return (.dewgong,    .level(34))
        // ── Poison ────────────────────────────────────────────
        case .grimer:       return (.muk,        .level(38))
        case .shellder:     return (.cloyster,   .item(.waterstone))
        // ── Ghost (trade → Link Cable) ────────────────────────
        case .gastly:       return (.haunter,    .level(25))
        case .haunter:      return (.gengar,     .item(.linkCable))
        // ── Psychic ───────────────────────────────────────────
        case .drowzee:      return (.hypno,      .level(26))
        // ── Water ─────────────────────────────────────────────
        case .krabby:       return (.kingler,    .level(28))
        // ── Electric ──────────────────────────────────────────
        case .voltorb:      return (.electrode,  .level(30))
        // ── Grass (stone) ─────────────────────────────────────
        case .exeggcute:    return (.exeggutor,  .item(.leafstone))
        // ── Ground ────────────────────────────────────────────
        case .cubone:       return (.marowak,    .level(28))
        // ── Poison ────────────────────────────────────────────
        case .koffing:      return (.weezing,    .level(35))
        // ── Rock/Ground ───────────────────────────────────────
        case .rhyhorn:      return (.rhydon,     .level(42))
        // ── Water ─────────────────────────────────────────────
        case .horsea:       return (.seadra,     .level(32))
        case .goldeen:      return (.seaking,    .level(33))
        case .staryu:       return (.starmie,    .item(.waterstone))
        // ── Water ─────────────────────────────────────────────
        case .magikarp:     return (.gyarados,   .level(20))
        // ── Fossil ────────────────────────────────────────────
        case .omanyte:      return (.omastar,    .level(40))
        case .kabuto:       return (.kabutops,   .level(40))
        // ── Dragon ────────────────────────────────────────────
        case .dratini:      return (.dragonair,  .level(30))
        case .dragonair:    return (.dragonite,  .level(55))
        // ── All others have no evolution ──────────────────────
        default:            return nil
        }
    }

    /// Eevee-specific: three possible evolutions via stones.
    var eeveeEvolutions: [(into: PokemonSpecies, stone: Item)] {
        guard self == .eevee else { return [] }
        return [
            (.vaporeon, .waterstone),
            (.jolteon,  .thunderstone),
            (.flareon,  .firestone),
        ]
    }
}
