import SwiftUI
import WatchKit

struct StarterSelectView: View {

    @EnvironmentObject var gsm: GameStateManager

    @State private var selectedIndex: Int = 0

    private let starters = PokemonSpecies.starterChoices

    var body: some View {
        GeometryReader { geo in
            let lcdBezelH = geo.size.height * 0.50
            let lcdInnerH = lcdBezelH - 6
            let redH      = geo.size.height * 0.24
            let buttonsH  = geo.size.height * 0.26

            ZStack(alignment: .top) {

                // ── LAYER 0: Static shell ─────────────────────────────────
                VStack(spacing: 0) {
                    Color.pokeRed.frame(height: redH)
                    Color.pokeBand.frame(height: lcdBezelH)
                    Color.pokeWhite
                }
                .frame(width: geo.size.width, height: geo.size.height)

                // ── LAYER 1: LCD content ──────────────────────────────────
                VStack(spacing: 0) {
                    Color.clear.frame(height: redH)

                    ZStack {
                        RoundedRectangle(cornerRadius: 9)
                            .fill(Color.pokeBand)

                        lcdContent(lcdInnerH: lcdInnerH)
                            .frame(maxWidth: .infinity, maxHeight: .infinity)
                            .clipShape(RoundedRectangle(cornerRadius: 6))
                            .padding(3)
                    }
                    .frame(width: geo.size.width - 6, height: lcdBezelH)

                    Spacer()
                }
                .frame(width: geo.size.width, height: geo.size.height)

                // ── LAYER 2: Buttons ──────────────────────────────────────
                VStack(spacing: 0) {
                    Spacer()
                    HStack(spacing: 0) {
                        Spacer()
                        PokéButton(symbol: "◀", size: 36) { cycle(-1) }
                        Spacer()
                        PokéButton(symbol: nil, size: 40) { confirm() }
                        Spacer()
                        PokéButton(symbol: "▶", size: 36) { cycle(1) }
                        Spacer()
                    }
                    .frame(width: geo.size.width, height: buttonsH)
                }
                .frame(width: geo.size.width, height: geo.size.height)
            }
            .frame(width: geo.size.width, height: geo.size.height)
        }
        .ignoresSafeArea()
        .persistentSystemOverlays(.hidden)
    }

    @ViewBuilder
    private func lcdContent(lcdInnerH: CGFloat) -> some View {
        let titleH: CGFloat = 20
        let tabH = lcdInnerH - titleH
        let textDotsH: CGFloat = 24   // ~10pt name + 4pt dots + spacing
        let spriteH = (tabH - textDotsH) * 0.90
        let spriteW = spriteH * SpriteConstants.aspectRatio

        VStack(spacing: 0) {
            // Title row
            ZStack {
                Color.lcdDateBg
                Text("CHOOSE YOUR PAL")
                    .pixelFont(size: 6)
                    .foregroundColor(.lcdInk)
            }
            .frame(height: titleH)

            // Crown-driven starter picker
            CrownSelector(count: starters.count, selectedIndex: $selectedIndex) {
                starterDisplay(spriteW: spriteW, spriteH: spriteH)
            }
            .frame(height: tabH)
        }
    }

    private func starterDisplay(spriteW: CGFloat, spriteH: CGFloat) -> some View {
        let species = starters[selectedIndex]
        return VStack(spacing: 4) {
            AnimatedSpriteView(species: species, width: spriteW, height: spriteH)
            Text(species.displayName.uppercased())
                .pixelFont(size: 7)
                .foregroundColor(.lcdInk)
            HStack(spacing: 4) {
                ForEach(0..<starters.count, id: \.self) { i in
                    Circle()
                        .fill(i == selectedIndex ? Color.lcdInk : Color.lcdDim.opacity(0.4))
                        .frame(width: 4, height: 4)
                }
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Color.lcdBg)
    }

    // MARK: - Actions

    private func cycle(_ direction: Int) {
        WKInterfaceDevice.current().play(.click)
        selectedIndex = (selectedIndex + direction + starters.count) % starters.count
    }

    private func confirm() {
        WKInterfaceDevice.current().play(.success)
        gsm.completeStarterSelection(species: starters[selectedIndex])
    }
}
