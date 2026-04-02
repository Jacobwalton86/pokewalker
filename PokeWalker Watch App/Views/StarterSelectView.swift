import SwiftUI

struct StarterSelectView: View {

    @EnvironmentObject var gsm: GameStateManager
    @State private var selected: PokemonSpecies = .pikachu

    var body: some View {
        GeometryReader { geo in
            VStack(spacing: 0) {

                // Small red header band matching the Pokéball theme
                ZStack {
                    Color.pokeRed
                    Text("CHOOSE YOUR PAL")
                        .pixelFont(size: 6)
                        .foregroundColor(.white)
                        .shadow(color: .black.opacity(0.4), radius: 1, x: 1, y: 1)
                }
                .frame(height: geo.size.height * 0.18)

                Color.pokeBand.frame(height: 4)

                // LCD selection area
                ZStack {
                    Color.lcdBg

                    VStack(spacing: 6) {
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
                        .frame(height: geo.size.height * 0.52)
                    }
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)

                // Button area — matching lower Pokéball shell
                ZStack {
                    Color.pokeWhite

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
                }
                .frame(height: geo.size.height * 0.22)
            }
        }
        .ignoresSafeArea()
    }
}
