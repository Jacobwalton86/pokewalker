import SwiftUI
import WatchKit

struct PokeRadarView: View {

    @EnvironmentObject var gsm: GameStateManager
    let onBack: () -> Void
    @Binding var buttonEvent: GameButton?

    @State private var phase: BattlePhase = .idle
    @State private var wildHP: Int = 4
    @State private var playerHP: Int = 4
    @State private var wildPokemon: WalkerPokemon? = nil
    @State private var pulsing: Bool = false
    @State private var bouncing: Bool = false

    // Animation state forwarded to BattleHUDView
    @State private var lastPlayerAction: PlayerAction? = nil
    @State private var lastWildAction: WildAction? = nil
    @State private var animationID: Int = 0

    var body: some View {
        ZStack {
            Color.lcdBg

            switch phase {
            case .idle:
                scanningView

            case .encounterStarted(let wild):
                encounterFoundView(wild)

            case .playerTurn, .wildTurn:
                if let wild = wildPokemon {
                    BattleHUDView(
                        wildPokemon: wild,
                        wildHP: wildHP,
                        playerHP: playerHP,
                        playerPokemon: gsm.activePokemon,
                        lastPlayerAction: lastPlayerAction,
                        lastWildAction: lastWildAction,
                        animationID: animationID
                    )
                }

            case .catchAttempt:
                catchAttemptView

            case .caught(let p):
                BattleResultView(outcome: .caught(p))

            case .fled:
                BattleResultView(outcome: .fled)

            case .failed:
                BattleResultView(outcome: .failed)

            case .teamFull(let caught, let idx):
                teamFullView(caught: caught, replaceIndex: idx)
            }
        }
        .onAppear { startRadar() }
        .onChange(of: buttonEvent) { _, event in
            guard let event else { return }
            buttonEvent = nil
            handleButtonEvent(event)
        }
    }

    // MARK: - Button handling

    private func handleButtonEvent(_ event: GameButton) {
        switch phase {
        case .playerTurn:
            switch event {
            case .left:   handlePlayerAction(.attack)
            case .center: handlePlayerAction(.catchPokemon)
            case .right:  handlePlayerAction(.dodge)
            }

        case .caught, .fled, .failed:
            onBack()

        case .teamFull(let caught, let idx):
            let count = gsm.state.capturedThisSession.count
            switch event {
            case .left:
                // TOSS — discard the new catch, go back
                onBack()
            case .right:
                // Cycle to next team member to replace
                phase = .teamFull(caught, (idx + 1) % count)
            case .center:
                // Confirm swap
                gsm.replaceTeamMember(at: idx, with: caught)
                phase = .caught(caught)
            }

        default:
            break  // idle, encounterStarted, wildTurn, catchAttempt: buttons locked
        }
    }

    // MARK: - Phase views

    private var scanningView: some View {
        VStack(spacing: 10) {
            Spacer()
            Image(systemName: "antenna.radiowaves.left.and.right")
                .font(.system(size: 32))
                .foregroundColor(.walkerAccent)
                .opacity(pulsing ? 0.3 : 1.0)
                .onAppear {
                    withAnimation(.easeInOut(duration: 0.7).repeatForever(autoreverses: true)) {
                        pulsing = true
                    }
                }
            Text("SCANNING...")
                .pixelFont(size: 8)
                .foregroundColor(.lcdInk)
            Spacer()
        }
    }

    private func encounterFoundView(_ wild: WalkerPokemon) -> some View {
        VStack(spacing: 8) {
            Spacer()
            Text("A WILD")
                .pixelFont(size: 7)
                .foregroundColor(.lcdDim)
            Text(wild.species.displayName.uppercased())
                .pixelFont(size: 10)
                .foregroundColor(.walkerRare)
            Text("APPEARED!")
                .pixelFont(size: 7)
                .foregroundColor(.lcdDim)
            PixelSpriteView(imageName: wild.species.spriteName)
            Spacer()
        }
    }

    private var catchAttemptView: some View {
        VStack(spacing: 8) {
            Spacer()
            Image(systemName: "circle.dotted")
                .font(.system(size: 36))
                .foregroundColor(.walkerRare)
                .scaleEffect(bouncing ? 1.2 : 1.0)
                .onAppear {
                    withAnimation(.easeInOut(duration: 0.4).repeatForever(autoreverses: true)) {
                        bouncing = true
                    }
                }
            Text("...")
                .pixelFont(size: 10)
                .foregroundColor(.lcdDim)
            Spacer()
        }
    }

