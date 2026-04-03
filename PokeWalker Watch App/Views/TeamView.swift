import SwiftUI

struct TeamView: View {

    @EnvironmentObject var gsm: GameStateManager
    let onBack: () -> Void
    @Binding var buttonEvent: GameButton?

    @State private var showingItems: Bool = false

    var body: some View {
        ZStack {
            Color.lcdBg

            VStack(spacing: 4) {
                // Tab header — only show the arrow that has a valid action
                HStack(spacing: 0) {
                    // ◀ active only on ITEMS (goes back to TEAM)
                    Text("◀")
                        .pixelFont(size: 6)
                        .foregroundColor(.lcdDim)
                        .opacity(showingItems ? 1.0 : 0.0)
                        .frame(width: 14)

                    Spacer()

                    Text(showingItems ? "ITEMS" : "TEAM")
                        .pixelFont(size: 8)
                        .foregroundColor(.lcdInk)

                    Spacer()

                    // ▶ active only on TEAM (goes to ITEMS)
                    Text("▶")
                        .pixelFont(size: 6)
                        .foregroundColor(.lcdDim)
                        .opacity(showingItems ? 0.0 : 1.0)
                        .frame(width: 14)
                }
                .padding(.horizontal, 6)
                .padding(.top, 6)

                if showingItems {
                    itemsContent
                } else {
                    teamContent
                }
            }
        }
        .onChange(of: buttonEvent) { _, event in
            guard let event else { return }
            buttonEvent = nil
            handleButtonEvent(event)
        }
    }

    // MARK: - Tab content

    private var teamContent: some View {
        let capped = min(gsm.state.capturedThisSession.count, 3)
        return Group {
            Text("\(capped)/3 TODAY")
                .pixelFont(size: 6)
                .foregroundColor(.lcdDim)

            if gsm.state.capturedThisSession.isEmpty {
                Spacer()
                Text("NONE YET")
                    .pixelFont(size: 7)
                    .foregroundColor(.lcdDim.opacity(0.6))
                Spacer()
            } else {
                List(gsm.state.capturedThisSession.prefix(3).indices, id: \.self) { index in
                    let pokemon = gsm.state.capturedThisSession[index]
                    HStack(spacing: 4) {
                        PixelSpriteView(imageName: pokemon.species.spriteName)
                            .frame(width: 22, height: 18)
                        Text(pokemon.species.displayName.uppercased())
                            .pixelFont(size: 6)
                            .foregroundColor(.lcdInk)
                        Spacer()
                        Text("Lv\(pokemon.level)")
                            .pixelFont(size: 5)
                            .foregroundColor(.lcdDim)
                    }
                    .listRowBackground(Color.lcdBg)
                }
                .listStyle(.plain)
                .background(Color.lcdBg)
            }
        }
    }

    private var itemsContent: some View {
        Group {
            Text("\(gsm.state.bag.count)/3 ITEMS")
                .pixelFont(size: 6)
                .foregroundColor(.lcdDim)

            if gsm.state.bag.isEmpty {
                Spacer()
                Text("NONE YET")
                    .pixelFont(size: 7)
                    .foregroundColor(.lcdDim.opacity(0.6))
                Spacer()
            } else {
                List(gsm.state.bag.indices, id: \.self) { index in
                    HStack(spacing: 4) {
                        Text(gsm.state.bag[index].symbol)
                            .font(.system(size: 13))
                        Text(gsm.state.bag[index].displayName.uppercased())
                            .pixelFont(size: 6)
                            .foregroundColor(.lcdInk)
                    }
                    .listRowBackground(Color.lcdBg)
                }
                .listStyle(.plain)
                .background(Color.lcdBg)
            }
        }
    }

    // MARK: - Button handling
    // Navigation is linear: [menu] ← TEAM ← left | right → ITEMS → [dead end]

    private func handleButtonEvent(_ event: GameButton) {
        switch event {
        case .left:
            if showingItems {
                showingItems = false   // ITEMS → TEAM
            } else {
                onBack()               // TEAM → back to menu
            }
        case .right:
            if !showingItems {
                showingItems = true    // TEAM → ITEMS
            }
            // right on ITEMS: do nothing (dead end)
        case .center:
            break  // handled by MainView (go to walking)
        }
    }
}
