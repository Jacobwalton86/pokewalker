import Foundation

struct WalkerPokemon: Codable, Identifiable, Equatable {
    var id: UUID
    var species: PokemonSpecies
    var level: Int
    var exp: Int
    var happiness: Int      // 0–255; affects watt bonus

    init(species: PokemonSpecies, level: Int = 5, happiness: Int = 70) {
        self.id = UUID()
        self.species = species
        self.level = level
        self.exp = PokemonSpecies.expForLevel(level)
        self.happiness = happiness
    }

    // MARK: - EXP helpers

    var expForCurrentLevel: Int { PokemonSpecies.expForLevel(level) }
    var expForNextLevel: Int    { PokemonSpecies.expForLevel(level + 1) }

    /// Progress 0.0–1.0 within the current level
    var levelProgress: Double {
        let needed = expForNextLevel - expForCurrentLevel
        let earned = exp - expForCurrentLevel
        guard needed > 0 else { return 1.0 }
        return Double(earned) / Double(needed)
    }

    /// Apply accumulated step EXP; returns true if levelled up (max +1 level/session)
    @discardableResult
    mutating func applyExp(_ amount: Int) -> Bool {
        let targetExp = min(exp + amount, expForNextLevel)
        exp = targetExp
        if exp >= expForNextLevel && level < 100 {
            level += 1
            return true
        }
        return false
    }

    // MARK: - Watt bonus

    /// Extra watt yield modifier based on happiness (0.75–1.25×)
    var wattModifier: Double {
        switch happiness {
        case 200...: return 1.25
        case 150..<200: return 1.10
        case 100..<150: return 1.0
        case 50..<100:  return 0.90
        default:        return 0.75
        }
    }
}