    /// Two-column swap screen: [caught] → [team member to replace]
    private func teamFullView(caught: WalkerPokemon, replaceIndex idx: Int) -> some View {
        let member = gsm.state.capturedThisSession[idx]
        return VStack(spacing: 0) {
            HStack(alignment: .center, spacing: 0) {
                // Caught pokemon (left)
                VStack(spacing: 3) {
                    PixelSpriteView(imageName: caught.species.spriteName)
                    Text(caught.species.displayName.uppercased())
                        .pixelFont(size: 5)
                        .foregroundColor(.walkerRare)
                        .lineLimit(1)
                        .minimumScaleFactor(0.7)
                }
                .frame(maxWidth: .infinity)

                // Arrow
                Text("→")
                    .pixelFont(size: 9)
                    .foregroundColor(.lcdInk)
                    .frame(width: 18)

                // Team member to replace (right)
                VStack(spacing: 3) {
                    PixelSpriteView(imageName: member.species.spriteName)
                    Text(member.species.displayName.uppercased())
                        .pixelFont(size: 5)
                        .foregroundColor(.lcdDim)
                        .lineLimit(1)
                        .minimumScaleFactor(0.7)
                }
                .frame(maxWidth: .infinity)
            }
            .padding(.horizontal, 6)
            .frame(maxHeight: .infinity)

            Rectangle()
                .fill(Color.lcdLine)
                .frame(height: 1)

            HStack(spacing: 0) {
                Text("TOSS")
                    .foregroundColor(.red)
                    .frame(maxWidth: .infinity)
                Text("OK")
                    .foregroundColor(.walkerAccent)
                    .frame(maxWidth: .infinity)
                Text("NEXT")
                    .foregroundColor(.lcdDim)
                    .frame(maxWidth: .infinity)
            }
            .font(.custom("PressStart2P-Regular", size: 5))
            .padding(.vertical, 6)
            .background(Color.lcdDateBg)
        }
    }

    // MARK: - Battle logic

    private func startRadar() {
        gsm.spendWatts(10)
        guard let encounter = BattleEngine.rollEncounter(from: gsm.currentRoute.encounters) else {
            onBack()
            return
        }
        let wild = WalkerPokemon(
            species: encounter.species,
            level: max(1, gsm.activePokemon.level - 2 + Int.random(in: 0...4))
        )
        wildPokemon = wild
        wildHP = 4

        Task {
            try? await Task.sleep(for: .seconds(0.5))
            phase = .encounterStarted(wildPokemon: wild)
            try? await Task.sleep(for: .seconds(1.5))
            phase = .playerTurn(wildHP: wildHP)
        }
    }

    private func handlePlayerAction(_ action: PlayerAction) {
        guard let wild = wildPokemon else { return }
        let rarity = gsm.currentRoute.encounters.first(where: { $0.species == wild.species })?.rarity ?? .common
        let result = BattleEngine.resolvePlayerAction(action, wildHP: wildHP, rarity: rarity)

        if action == .catchPokemon {
            phase = .catchAttempt(result: result.catchResult ?? .failure, wildPokemon: wild)
            Task {
                try? await Task.sleep(for: .seconds(1.2))
                if result.catchResult == .success {
                    if gsm.state.capturedThisSession.count >= 3 {
                        // Team full — let player choose to swap or toss
                        phase = .teamFull(wild, 0)
                    } else {
                        gsm.recordCatch(wild)
                        phase = .caught(wild)
                    }
                } else {
                    // Per Pokéwalker rules: failed catch → wild automatically flees + 10W lost
                    WKInterfaceDevice.current().play(.failure)
                    gsm.spendWatts(10)
                    phase = .fled
                }
            }
            return
        }

        // Apply HP changes immediately so both are visible during the 1-second pause
        wildHP = result.newWildHP
        if result.playerTakesDamage {
            playerHP = max(0, playerHP - 1)
        }

        // Trigger sequential sprite animations before switching to wildTurn
        lastPlayerAction = action
        lastWildAction = result.wildResponse
        animationID += 1

        phase = .wildTurn(wildAction: result.wildResponse, wildHP: wildHP)

        Task {
            try? await Task.sleep(for: .seconds(1.0))

            // Wild knocked out (HP 0) → automatically flees
            if wildHP <= 0 {
                WKInterfaceDevice.current().play(.directionDown)
                phase = .fled
                return
            }

            // Wild ran away — only succeeds when the player was NOT attacking.
            if result.wildResponse == .run && action == .dodge {
                WKInterfaceDevice.current().play(.directionDown)
                phase = .fled
                return
            }

            // Player knocked out
            if playerHP <= 0 {
                gsm.spendWatts(10)
                phase = .failed
                return
            }

            phase = .playerTurn(wildHP: wildHP)
        }
    }
}
