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

    /// Apply EXP; returns true if levelled up. Overflow XP carries into the new level.
    @discardableResult
    mutating func applyExp(_ amount: Int) -> Bool {
        exp += amount
        if exp >= expForNextLevel && level < GameConstants.maxLevel {
            level += 1
            // exp retains overflow naturally; expForCurrentLevel now equals old expForNextLevel
            return true
        }
        return false
    }

    // MARK: - Watt bonus

    /// Extra watt yield modifier based on happiness (0.75–1.25×)
    var wattModifier: Double {
        switch happiness {
        case GameConstants.happinessTierHigh...:                                    return 1.25
        case GameConstants.happinessTierMedHigh..<GameConstants.happinessTierHigh:  return 1.10
        case GameConstants.happinessTierMid..<GameConstants.happinessTierMedHigh:   return 1.00
        case GameConstants.happinessTierLow..<GameConstants.happinessTierMid:       return 0.90
        default:                                                                     return 0.75
        }
    }

    // MARK: - Evolution helpers

    /// True if this pokemon can evolve by reaching its current level.
    func canEvolveByLevel() -> Bool {
        guard let evo = species.evolution, case .level(let lvl) = evo.condition else { return false }
        return level >= lvl
    }

    /// Returns the possible evolutions when using the given item.
    /// Returns a single-element array for normal stone/cable evolutions,
    /// a three-element array for Eevee, or empty if the item doesn't apply.
    func possibleEvolutionsWithItem(_ item: Item) -> [PokemonSpecies] {
        if species == .eevee {
            return species.eeveeEvolutions
                .filter { $0.stone == item }
                .map { $0.into }
        }
        if let evo = species.evolution,
           case .item(let required) = evo.condition,
           required == item {
            return [evo.into]
        }
        return []
    }
}
