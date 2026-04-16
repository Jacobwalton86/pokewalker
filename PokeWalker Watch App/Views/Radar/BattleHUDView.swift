import SwiftUI

struct BattleHUDView: View {

    let wildPokemon: WalkerPokemon
    @Binding var wildHP: Int
    @Binding var playerHP: Int
    /// Target HP values that will be applied at the moment of each collision.
    let newWildHP: Int
    let newPlayerHP: Int
    let playerPokemon: WalkerPokemon
    let alreadyCaught: Bool
    let lastPlayerAction: PlayerAction?
    let lastWildAction: WildAction?
    /// Increment to trigger a new animation sequence.
    let animationID: Int
    let criticalHit: Bool
    let onAnimationComplete: () -> Void

    @State private var playerOffset: CGFloat = 0
    @State private var wildOffset: CGFloat = 0
    @State private var showWildHit: Bool = false
    @State private var showPlayerHit: Bool = false

    var body: some View {
        VStack(spacing: 0) {

            Spacer(minLength: 6)

            HStack(alignment: .bottom, spacing: 6) {
                // Wild Pokémon column
                VStack(spacing: 4) {
                    ZStack {
                        PixelSpriteView(imageName: wildPokemon.species.spriteName)
                            .offset(x: wildOffset)
                            .overlay(alignment: .bottomLeading) {
                                if alreadyCaught {
                                    Image("UI/pokeball_caught")
                                        .interpolation(.none)
                                        .resizable()
                                        .frame(width: 10, height: 10)
                                        .grayscale(1.0)
                                        .offset(x: -4, y: 4)
                                }
                            }
                            .overlay(alignment: .bottomTrailing) {
                                Text("Lv\(wildPokemon.level)")
                                    .pixelFont(size: 5)
                                    .foregroundColor(.lcdDim)
                                    .offset(x: 4, y: 2)
                            }
                        if showWildHit {
                            Image("UI/attack_sprite")
                                .interpolation(.none)
                                .resizable()
                                .frame(width: criticalHit ? 50 : 22, height: criticalHit ? 50 : 22)
                        }
                    }
                    HPBarView(current: wildHP, segmentWidth: 13, segmentHeight: 9)
                }
                .frame(maxWidth: .infinity)

                // Player Pokémon column
                VStack(spacing: 4) {
                    ZStack {
                        PixelSpriteView(imageName: playerPokemon.species.spriteName)
                            .offset(x: playerOffset)
                        if showPlayerHit {
                            Image("UI/attack_sprite")
                                .interpolation(.none)
                                .resizable()
                                .frame(width: 22, height: 22)
                        }
                    }
                    HPBarView(current: playerHP, segmentWidth: 13, segmentHeight: 9)
                }
                .frame(maxWidth: .infinity)
            }
            .padding(.horizontal, 6)

            Spacer(minLength: 6)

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
            .pixelFont(size: 5)
            .padding(.vertical, 6)
            .background(Color.lcdDateBg)
        }
        .background(Color.lcdBg)
        .onChange(of: animationID) { _, newID in
            guard newID > 0 else { return }
            Task { await playAnimation() }
        }
    }

    // MARK: - Animation
    //
    // Each scenario choreographs sprite movement and hit-effect timing so that:
    //   • HP bars update at the exact moment of collision, not after the sprite returns.
    //   • The attack-sprite flash overlaps the return movement, keeping the total
    //     sequence tight while still being readable.
    //   • Simultaneous movements (both sprites moving at once) communicate intent
    //     clearly (dodge = both go the same way, counter = attacker lunges after miss).
    //
    // Timing constants (ms):
    //   moveMs  = 120  — easeOut lunge
    //   retMs   = 100  — easeIn return
    //   flashMs = 220  — hit-sprite visible duration (overlaps the return)

