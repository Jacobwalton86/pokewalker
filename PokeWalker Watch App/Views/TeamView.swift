import SwiftUI

private enum TeamTab { case team, bag }

private enum ConfirmMode { case releasePokemon, discardItem }

// MARK: - TeamView

struct TeamView: View {

    @EnvironmentObject var gsm: GameStateManager
    let onBack: () -> Void
    let onPokemonSelected: () -> Void  // navigates to walk screen after switching
    @Binding var buttonEvent: GameButton?

    var onEvolution: (PokemonSpecies, PokemonSpecies) -> Void = { _, _ in }

    @State private var tab: TeamTab = .team
    @State private var selectedIndex: Int = 0
    @State private var statusMessage: String? = nil
    @State private var confirmMode: ConfirmMode? = nil
    @State private var releaseOptionIndex: Int = 0   // 0 = NO, 1 = YES
    @State private var skipNextCenter = false

    // MARK: - Derived data

    private var sortedTeam: [WalkerPokemon] {
        gsm.state.allCaughtPokemon.sorted {
            if $0.species.pokedexNumber != $1.species.pokedexNumber {
                return $0.species.pokedexNumber < $1.species.pokedexNumber
            }
            return $0.level < $1.level
        }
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
        // Sort by canonical Item enum order so display order is stable across uses
        let allCases = Item.allCases
        return result.sorted {
            (allCases.firstIndex(of: $0.item) ?? 0) < (allCases.firstIndex(of: $1.item) ?? 0)
        }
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

                if confirmMode != nil {
                    confirmView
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
        .onAppear {
            // Preselect the active Pokémon on the team tab, matching how route select
            // opens preselected to the current road
            if let idx = sortedTeam.firstIndex(where: { $0.id == gsm.state.activePokemon.id }) {
                selectedIndex = idx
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
            Text(confirmMode == nil && tab == .bag ? "<" : " ")
                .pixelFont(size: 6)
                .foregroundColor(.lcdInk)
                .frame(width: 14)
            Spacer()
            Text(tab == .team ? "TEAM" : "BAG")
                .pixelFont(size: 8)
                .foregroundColor(.lcdInk)
            Spacer()
            Text(confirmMode == nil && tab == .team ? ">" : " ")
                .pixelFont(size: 6)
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
        HStack(spacing: 2) {
            Text(pokemon.id == gsm.state.activePokemon.id ? ">" : " ")
                .pixelFont(size: 6)
                .foregroundColor(.lcdInk)
                .frame(width: 8)

            PixelSpriteView(
                imageName: pokemon.species.spriteName,
                width: SpriteConstants.smallWidth,
                height: SpriteConstants.smallHeight
            )

            VStack(alignment: .leading, spacing: 2) {
                HStack(spacing: 3) {
                    Text(pokemon.species.displayName.uppercased())
                        .pixelFont(size: 5)
                        .foregroundColor(isSelected ? .lcdInk : .lcdDim)
                    if pokemon.species.isLegendary {
                        Text("*")
                            .pixelFont(size: 5)
                            .foregroundColor(.walkerRare)
                    }
                }
                Text("Lv\(pokemon.level)")
                    .pixelFont(size: 5)
                    .foregroundColor(.lcdDim)
            }
            Spacer()
        }
        .padding(.horizontal, 2)
    }

    // MARK: - Confirm (release Pokémon / discard item)

    private var confirmView: some View {
        let labels = ["NO", "YES"]
        let title: String
        let subtitle: String

        switch confirmMode {
        case .releasePokemon:
            let team = sortedTeam
            let pokemon = selectedIndex < team.count ? team[selectedIndex] : nil
            title = "RELEASE"
            subtitle = (pokemon?.species.displayName.uppercased() ?? "") + "?"
        case .discardItem:
            let grouped = groupedBag
            let item = selectedIndex < grouped.count ? grouped[selectedIndex].item : nil
            title = "DISCARD"
            subtitle = (item?.displayName.uppercased() ?? "") + "?"
        case nil:
            title = ""
            subtitle = ""
        }

        return VStack(spacing: 0) {
            Spacer()
            Text(title)
                .pixelFont(size: 7)
                .foregroundColor(.lcdInk)
            Text(subtitle)
                .pixelFont(size: 6)
                .foregroundColor(.lcdInk)
                .padding(.top, 3)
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
        // Clamp selectedIndex defensively: a @Published bag/team mutation can trigger a SwiftUI
        // re-render before the selectedIndex adjustment in useSelectedItem/performRelease runs,
        // leaving selectedIndex temporarily out of bounds for the new (smaller) data set.
        let safeIndex = max(0, min(selectedIndex, count - 1))
        let prev = safeIndex > 0         ? safeIndex - 1 : nil
        let next = safeIndex < count - 1 ? safeIndex + 1 : nil

        return VStack(spacing: 0) {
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
        if confirmMode != nil {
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
                selectedIndex = sortedTeam.firstIndex(where: { $0.id == gsm.state.activePokemon.id }) ?? 0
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
                confirmMode = .releasePokemon
            } else {
                let grouped = groupedBag
                guard !grouped.isEmpty else { return }
                releaseOptionIndex = 0
                skipNextCenter = true
                confirmMode = .discardItem
            }
        }
    }

    private func handleConfirmButton(_ event: GameButton) {
        switch event {
        case .left:
            if releaseOptionIndex > 0 { releaseOptionIndex -= 1 }
        case .right:
            if releaseOptionIndex < 1 { releaseOptionIndex += 1 }
        case .center:
            if skipNextCenter { skipNextCenter = false; return }
            let shouldConfirm = releaseOptionIndex == 1
            let mode = confirmMode
            confirmMode = nil
            releaseOptionIndex = 0
            if shouldConfirm {
                switch mode {
                case .releasePokemon: performRelease()
                case .discardItem:    performDiscard()
                case nil:             break
                }
            }
        case .centerLong:
            confirmMode = nil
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

    private func performDiscard() {
        let grouped = groupedBag
        guard selectedIndex < grouped.count else { return }
        let item = grouped[selectedIndex].item
        gsm.discardItem(item)
        let newGrouped = groupedBag
        if newGrouped.isEmpty {
            selectedIndex = 0
        } else {
            selectedIndex = min(selectedIndex, newGrouped.count - 1)
        }
        showStatus("DISCARDED!")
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
        case .happinessUp(let amount):
            showStatus("+\(amount) HAPPY!")
        case .notApplicable:
            showStatus("NO EFFECT")
        }
        // Stay on the same item type if it still exists; otherwise clamp to nearest
        let newGrouped = groupedBag
        if let newIdx = newGrouped.firstIndex(where: { $0.item == item }) {
            selectedIndex = newIdx
        } else if !newGrouped.isEmpty {
            selectedIndex = min(selectedIndex, newGrouped.count - 1)
        }
    }

    private func showStatus(_ msg: String) {
        statusMessage = msg
        Task {
            try? await Task.sleep(for: .seconds(1.5))
            if statusMessage == msg { statusMessage = nil }
        }
    }
}
