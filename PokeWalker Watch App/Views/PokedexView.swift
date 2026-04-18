import SwiftUI

// MARK: - PokedexView
//
// Slot 3 of the walker menu. Shows all species sorted by Pokédex number.
// Left button → back to menu (from list) or back to list (from detail).
// Center button → open detail (from list) or back to list (from detail).

struct PokedexView: View {

    @EnvironmentObject var gsm: GameStateManager

    let onBack: () -> Void
    @Binding var buttonEvent: GameButton?

    @State private var selectedIndex: Int = 0
    @State private var detailSpecies: PokemonSpecies? = nil

    private var caughtSpeciesIDs: Set<String> {
        Set(gsm.state.allCaughtPokemon.map { $0.species.rawValue })
    }

    // MARK: - Sorted species list

    private let allSpecies: [PokemonSpecies] = {
        Pokedex.all.values.sorted { $0.pokedexNumber < $1.pokedexNumber }
    }()

    // MARK: - Body

    var body: some View {
        ZStack {
            Color.lcdBg
            if let species = detailSpecies {
                detailContent(species)
            } else {
                listContent
            }
        }
        .onChange(of: buttonEvent) { _, event in
            guard let event else { return }
            buttonEvent = nil
            handleButton(event)
        }
    }

    // MARK: - List

    private var listContent: some View {
        CrownSelector(count: allSpecies.count, selectedIndex: $selectedIndex) {
            windowedList(count: allSpecies.count) { i in
                dexRow(species: allSpecies[i], isSelected: i == selectedIndex)
            }
        }
    }

    private func dexRow(species: PokemonSpecies, isSelected: Bool) -> some View {
        let isCaught = caughtSpeciesIDs.contains(species.rawValue)
        return HStack(spacing: 4) {
            PixelSpriteView(
                imageName: species.spriteName,
                width: SpriteConstants.smallWidth,
                height: SpriteConstants.smallHeight
            )

            VStack(alignment: .leading, spacing: 2) {
                HStack(spacing: 3) {
                    Text(species.displayName.uppercased())
                        .pixelFont(size: 5)
                        .foregroundColor(isSelected ? .lcdInk : .lcdDim)
                    if isCaught {
                        Image("UI/pokeball_caught")
                            .interpolation(.none)
                            .resizable()
                            .frame(width: 8, height: 8)
                            .grayscale(1.0)
                    }
                }
                Text("#\(String(format: "%03d", species.pokedexNumber))")
                    .pixelFont(size: 5)
                    .foregroundColor(.lcdDim)
            }

            if species.isLegendary {
                Spacer()
                Text("*")
                    .pixelFont(size: 5)
                    .foregroundColor(.walkerRare)
            } else {
                Spacer()
            }
        }
        .padding(.horizontal, 6)
    }

    // MARK: - Detail

