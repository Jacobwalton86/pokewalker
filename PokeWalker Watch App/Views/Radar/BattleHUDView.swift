import SwiftUI

struct BattleHUDView: View {

    let wildPokemon: WalkerPokemon
    let wildHP: Int

    var body: some View {
        VStack(spacing: 0) {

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
            .padding(.horizontal, 8)
            .padding(.top, 6)

            // Wild sprite
            PixelSpriteView(imageName: wildPokemon.species.spriteName)
                .padding(.top, 4)

            // HP pips
            HPBarView(current: wildHP)
                .padding(.horizontal, 18)
                .padding(.top, 6)

            Spacer(minLength: 0)

            // Button guide — matches the three physical buttons: ◀ ATK | ○ BALL | ▶ DODGE
            Rectangle()
                .fill(Color.lcdLine)
                .frame(height: 1)

            HStack(spacing: 0) {
                Text("ATK")
                    .foregroundColor(.red)
                    .frame(maxWidth: .infinity)
                Text("BALL")
                    .foregroundColor(.walkerRare)
                    .frame(maxWidth: .infinity)
                Text("DODGE")
                    .foregroundColor(.lcdDim)
                    .frame(maxWidth: .infinity)
            }
            .font(.custom("PressStart2P-Regular", size: 5))
            .padding(.vertical, 6)
            .background(Color.lcdDateBg)
        }
        .background(Color.lcdBg)
    }
}
