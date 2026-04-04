import SwiftUI

struct StarterSelectView: View {

    @EnvironmentObject var gsm: GameStateManager
    @State private var selected: PokemonSpecies = .bulbasaur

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

                // ── LAYER 2: GO button ────────────────────────────────────
                VStack(spacing: 0) {
                    Spacer()
                    Button {
                        gsm.completeStarterSelection(species: selected)
                    } label: {
                        Text("GO!")
                            .pixelFont(size: 9)
                            .foregroundColor(.white)
                            .padding(.horizontal, 28)
                            .padding(.vertical, 9)
                            .background(Capsule().fill(Color.pokeRed))
                            .overlay(
                                Capsule().strokeBorder(Color.black.opacity(0.2), lineWidth: 1)
                            )
                    }
                    .buttonStyle(.plain)
                    .frame(height: buttonsH)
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

        VStack(spacing: 0) {
            // Title row
            ZStack {
                Color.lcdDateBg
                Text("CHOOSE YOUR PAL")
                    .pixelFont(size: 6)
                    .foregroundColor(.lcdInk)
            }
            .frame(height: titleH)

            // Pokemon carousel
            TabView(selection: $selected) {
                ForEach(PokemonSpecies.starterChoices) { species in
                    VStack(spacing: 4) {
                        AnimatedSpriteView(species: species, width: 64, height: 52)
                        Text(species.displayName.uppercased())
                            .pixelFont(size: 7)
                            .foregroundColor(.lcdInk)
                    }
                    .tag(species)
                }
            }
            .tabViewStyle(.page(indexDisplayMode: .always))
            .background(Color.lcdBg)
            .frame(height: tabH)
        }
    }
}
