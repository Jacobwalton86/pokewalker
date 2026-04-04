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

    var body: some View {
        ZStack {
            Color.lcdBg

            VStack(spacing: 0) {
                tabHeader
                    .padding(.top, 5)
                    .padding(.horizontal, 6)

                if let msg = statusMessage {
                    Text(msg)
                        .pixelFont(size: 7)
                        .foregroundColor(.lcdInk)
                        .padding(.top, 4)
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
            Text("◀")
                .pixelFont(size: 6)
                .foregroundColor(tab == .team ? .lcdDim : .lcdInk)
                .frame(width: 14)
            Spacer()
            Text(tab == .team ? "TEAM" : "BAG")
                .pixelFont(size: 8)
                .foregroundColor(.lcdInk)
            Spacer()
            Text("▶")
                .pixelFont(size: 6)
                .foregroundColor(tab == .bag ? .lcdDim : .lcdInk)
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
        HStack(spacing: 4) {
            // Active marker
            Text(pokemon.id == gsm.state.activePokemon.id ? "▶" : " ")
                .pixelFont(size: 6)
                .foregroundColor(.lcdInk)
                .frame(width: 8)

            PixelSpriteView(imageName: pokemon.species.spriteName)
                .frame(width: 20, height: 16)

            VStack(alignment: .leading, spacing: 1) {
                HStack(spacing: 2) {
                    Text(pokemon.species.displayName.uppercased())
                        .pixelFont(size: 5)
                        .foregroundColor(.lcdInk)
                    if pokemon.species.isLegendary {
                        Text("★")
                            .pixelFont(size: 5)
                            .foregroundColor(.lcdInk)
                    }
                }
                Text("Lv\(pokemon.level)")
                    .pixelFont(size: 5)
                    .foregroundColor(.lcdDim)
            }
            Spacer()
        }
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
                ScrollViewReader { proxy in
                    List(Array(gsm.state.bag.enumerated()), id: \.offset) { i, item in
                        bagRow(index: i, item: item)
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

    private func bagRow(index: Int, item: Item) -> some View {
        HStack(spacing: 4) {
            Image(item.spriteName)
                .interpolation(.none)
                .resizable()
                .scaledToFit()
                .frame(width: 16, height: 16)
                .blendMode(.multiply)

            VStack(alignment: .leading, spacing: 1) {
                Text(item.displayName.uppercased())
                    .pixelFont(size: 5)
                    .foregroundColor(.lcdInk)
                Text(item.effectDescription)
                    .pixelFont(size: 5)
                    .foregroundColor(.lcdDim)
            }
            Spacer()
        }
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
            // right on BAG: do nothing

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
        guard selectedIndex < gsm.state.bag.count else { return }
        let item = gsm.state.bag[selectedIndex]
        let result = gsm.useItemOnActivePokemon(item)
        switch result {
        case .xpGranted(let xp):
            showStatus("+\(xp) XP!")
        case .leveledUp:
            // Check if evolution was triggered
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
        // Reset selection if bag shrank
        if selectedIndex >= gsm.state.bag.count {
            selectedIndex = max(0, gsm.state.bag.count - 1)
        }
    }

    private func showStatus(_ msg: String) {
        statusMessage = msg
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) {
            if self.statusMessage == msg { self.statusMessage = nil }
        }
    }
}