    @MainActor
    private func playAnimation() async {
        let moveMs: Int = 120
        let retMs:  Int = 100
        let flashMs: Int = 220

        switch (lastPlayerAction, lastWildAction) {

        // ── ATK vs ATK ──────────────────────────────────────────────────────────
        // Player lunges left → hits wild (wild HP drops, flash) → player returns.
        // Then wild lunges right → hits player (player HP drops, flash) → wild returns.
        case (.attack, .attack):
            withAnimation(.easeOut(duration: 0.12)) { playerOffset = BattleConstants.playerAttackOffset }
            try? await Task.sleep(for: .milliseconds(moveMs))

            showWildHit = true
            wildHP = newWildHP
            withAnimation(.easeIn(duration: 0.10)) { playerOffset = 0 }
            try? await Task.sleep(for: .milliseconds(flashMs))
            showWildHit = false

            withAnimation(.easeOut(duration: 0.12)) { wildOffset = BattleConstants.wildAttackOffset }
            try? await Task.sleep(for: .milliseconds(moveMs))

            showPlayerHit = true
            playerHP = newPlayerHP
            withAnimation(.easeIn(duration: 0.10)) { wildOffset = 0 }
            try? await Task.sleep(for: .milliseconds(flashMs))
            showPlayerHit = false

        // ── ATK vs DODGE ────────────────────────────────────────────────────────
        // Both lunge left simultaneously (wild sidesteps the attack).
        // Both return. Wild then counterattacks right, hitting player.
        case (.attack, .dodge):
            withAnimation(.easeOut(duration: 0.12)) {
                playerOffset = BattleConstants.playerAttackOffset
                wildOffset   = BattleConstants.wildDodgeOffset
            }
            try? await Task.sleep(for: .milliseconds(moveMs + 30))
            withAnimation(.easeIn(duration: 0.10)) {
                playerOffset = 0
                wildOffset   = 0
            }
            try? await Task.sleep(for: .milliseconds(retMs + 30))

            withAnimation(.easeOut(duration: 0.12)) { wildOffset = BattleConstants.wildAttackOffset }
            try? await Task.sleep(for: .milliseconds(moveMs))

            showPlayerHit = true
            playerHP = newPlayerHP
            withAnimation(.easeIn(duration: 0.10)) { wildOffset = 0 }
            try? await Task.sleep(for: .milliseconds(flashMs))
            showPlayerHit = false

        // ── ATK vs RUN ──────────────────────────────────────────────────────────
        // Both lunge left simultaneously (wild tries to flee, player blocks it).
        // Player's attack lands at collision (wild HP drops). Both return.
        // Wild then deals a parting shot right before fully fleeing.
        case (.attack, .run):
            withAnimation(.easeOut(duration: 0.12)) {
                playerOffset = BattleConstants.playerAttackOffset
                wildOffset   = BattleConstants.wildRunOffset
            }
            try? await Task.sleep(for: .milliseconds(moveMs))

            showWildHit = true
            wildHP = newWildHP
            withAnimation(.easeIn(duration: 0.10)) {
                playerOffset = 0
                wildOffset   = 0
            }
            try? await Task.sleep(for: .milliseconds(flashMs))
            showWildHit = false

            withAnimation(.easeOut(duration: 0.12)) { wildOffset = BattleConstants.wildAttackOffset }
            try? await Task.sleep(for: .milliseconds(moveMs))

            showPlayerHit = true
            playerHP = newPlayerHP
            withAnimation(.easeIn(duration: 0.10)) { wildOffset = 0 }
            try? await Task.sleep(for: .milliseconds(flashMs))
            showPlayerHit = false

        // ── DODGE vs ATK ────────────────────────────────────────────────────────
        // Both move right simultaneously (player sidesteps the wild's lunge).
        // Wild's attack misses. Both return.
        // Player then counterattacks left, hitting wild.
        case (.dodge, .attack):
            withAnimation(.easeOut(duration: 0.12)) {
                playerOffset = BattleConstants.playerDodgeOffset
                wildOffset   = BattleConstants.wildAttackOffset
            }
            try? await Task.sleep(for: .milliseconds(moveMs + 30))
            withAnimation(.easeIn(duration: 0.10)) {
                playerOffset = 0
                wildOffset   = 0
            }
            try? await Task.sleep(for: .milliseconds(retMs + 30))

            withAnimation(.easeOut(duration: 0.12)) { playerOffset = BattleConstants.playerAttackOffset }
            try? await Task.sleep(for: .milliseconds(moveMs))

            showWildHit = true
            wildHP = newWildHP
            withAnimation(.easeIn(duration: 0.10)) { playerOffset = 0 }
            try? await Task.sleep(for: .milliseconds(flashMs))
            showWildHit = false

        // ── DODGE vs DODGE ──────────────────────────────────────────────────────
        // Both dodge away simultaneously — stare-down. No damage. Both return.
        case (.dodge, .dodge):
            withAnimation(.easeOut(duration: 0.12)) {
                playerOffset = BattleConstants.playerDodgeOffset
                wildOffset   = BattleConstants.wildDodgeOffset
            }
            try? await Task.sleep(for: .milliseconds(moveMs + 30))
            withAnimation(.easeIn(duration: 0.10)) {
                playerOffset = 0
                wildOffset   = 0
            }
            try? await Task.sleep(for: .milliseconds(retMs + 30))

        // ── DODGE vs RUN ────────────────────────────────────────────────────────
        // Player dodges, wild runs — both move away. No damage. Both return.
        case (.dodge, .run):
            withAnimation(.easeOut(duration: 0.12)) {
                playerOffset = BattleConstants.playerDodgeOffset
                wildOffset   = BattleConstants.wildRunOffset
            }
            try? await Task.sleep(for: .milliseconds(moveMs + 30))
            withAnimation(.easeIn(duration: 0.10)) {
                playerOffset = 0
                wildOffset   = 0
            }
            try? await Task.sleep(for: .milliseconds(retMs + 30))

        default:
            break
        }

        onAnimationComplete()
    }
}
