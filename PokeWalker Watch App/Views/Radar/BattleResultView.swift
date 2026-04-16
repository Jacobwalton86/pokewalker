import SwiftUI

enum BattleOutcome {
    case caught(WalkerPokemon)
    case fled
    case playerFled
    case failed
}

struct BattleResultView: View {

    let outcome: BattleOutcome

    var body: some View {
        VStack(spacing: 0) {
            Spacer()

            switch outcome {
            case .caught(let pokemon):
                Text("GOT IT!")
                    .pixelFont(size: 12)
                    .foregroundColor(.walkerRare)
                PixelSpriteView(imageName: pokemon.species.spriteName)
                    .padding(.top, 4)
                Text(pokemon.species.displayName.uppercased())
                    .pixelFont(size: 8)
                    .foregroundColor(.walkerText)
                    .padding(.top, 4)
                Text("was caught!")
                    .pixelFont(size: 6)
                    .foregroundColor(.walkerDimText)

            case .fled:
                Image(systemName: "arrow.right.circle")
                    .font(.system(size: 28))
                    .foregroundColor(.walkerDimText)
                Text("IT FLED!")
                    .pixelFont(size: 10)
                    .foregroundColor(.walkerDimText)
                    .padding(.top, 6)

            case .playerFled:
                Image(systemName: "figure.run")
                    .font(.system(size: 28))
                    .foregroundColor(.walkerDimText)
                Text("GOT AWAY!")
                    .pixelFont(size: 10)
                    .foregroundColor(.walkerDimText)
                    .padding(.top, 6)

            case .failed:
                Image(systemName: "xmark.circle")
                    .font(.system(size: 28))
                    .foregroundColor(.red)
                Text("OH NO!")
                    .pixelFont(size: 10)
                    .foregroundColor(.red)
                    .padding(.top, 6)
            }

            Spacer()

            // Button guide
            Rectangle()
                .fill(Color.lcdLine)
                .frame(height: 1)
            Text("PRESS ANY BUTTON")
                .pixelFont(size: 5)
                .foregroundColor(.lcdDim)
                .padding(.vertical, 6)
                .frame(maxWidth: .infinity)
                .background(Color.lcdDateBg)
        }
        .background(Color.lcdBg)
    }
}
