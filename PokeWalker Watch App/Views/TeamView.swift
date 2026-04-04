import SwiftUI

private enum TeamTab { case team, bag }

struct TeamView: View {

    @EnvironmentObject var gsm: GameStateManager
    let onBack: () -> Void
    @Binding var buttonEvent: GameButton?

    // Callbacks to MainView for triggering evolution cutscenes
    var onEvolution: (PokemonSpecies, PokemonSpecies) -> Void = { _, _ in }
    var onEeveeChoice: ([PokemonSpecies], Item) -> Void = { _, _ in }

    @State private var tab: TeamTab = .team
    @State private var selectedIndex: Int = 0
    @State private var statusMessage: String? = nil

    // MARK: - Sorted pokemon list

    private var sortedTeam: [WalkerPokemon] {
        gsm.state.allCaughtPokemon.sorted { $0.species.pokedexNumber < $1.species.pokedexNumber }
    }

    // MARK: - Grouped bag items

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

    var body: some View {
        ZStack {
            Color.lcdBg

            VStack(spacing: 0) {
                tabHeader
                    .padding(.top, 5)
                    .padding(.horizontal, 6)

                if let msg = statusMessage {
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
        Group {
            if sortedTeam.isEmpty {
                Spacer()
                Text("NONE YET")
                    .pixelFont(size: 7)
                    .foregroundColor(.lcdDim.opacity(0.6))
                Spacer()
            } else {
                ScrollViewReader { proxy in
                    List(Array(sortedTeam.enumerated()), id: \.offset) { i, pokemon in
                        teamRow(index: i, pokemon: pokemon)
                            .id(i)
                            .listRowBackground(
                                i == selectedIndex
                                    ? Color.lcdInk.opacity(0.15)
                                    : Color.lcdBg
                            )
                    }
                    .listStyle(.plain)
                    .background(Color.lcdBg)
                    .onChange(of: selectedIndex) { _, newIdx in
                        withAnimation { proxy.scrollTo(newIdx, anchor: .center) }
                    }
                }
            }
        }
    }

    private func teamRow(index: Int, pokemon: WalkerPokemon) -> some View {
        HStack(spacing: 8) {
            // Active marker
            Text(pokemon.id == gsm.state.activePokemon.id ? ">" : " ")
                .font(.custom("PressStart2P-Regular", size: 6))
                .foregroundColor(.lcdInk)
                .frame(width: 8)

            PixelSpriteView(imageName: pokemon.species.spriteName)
                .frame(width: 24, height: 20)

            VStack(alignment: .leading, spacing: 3) {
                HStack(spacing: 3) {
                    Text(pokemon.species.displayName.uppercased())
                        .pixelFont(size: 5)
                        .foregroundColor(.lcdInk)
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
        .padding(.vertical, 2)
    }

    // MARK: - BAG tab

    private var bagContent: some View {
        Group {
            if gsm.state.bag.isEmpty {
                Spacer()
                Text("BAG EMPTY")
                    .pixelFont(size: 7)
                    .foregroundColor(.lcdDim.opacity(0.6))
                Spacer()
            } else {
                let grouped = groupedBag
                ScrollViewReader { proxy in
                    List(Array(grouped.enumerated()), id: \.offset) { i, entry in
                        bagRow(index: i, item: entry.item, count: entry.count)
                            .id(i)
                            .listRowBackground(
                                i == selectedIndex
                                    ? Color.lcdInk.opacity(0.15)
                                    : Color.lcdBg
                            )
                    }
                    .listStyle(.plain)
                    .background(Color.lcdBg)
                    .onChange(of: selectedIndex) { _, newIdx in
                        withAnimation { proxy.scrollTo(newIdx, anchor: .center) }
                    }
                }
            }
        }
    }

    private func bagRow(index: Int, item: Item, count: Int) -> some View {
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
                    .foregroundColor(.lcdInk)
                Text(item.effectDescription)
                    .pixelFont(size: 5)
                    .foregroundColor(.lcdDim)
            }
            Spacer()
        }
        .padding(.vertical, 2)
    }

    // MARK: - Button handling

    private func handleButton(_ event: GameButton) {
        // Clear status message on any press
        if statusMessage != nil {
            statusMessage = nil
            return
        }

        switch event {
        case .left:
            if selectedIndex > 0 {
                selectedIndex -= 1
            } else if tab == .bag {
                // At top of bag → switch to team
                tab = .team
                selectedIndex = 0
            } else {
                // At top of team → go back
                onBack()
            }

        case .right:
            let count = tab == .team ? sortedTeam.count : groupedBag.count
            if selectedIndex < count - 1 {
                selectedIndex += 1
            } else if tab == .team {
                // At bottom of team → switch to bag
                tab = .bag
                selectedIndex = 0
            }
            // At bottom of bag: do nothing

        case .center:
            if tab == .team {
                selectPokemon()
            } else {
                useSelectedItem()
            }
        }
    }

    private func selectPokemon() {
        let team = sortedTeam
        guard selectedIndex < team.count else { return }
        let chosen = team[selectedIndex]
        gsm.switchActivePokemon(to: chosen)
        showStatus("ACTIVE!")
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
        // Clamp selection if grouped bag shrank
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
