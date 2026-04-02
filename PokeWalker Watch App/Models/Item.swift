import Foundation

enum Item: String, Codable, CaseIterable, Identifiable {
    case potion
    case superPotion
    case antidote
    case awakening
    case paralyzeHeal
    case burnHeal
    case iceBerry
    case oran
    case pecha
    case chesto
    case lum
    case sitrus
    case razorClaw
    case kingsRock
    case nugget
    case stardust
    case tinymushroom
    case bigMushroom
    case pearl
    case bigPearl

    var id: String { rawValue }

    var displayName: String {
        switch self {
        case .potion:        return "Potion"
        case .superPotion:   return "Super Potion"
        case .antidote:      return "Antidote"
        case .awakening:     return "Awakening"
        case .paralyzeHeal:  return "Paralyze Heal"
        case .burnHeal:      return "Burn Heal"
        case .iceBerry:      return "Ice Berry"
        case .oran:          return "Oran Berry"
        case .pecha:         return "Pecha Berry"
        case .chesto:        return "Chesto Berry"
        case .lum:           return "Lum Berry"
        case .sitrus:        return "Sitrus Berry"
        case .razorClaw:     return "Razor Claw"
        case .kingsRock:     return "King's Rock"
        case .nugget:        return "Nugget"
        case .stardust:      return "Stardust"
        case .tinymushroom:  return "Tiny Mushroom"
        case .bigMushroom:   return "Big Mushroom"
        case .pearl:         return "Pearl"
        case .bigPearl:      return "Big Pearl"
        }
    }

    var symbol: String {
        switch self {
        case .potion, .superPotion:                  return "💊"
        case .antidote, .paralyzeHeal, .burnHeal, .iceBerry: return "🩹"
        case .awakening:                             return "☕"
        case .oran, .pecha, .chesto, .lum, .sitrus: return "🫐"
        case .razorClaw, .kingsRock:                 return "💎"
        case .nugget:                                return "🥇"
        case .stardust:                              return "✨"
        case .tinymushroom, .bigMushroom:            return "🍄"
        case .pearl, .bigPearl:                      return "🪩"
        }
    }
}

// MARK: - Route item pools

extension Item {
    static let refreshingFieldPool: [Item] = [.potion, .antidote, .oran, .pecha, .tinymushroom]
    static let noisyForestPool: [Item]     = [.antidote, .awakening, .pecha, .lum, .tinymushroom]
    static let ruggedRoadPool: [Item]      = [.superPotion, .burnHeal, .chesto, .stardust]
    static let beautifulBeachPool: [Item]  = [.superPotion, .antidote, .sitrus, .pearl, .stardust]
    static let suburbanAreaPool: [Item]    = [.superPotion, .paralyzeHeal, .lum, .kingsRock]
    static let dimCavePool: [Item]         = [.superPotion, .awakening, .chesto, .razorClaw, .stardust]
    static let blueLakePool: [Item]        = [.superPotion, .sitrus, .pearl, .bigPearl, .kingsRock]
    static let townOutskirtsPool: [Item]   = [.superPotion, .lum, .nugget, .razorClaw, .bigMushroom]
}
