import SwiftUI

/// Renders a Pokéwalker sprite with sharp pixel rendering on the light LCD background.
/// Uses multiply blend mode: the white sprite backgrounds become invisible against lcdBg,
/// leaving only the dark pixel art visible — exactly like the real hardware.
struct PixelSpriteView: View {

    let imageName: String
    var width: CGFloat = 56
    var height: CGFloat = 48

    var body: some View {
        Image(imageName)
            .pixelArt(width: width, height: height)
            .blendMode(.multiply)
    }
}

// MARK: - Animated walk cycle

struct AnimatedSpriteView: View {

    let species: PokemonSpecies
    var width: CGFloat = 56
    var height: CGFloat = 48

    @State private var frameIndex: Int = 0
    @Environment(\.isLuminanceReduced) var isLuminanceReduced

    private let timer = Timer.publish(every: 0.5, on: .main, in: .common).autoconnect()

    private var currentFrame: String {
        frameIndex == 0 ? species.walkFrame0 : species.walkFrame1
    }

    var body: some View {
        PixelSpriteView(imageName: currentFrame, width: width, height: height)
            .onReceive(timer) { _ in
                guard !isLuminanceReduced else { return }
                frameIndex = frameIndex == 0 ? 1 : 0
            }
    }
}
