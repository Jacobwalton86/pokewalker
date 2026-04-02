import SwiftUI

enum BattleOutcome {
    case caught(WalkerPokemon)
    case fled
    case failed
}

struct BattleResultView: View {

    let outcome: BattleOutcome
    let onDismiss: () -> Void

    var body: some View {
        ZStack {
            Color.walkerBackground.ignoresSafeArea()

            VStack(spacing: 10) {
                Spacer()

                switch outcome {
                case .caught(let pokemon):
                    Text("GOT IT!")
                        .pixelFont(size: 12)
                        .foregroundColor(.walkerRare)
                    PixelSpriteView(imageName: pokemon.species.spriteName)
                    Text(pokemon.species.displayName.uppercased())
                        .pixelFont(size: 8)
                        .foregroundColor(.walkerText)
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

                case .failed:
                    Image(systemName: "xmark.circle")
                        .font(.system(size: 28))
                        .foregroundColor(.red)
                    Text("OH NO!")
                        .pixelFont(size: 10)
                        .foregroundColor(.red)
                    Text("–10W")
                        .pixelFont(size: 8)
                        .foregroundColor(.walkerDimText)
                }

                Spacer()

                Button {
                    onDismiss()
                } label: {
                    Text("OK")
                        .pixelFont(size: 8)
                        .foregroundColor(.black)
                        .padding(.horizontal, 28)
                        .padding(.vertical, 8)
                        .background(Capsule().fill(Color.walkerAccent))
                }
                .buttonStyle(.plain)
                .padding(.bottom, 8)
            }
        }
    }
}
