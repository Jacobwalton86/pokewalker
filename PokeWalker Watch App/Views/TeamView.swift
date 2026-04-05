import SwiftUI

private enum TeamTab { case team, bag }

// MARK: - Crown Selector
// Must be its own struct (not inline modifiers on a parent container) so the
// crown sequencer can attach to a stable, concrete view identity.
// Content is generic (not AnyView) to preserve that identity — type erasure
// via AnyView is what causes "Crown Sequencer set up without a view property".

private struct CrownSelector<Content: View>: View {
    let count: Int
    @Binding var selectedIndex: Int
    @ViewBuilder let content: () -> Content

    @State private var crownValue: Double = 0

    var body: some View {
        content()
            .focusable()
            .digitalCrownRotation(
                $crownValue,
                from: 0,
                through: Double(max(count - 1, 0)),
                by: 1,
                sensitivity: .medium,
                isContinuous: false,
                isHapticFeedbackEnabled: true
            )
            .onChange(of: crownValue) { _, val in
                guard count > 0 else { return }
                selectedIndex = min(max(Int(val.rounded()), 0), count - 1)
            }
            .onChange(of: selectedIndex) { _, idx in
                if Int(crownValue.rounded()) != idx {
                    crownValue = Double(idx)
                }
            }
    }
}

// MARK: - TeamView

struct TeamView: View {

    @EnvironmentObject var gsm: GameStateManager
    let onBack: () -> Void
    let onPokemonSelected: () -> Void  // navigates to walk screen after switching
    @Binding var buttonEvent: GameButton?

    var onEvolution: (PokemonSpecies, PokemonSpecies) -> Void = { _, _ in }
    var onEeveeChoice: ([PokemonSpecies], Item) -> Void = { _, _ in }

    @State private var tab: TeamTab = .team
    @State private var selectedIndex: Int = 0
    @State private var statusMessage: String? = nil
    @State private var confirmRelease = false
    @State private var releaseOptionIndex: Int = 0   // 0 = NO, 1 = YES
    @State private var skipNextCenter = false

    // MARK: - Derived data

    private var sortedTeam: [WalkerPokemon] {
        gsm.state.allCaughtPokemon.sorted { $0.species.pokedexNumber < $1.species.pokedexNumber }
    }

    private var groupedBag: [(item: Item, count: Int)] {
        var result: [(item: Item, count: Int)] = []
        for item in gsm.state.bag {
            if let idx = result.firstIndex(where: { $0.item == item }) {
                result[idx].count += 1
            } else {
                result.append((item: item, count: 1))
            }
        }
        return result
    }

    private var currentCount: Int {
        tab == .team ? sortedTeam.count : groupedBag.count
    }

    // MARK: - Body

    var body: some View {
        ZStack {
            Color.lcdBg

            VStack(spacing: 0) {
                tabHeader
                    .padding(.top, 5)
                    .padding(.horizontal, 6)

                Rectangle()
                    .fill(Color.lcdLine.opacity(0.4))
                    .frame(height: 1)

                if confirmRelease {
                    confirmReleaseView
                } else if let msg = statusMessage {
                    Spacer()
                    Text(msg)
                        .pixelFont(size: 7)
                        .foregroundColor(.lcdInk)
                    Spacer()
                } else if tab == .team {
                    teamContent
                } else {
                    bagContent
                }
            }
        }
        .onChange(of: buttonEvent) { _, event in
            guard let event else { return }
            buttonEvent = nil
            handleButton(event)
        }
    }

    // MARK: - Tab header

    private var tabHeader: some View {
        HStack(spacing: 0) {
            Text(tab == .bag ? "<" : " ")
                .font(.custom("PressStart2P-Regular", size: 6))
                .foregroundColor(.lcdInk)
                .frame(width: 14)
            Spacer()
            Text(tab == .team ? "TEAM" : "BAG")
                .pixelFont(size: 8)
                .foregroundColor(.lcdInk)
            Spacer()
            Text(tab == .team ? ">" : " ")
                .font(.custom("PressStart2P-Regular", size: 6))
                .foregroundColor(.lcdInk)
                .frame(width: 14)
        }
    }

    // MARK: - TEAM tab

    private var teamContent: some View {
        let team = sortedTeam
        return Group {
            if team.isEmpty {
                Spacer()
                Text("NONE YET")
                    .pixelFont(size: 7)
                    .foregroundColor(.lcdDim.opacity(0.6))
                Spacer()
            } else {
                CrownSelector(count: team.count, selectedIndex: $selectedIndex) {
                    windowedList(count: team.count) { i in
                        teamRow(pokemon: team[i], isSelected: i == selectedIndex)
                    }
                }
            }
        }
    }

    private func teamRow(pokemon: WalkerPokemon, isSelected: Bool) -> some View {
        HStack(spacing: 6) {
            Text(pokemon.id == gsm.state.activePokemon.id ? ">" : " ")
                .font(.custom("PressStart2P-Regular", size: 6))
                .foregroundColor(.lcdInk)
                .frame(width: 8)

            PixelSpriteView(imageName: pokemon.species.spriteName)
                .frame(width: 20, height: 18)

            VStack(alignment: .leading, spacing: 2) {
                HStack(spacing: 3) {
                    Text(pokemon.species.displayName.uppercased())
                        .pixelFont(size: 5)
                        .foregroundColor(isSelected ? .lcdInk : .lcdDim)
                    if pokemon.species.isLegendary {
                        Text("*")
                            .font(.custom("PressStart2P-Regular", size: 5))
                            .foregroundColor(.walkerRare)
                    }
                }
                Text("Lv\(pokemon.level)")
                    .pixelFont(size: 5)
                    .foregroundColor(.lcdDim)
            }
            Spacer()
        }
        .padding(.horizontal, 6)
    }

