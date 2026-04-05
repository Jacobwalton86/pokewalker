import SwiftUI

struct BattleHUDView: View {

    let wildPokemon: WalkerPokemon
    let wildHP: Int
    let playerHP: Int
    let playerPokemon: WalkerPokemon
    /// Set these then increment animationID to trigger a sequential attack/dodge animation.
    let lastPlayerAction: PlayerAction?
    let lastWildAction: WildAction?
    let animationID: Int

    @State private var playerOffset: CGFloat = 0
    @State private var wildOffset: CGFloat = 0

    var body: some View {
        VStack(spacing: 0) {

            Spacer(minLength: 6)

            // Two-column battle layout: wild (left) vs player (right)
            HStack(alignment: .bottom, spacing: 6) {
                // Wild Pokémon column
                VStack(spacing: 4) {
                    PixelSpriteView(imageName: wildPokemon.species.spriteName)
                        .offset(x: wildOffset)
                    HPBarView(current: wildHP, segmentWidth: 13, segmentHeight: 9)
                }
                .frame(maxWidth: .infinity)

                // Player Pokémon column
                VStack(spacing: 4) {
                    PixelSpriteView(imageName: playerPokemon.species.spriteName)
                        .offset(x: playerOffset)
                    HPBarView(current: playerHP, segmentWidth: 13, segmentHeight: 9)
                }
                .frame(maxWidth: .infinity)
            }
            .padding(.horizontal, 6)

            Spacer(minLength: 6)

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
        .onChange(of: animationID) { _, newID in
            guard newID > 0 else { return }
            Task { await playAnimation() }
        }
    }

    // MARK: - Sequential sprite animations

    @MainActor
    private func playAnimation() async {
        // Compute target offsets
        let pTarget: CGFloat
        switch lastPlayerAction {
        case .attack: pTarget = -14   // lunge left toward wild
        case .dodge:  pTarget =  14   // step right away from wild
        default:      pTarget =   0
        }

        let wTarget: CGFloat
        switch lastWildAction {
        case .attack: wTarget =  12   // lunge right toward player
        case .dodge:  wTarget = -10   // step left, evading
        case .run:    wTarget = -14   // flee left
        default:      wTarget =   0
        }

        // Phase 1 – player action
        if pTarget != 0 {
            withAnimation(.easeOut(duration: 0.12)) { playerOffset = pTarget }
            try? await Task.sleep(for: .milliseconds(200))
            withAnimation(.easeIn(duration: 0.10)) { playerOffset = 0 }
            try? await Task.sleep(for: .milliseconds(130))
        }

        // Phase 2 – wild response
        if wTarget != 0 {
            withAnimation(.easeOut(duration: 0.12)) { wildOffset = wTarget }
            try? await Task.sleep(for: .milliseconds(200))
            withAnimation(.easeIn(duration: 0.10)) { wildOffset = 0 }
        }
    }
}
