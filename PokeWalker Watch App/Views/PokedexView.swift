import SwiftUI

// MARK: - DexTab

private enum DexTab { case pokemon, items }

// MARK: - PokedexView
//
// Slot 3 of the walker menu. Two tabs:
//   DEX   — all species sorted by Pokédex number; center opens a "where to find" detail.
//   ITEMS — all obtainable items; center opens a "where to find" detail.
//
// Left button → back to menu (from DEX list) or back to DEX list (from ITEMS list) or back to list (from detail).
// Right button → DEX list → ITEMS list.
// Center button → open detail (from list) or back to list (from detail).

struct PokedexView: View {

    @EnvironmentObject var gsm: GameStateManager

    let onBack: () -> Void
    @Binding var buttonEvent: GameButton?

    @State private var tab: DexTab = .pokemon
    @State private var selectedIndex: Int = 0
    @State private var detailSpecies: PokemonSpecies? = nil
    @State private var detailItem: Item? = nil

    private var caughtSpeciesIDs: Set<String> {
        Set(gsm.state.allCaughtPokemon.map { $0.species.rawValue })
    }

    // MARK: - Sorted data

    private let allSpecies: [PokemonSpecies] = {
        Pokedex.all.values.sorted { $0.pokedexNumber < $1.pokedexNumber }
    }()

    private let allItems: [Item] = Item.all

    private var currentCount: Int {
        tab == .pokemon ? allSpecies.count : allItems.count
    }

    // MARK: - Body

    var body: some View {
        ZStack {
            Color.lcdBg
            if let species = detailSpecies {
                pokemonDetailContent(species)
            } else if let item = detailItem {
                itemDetailContent(item)
            } else {
                tabListContent
            }
        }
        .onChange(of: buttonEvent) { _, event in
            guard let event else { return }
            buttonEvent = nil
            handleButton(event)
        }
    }

    // MARK: - Tab list dispatcher

    @ViewBuilder
    private var tabListContent: some View {
        if tab == .pokemon {
            pokemonListContent
        } else {
            itemsListContent
        }
    }

    // MARK: - Pokémon list

    private var pokemonListContent: some View {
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

    // MARK: - Items list

    private var itemsListContent: some View {
        CrownSelector(count: allItems.count, selectedIndex: $selectedIndex) {
            windowedList(count: allItems.count) { i in
                itemRow(item: allItems[i], isSelected: i == selectedIndex)
            }
        }
    }

    private func itemRow(item: Item, isSelected: Bool) -> some View {
        HStack(spacing: 4) {
            Image(item.spriteName)
                .interpolation(.none)
                .resizable()
                .scaledToFit()
                .frame(width: SpriteConstants.smallWidth, height: SpriteConstants.smallHeight)
                .grayscale(1.0)
                .blendMode(.multiply)

            VStack(alignment: .leading, spacing: 2) {
                Text(item.displayName.uppercased())
                    .pixelFont(size: 5)
                    .foregroundColor(isSelected ? .lcdInk : .lcdDim)
                Text(item.effectDescription)
                    .pixelFont(size: 5)
                    .foregroundColor(.lcdDim)
            }
            Spacer()
        }
        .padding(.horizontal, 6)
    }

    // MARK: - Pokémon detail

    private func pokemonDetailContent(_ species: PokemonSpecies) -> some View {
        ScrollView(.vertical, showsIndicators: false) {
            VStack(alignment: .leading, spacing: 5) {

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

                VStack(alignment: .leading, spacing: 4) {
                    ForEach(obtainMethodsForPokemon(species), id: \.self) { line in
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

    // MARK: - Item detail

    private func itemDetailContent(_ item: Item) -> some View {
        ScrollView(.vertical, showsIndicators: false) {
            VStack(alignment: .leading, spacing: 5) {

                HStack(alignment: .center, spacing: 8) {
                    Image(item.spriteName)
                        .interpolation(.none)
                        .resizable()
                        .scaledToFit()
                        .frame(width: SpriteConstants.smallWidth, height: SpriteConstants.smallHeight)
                        .grayscale(1.0)
                        .blendMode(.multiply)
                    VStack(alignment: .leading, spacing: 2) {
                        Text(item.displayName.uppercased())
                            .pixelFont(size: 7)
                            .foregroundColor(.lcdInk)
                        Text(item.effectDescription)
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

                VStack(alignment: .leading, spacing: 4) {
                    ForEach(obtainMethodsForItem(item), id: \.self) { line in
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

    // MARK: - Obtain methods (Pokémon)

    private func obtainMethodsForPokemon(_ species: PokemonSpecies) -> [String] {
        var lines: [String] = []

        if species.isStarter {
            lines.append("STARTER POKEMON")
        }

        let roadLines = species.roads
            .sorted { roadName($0.key) < roadName($1.key) }
            .map { (roadID, rarity) in "\(roadName(roadID).uppercased()) (\(rarityLabel(rarity)))" }
        lines.append(contentsOf: roadLines)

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

    // MARK: - Obtain methods (Item)

    private func obtainMethodsForItem(_ item: Item) -> [String] {
        let roads = Road.all.filter { item.roadDrops[$0.id] != nil }
        if roads.isEmpty { return ["UNKNOWN"] }
        return roads.map { $0.name.uppercased() }
    }

    // MARK: - Helpers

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
        // In a detail view: left/center always go back to the list
        if detailSpecies != nil || detailItem != nil {
            switch event {
            case .left, .center:
                detailSpecies = nil
                detailItem = nil
            default:
                break
            }
            return
        }

        // In list view
        switch event {
        case .left:
            if tab == .items {
                tab = .pokemon
                selectedIndex = 0
            } else {
                onBack()
            }

        case .right:
            if tab == .pokemon {
                tab = .items
                selectedIndex = 0
            }

        case .center:
            if tab == .pokemon {
                guard !allSpecies.isEmpty else { return }
                detailSpecies = allSpecies[max(0, min(selectedIndex, allSpecies.count - 1))]
            } else {
                guard !allItems.isEmpty else { return }
                detailItem = allItems[max(0, min(selectedIndex, allItems.count - 1))]
            }

        case .centerLong:
            break
        }
    }
}
