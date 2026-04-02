import SwiftUI
import WatchKit

struct PokeRadarView: View {

    @EnvironmentObject var gsm: GameStateManager
    let onBack: () -> Void
    @Binding var buttonEvent: GameButton?

    @State private var phase: BattlePhase = .idle
    @State private var wildHP: Int = 4
    @State private var wildPokemon: WalkerPokemon? = nil
    @State private var wildActionMessage: String = ""
    @State private var pulsing: Bool = false
    @State private var bouncing: Bool = false

    var body: some View {
        ZStack {
            Color.lcdBg

            switch phase {
            case .idle:
                scanningView

            case .encounterStarted(let wild):
                encounterFoundView(wild)

            case .playerTurn:
                if let wild = wildPokemon {
                    BattleHUDView(wildPokemon: wild, wildHP: wildHP)
                }

            case .wildTurn:
                wildActionView

            case .catchAttempt:
                catchAttemptView

            case .caught(let p):
                BattleResultView(outcome: .caught(p))

            case .fled:
                BattleResultView(outcome: .fled)

            case .failed:
                BattleResultView(outcome: .failed)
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

    private var wildActionView: some View {
        VStack(spacing: 8) {
            Spacer()
            Text(wildActionMessage)
                .pixelFont(size: 8)
                .foregroundColor(.lcdInk)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 16)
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
                    gsm.recordCatch(wild)
                    phase = .caught(wild)
                } else {
                    WKInterfaceDevice.current().play(.failure)
                    gsm.spendWatts(10)
                    phase = .failed
                }
            }
            return
        }

        wildHP = result.newWildHP
        let wildAction = result.wildResponse
        wildActionMessage = messageFor(wildAction: wildAction)
        phase = .wildTurn(wildAction: wildAction, wildHP: wildHP)

        Task {
            try? await Task.sleep(for: .seconds(1.0))
            switch wildAction {
            case .run:
                WKInterfaceDevice.current().play(.directionDown)
                phase = .fled
            case .attack:
                gsm.spendWatts(2)
                if gsm.sessionWatts <= 0 {
                    phase = .failed
                } else {
                    phase = .playerTurn(wildHP: wildHP)
                }
            case .dodge:
                phase = .playerTurn(wildHP: wildHP)
            }
        }
    }

    private func messageFor(wildAction: WildAction) -> String {
        switch wildAction {
        case .attack: return "It attacked!\n–2W"
        case .dodge:  return "It dodged!"
        case .run:    return "It fled!"
        }
    }
}
