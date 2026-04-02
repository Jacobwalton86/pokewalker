import SwiftUI

struct BattleHUDView: View {

    let wildPokemon: WalkerPokemon
    let wildHP: Int
    let onAction: (PlayerAction) -> Void

    var body: some View {
        VStack(spacing: 6) {
            // Wild Pokémon header
            HStack {
                Text("WILD")
                    .pixelFont(size: 6)
                    .foregroundColor(.walkerDimText)
                Text(wildPokemon.species.displayName.uppercased())
                    .pixelFont(size: 7)
                    .foregroundColor(.walkerText)
                Spacer()
            }
            .padding(.horizontal, 10)

            // Wild sprite
            PixelSpriteView(imageName: wildPokemon.species.spriteName)
                .padding(.top, 2)

            // HP bar
            HPBarView(current: wildHP)
                .padding(.horizontal, 20)

            Spacer(minLength: 4)

            // Action buttons
            HStack(spacing: 8) {
                actionButton("ATK",   action: .attack,        color: .red)
                actionButton("EVADE", action: .dodge,         color: .walkerAccent)
                actionButton("BALL",  action: .catchPokemon,  color: .walkerRare)
            }
            .padding(.horizontal, 8)
            .padding(.bottom, 6)
        }
    }

    private func actionButton(_ label: String, action: PlayerAction, color: Color) -> some View {
        Button {
            onAction(action)
        } label: {
            Text(label)
                .pixelFont(size: 6)
                .foregroundColor(.black)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 7)
                .background(Capsule().fill(color))
        }
        .buttonStyle(.plain)
    }
}