    // MARK: - Release confirm

    private var confirmReleaseView: some View {
        let team = sortedTeam
        let pokemon = selectedIndex < team.count ? team[selectedIndex] : nil
        let labels = ["NO", "YES"]
        return CrownSelector(count: 2, selectedIndex: $releaseOptionIndex) {
            VStack(spacing: 0) {
                Spacer()
                Text("RELEASE")
                    .pixelFont(size: 7)
                    .foregroundColor(.lcdInk)
                if let poke = pokemon {
                    Text(poke.species.displayName.uppercased() + "?")
                        .pixelFont(size: 6)
                        .foregroundColor(.lcdInk)
                        .padding(.top, 3)
                }
                Spacer()
                HStack(spacing: 18) {
                    ForEach(0..<2, id: \.self) { i in
                        Text(i == releaseOptionIndex ? "[\(labels[i])]" : labels[i])
                            .pixelFont(size: 6)
                            .foregroundColor(i == releaseOptionIndex ? .lcdInk : .lcdDim)
                    }
                }
                Spacer()
            }
        }
    }

    // MARK: - BAG tab

    private var bagContent: some View {
        let grouped = groupedBag
        return Group {
            if grouped.isEmpty {
                Spacer()
                Text("BAG EMPTY")
                    .pixelFont(size: 7)
                    .foregroundColor(.lcdDim.opacity(0.6))
                Spacer()
            } else {
                CrownSelector(count: grouped.count, selectedIndex: $selectedIndex) {
                    windowedList(count: grouped.count) { i in
                        bagRow(item: grouped[i].item, count: grouped[i].count, isSelected: i == selectedIndex)
                    }
                }
            }
        }
    }

    private func bagRow(item: Item, count: Int, isSelected: Bool) -> some View {
        HStack(spacing: 8) {
            Image(item.spriteName)
                .interpolation(.none)
                .resizable()
                .scaledToFit()
                .frame(width: 16, height: 16)
                .blendMode(.multiply)

            VStack(alignment: .leading, spacing: 2) {
                Text("\(item.displayName.uppercased()) \(count)x")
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

    // MARK: - Windowed list (no ScrollView — crown owned by CrownSelector)

    private func windowedList<Row: View>(count: Int, @ViewBuilder row: @escaping (Int) -> Row) -> some View {
        let rowHeight: CGFloat = 44
        let prev = selectedIndex > 0         ? selectedIndex - 1 : nil
        let next = selectedIndex < count - 1 ? selectedIndex + 1 : nil

        return VStack(spacing: 0) {
            Group {
                if let p = prev {
                    row(p).frame(height: rowHeight).opacity(0.45)
                } else {
                    Color.clear.frame(height: rowHeight)
                }
            }

            Divider().background(Color.lcdLine.opacity(0.4)).padding(.horizontal, 6)

            row(selectedIndex)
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
        if confirmRelease {
            handleConfirmButton(event)
            return
        }

        if statusMessage != nil {
            statusMessage = nil
            return
        }

        switch event {
        case .left:
            if tab == .bag {
                tab = .team
                selectedIndex = 0
            } else {
                onBack()
            }

        case .right:
            if tab == .team {
                tab = .bag
                selectedIndex = 0
            }

        case .center:
            if tab == .team {
                selectPokemon()
            } else {
                useSelectedItem()
            }

        case .centerLong:
            if tab == .team {
                let team = sortedTeam
                guard team.count > 1 else {
                    showStatus("LAST ONE!")
                    return
                }
                releaseOptionIndex = 0
                skipNextCenter = true
                confirmRelease = true
            }
        }
    }

    private func handleConfirmButton(_ event: GameButton) {
        switch event {
        case .left:
            confirmRelease = false
            releaseOptionIndex = 0
        case .right:
            break  // crown handles selection
        case .center:
            if skipNextCenter { skipNextCenter = false; return }
            let shouldRelease = releaseOptionIndex == 1
            confirmRelease = false
            releaseOptionIndex = 0
            if shouldRelease { performRelease() }
        case .centerLong:
            confirmRelease = false
            releaseOptionIndex = 0
        }
    }

    private func performRelease() {
        let team = sortedTeam
        guard selectedIndex < team.count else { return }
        let pokemon = team[selectedIndex]
        gsm.releasePokemon(pokemon)
        let newCount = sortedTeam.count
        if newCount > 0, selectedIndex >= newCount {
            selectedIndex = newCount - 1
        }
        showStatus("RELEASED!")
    }

    private func selectPokemon() {
        let team = sortedTeam
        guard selectedIndex < team.count else { return }
        gsm.switchActivePokemon(to: team[selectedIndex])
        onPokemonSelected()
    }

    private func useSelectedItem() {
        let grouped = groupedBag
        guard selectedIndex < grouped.count else { return }
        let item = grouped[selectedIndex].item
        let result = gsm.useItemOnActivePokemon(item)
        switch result {
        case .xpGranted(let xp):
            showStatus("+\(xp) XP!")
        case .leveledUp:
            if let pending = gsm.pendingEvolution {
                gsm.pendingEvolution = nil
                onEvolution(pending.from, pending.to)
            } else {
                showStatus("LEVEL UP!")
            }
        case .evolved(let species):
            onEvolution(gsm.state.activePokemon.species, species)
        case .eeveeChoice(let options):
            onEeveeChoice(options, item)
        case .notApplicable:
            showStatus("NO EFFECT")
        }
        let newCount = groupedBag.count
        if newCount > 0, selectedIndex >= newCount {
            selectedIndex = newCount - 1
        }
    }

    private func showStatus(_ msg: String) {
        statusMessage = msg
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) {
            if self.statusMessage == msg { self.statusMessage = nil }
        }
    }
}