    private func detailContent(_ species: PokemonSpecies) -> some View {
        ScrollView(.vertical, showsIndicators: false) {
            VStack(alignment: .leading, spacing: 5) {

                // Header: sprite + name/number
                HStack(alignment: .center, spacing: 6) {
                    PixelSpriteView(
                        imageName: species.spriteName,
                        width: SpriteConstants.smallWidth,
                        height: SpriteConstants.smallHeight
                    )
                    VStack(alignment: .leading, spacing: 2) {
                        Text(species.displayName.uppercased())
                            .pixelFont(size: 7)
                            .foregroundColor(.lcdInk)
                        Text("#\(String(format: "%03d", species.pokedexNumber))")
                            .pixelFont(size: 6)
                            .foregroundColor(.lcdDim)
                    }
                }
                .padding(.top, 4)
                .padding(.horizontal, 6)

                Rectangle()
                    .fill(Color.lcdLine)
                    .frame(height: 1)
                    .padding(.horizontal, 6)

                // Obtain methods
                VStack(alignment: .leading, spacing: 4) {
                    ForEach(obtainMethods(for: species), id: \.self) { line in
                        Text("• \(line)")
                            .pixelFont(size: 5)
                            .foregroundColor(.lcdInk)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                }
                .padding(.horizontal, 6)
                .padding(.bottom, 6)
            }
        }
    }

    // MARK: - Obtain methods

    private func obtainMethods(for species: PokemonSpecies) -> [String] {
        var lines: [String] = []

        // Starter
        if species.isStarter {
            lines.append("STARTER POKEMON")
        }

        // Wild encounters on roads
        let roadLines = species.roads
            .sorted { roadName($0.key) < roadName($1.key) }
            .map { (roadID, rarity) in "\(roadName(roadID).uppercased()) (\(rarityLabel(rarity)))" }
        lines.append(contentsOf: roadLines)

        // Evolution predecessors
        for (from, condition) in predecessors(of: species) {
            switch condition {
            case .level(let lvl):
                lines.append("EVOLVE \(from.displayName.uppercased()) AT LV\(lvl)")
            case .item(let item):
                lines.append("EVOLVE \(from.displayName.uppercased()) W/ \(item.displayName.uppercased())")
            }
        }

        if lines.isEmpty {
            lines.append("UNKNOWN")
        }

        return lines
    }

    private func predecessors(of species: PokemonSpecies) -> [(from: PokemonSpecies, condition: EvolutionCondition)] {
        var result: [(from: PokemonSpecies, condition: EvolutionCondition)] = []
        let sorted = Pokedex.all.values.sorted { $0.pokedexNumber < $1.pokedexNumber }
        for s in sorted {
            if let evo = s.evolution, evo.into == species {
                result.append((from: s, condition: evo.condition))
            }
            for branch in s.branchEvolutions where branch.into == species {
                result.append((from: s, condition: .item(branch.stone)))
            }
        }
        return result
    }

    private func roadName(_ id: RoadID) -> String {
        Road.all.first { $0.id == id }?.name ?? id.rawValue
    }

    private func rarityLabel(_ rarity: Rarity) -> String {
        switch rarity {
        case .veryCommon: return "COMMON"
        case .common:     return "UNCOMMON"
        case .rare:       return "RARE"
        case .legendary:  return "LEGEND."
        }
    }

    // MARK: - Windowed list (mirrors TeamView pattern)

    private func windowedList<Row: View>(count: Int, @ViewBuilder row: @escaping (Int) -> Row) -> some View {
        let rowHeight: CGFloat = 44
        let safeIndex = max(0, min(selectedIndex, count - 1))
        let prev = safeIndex > 0         ? safeIndex - 1 : nil
        let next = safeIndex < count - 1 ? safeIndex + 1 : nil

        return VStack(spacing: 0) {
            Spacer()
            Group {
                if let p = prev {
                    row(p).frame(height: rowHeight).opacity(0.45)
                } else {
                    Color.clear.frame(height: rowHeight)
                }
            }
            Divider().background(Color.lcdLine.opacity(0.4)).padding(.horizontal, 6)
            row(safeIndex)
                .frame(height: rowHeight)
                .background(Color.lcdInk.opacity(0.12))
            Divider().background(Color.lcdLine.opacity(0.4)).padding(.horizontal, 6)
            Group {
                if let n = next {
                    row(n).frame(height: rowHeight).opacity(0.45)
                } else {
                    Color.clear.frame(height: rowHeight)
                }
            }
            Spacer()
        }
    }

    // MARK: - Button handling

    private func handleButton(_ event: GameButton) {
        switch event {
        case .left:
            if detailSpecies != nil {
                detailSpecies = nil
            } else {
                onBack()
            }
        case .center:
            if detailSpecies != nil {
                detailSpecies = nil
            } else {
                guard !allSpecies.isEmpty else { return }
                detailSpecies = allSpecies[max(0, min(selectedIndex, allSpecies.count - 1))]
            }
        case .right, .centerLong:
            break
        }
    }
}
