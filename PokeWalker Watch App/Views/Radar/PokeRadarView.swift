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
    /// Target HP values that BattleHUDView applies at the moment of each collision.
    @State private var pendingNewWildHP: Int = 4
    @State private var pendingNewPlayerHP: Int = 4
    @State private var pendingCriticalHit: Bool = false

    private var alreadyCaught: Bool {
        guard let wild = wildPokemon else { return false }
        return gsm.state.allCaughtPokemon.contains(where: { $0.species == wild.species })
    }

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
                        wildHP: $wildHP,
                        playerHP: $playerHP,
                        newWildHP: pendingNewWildHP,
                        newPlayerHP: pendingNewPlayerHP,
                        playerPokemon: gsm.activePokemon,
                        alreadyCaught: alreadyCaught,
                        lastPlayerAction: lastPlayerAction,
                        lastWildAction: lastWildAction,
                        animationID: animationID,
                        criticalHit: pendingCriticalHit,
                        onAnimationComplete: resolveOutcome
                    )
                }

            case .catchAttempt:
                catchAttemptView

            case .caught(let p):
                BattleResultView(outcome: .caught(p))

            case .fled:
                BattleResultView(outcome: .fled)

            case .playerFled:
                BattleResultView(outcome: .playerFled)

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
            case .left:        handlePlayerAction(.attack)
            case .center:      handlePlayerAction(.catchPokemon)
            case .right:       handlePlayerAction(.dodge)
            case .centerLong:  handlePlayerFlee()
            }

        case .caught, .fled, .playerFled, .failed:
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
            HStack(spacing: 4) {
                Text(wild.species.displayName.uppercased())
                    .pixelFont(size: 10)
                    .foregroundColor(.walkerRare)
                if alreadyCaught {
                    Image("UI/pokeball_caught")
                        .interpolation(.none)
                        .resizable()
                        .frame(width: 12, height: 12)
                        .grayscale(1.0)
                }
            }
            Text("Lv\(wild.level) APPEARED!")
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

    // MARK: - Battle logic

    private func startRadar() {
        gsm.spendWatts(GameConstants.radarCost)

        let road = gsm.currentRoad
        let steps = gsm.sessionSteps
        var pool = road.availableEncounters(sessionSteps: steps)

        // Legendary roll: uncaught only, requires threshold daily steps, low probability
        if steps >= GameConstants.legendaryStepThreshold,
           let legendary = road.legendarySpecies,
           !gsm.state.caughtLegendaries.contains(legendary.rawValue),
           Int.random(in: 0..<GameConstants.legendaryRollDenominator) == 0 {
            pool = [RoadEncounter(species: legendary, rarity: .legendary)]
        }

        guard let encounter = BattleEngine.rollEncounter(from: pool) else {
            onBack()
            return
        }
        let wild = WalkerPokemon(
            species: encounter.species,
            level: Int.random(in: encounter.species.wildLevelRange)
        )
        wildPokemon = wild
        wildHP = GameConstants.wildInitialHP

        Task {
            try? await Task.sleep(for: .seconds(0.5))
            phase = .encounterStarted(wildPokemon: wild)
            try? await Task.sleep(for: .seconds(1.5))
            phase = .playerTurn(wildHP: wildHP)
        }
    }

    private func handlePlayerAction(_ action: PlayerAction) {
        guard let wild = wildPokemon else { return }
        let rarity = gsm.currentRoad.encounters.first(where: { $0.species == wild.species })?.rarity ?? .common
        let result = BattleEngine.resolvePlayerAction(action, wildHP: wildHP, rarity: rarity)

        if action == .catchPokemon {
            phase = .catchAttempt(result: result.catchResult ?? .failure, wildPokemon: wild)
            Task {
                try? await Task.sleep(for: .seconds(1.2))
                if result.catchResult == .success {
                    gsm.increaseHappiness(by: GameConstants.happinessPerCatch)
                    gsm.recordCatch(wild)
                    phase = .caught(wild)
                } else {
                    // Failed catch — wild flees, no watt penalty
                    WKInterfaceDevice.current().play(.failure)
                    phase = .fled
                }
            }
            return
        }

        // Store target HP values — BattleHUDView will apply them at collision moments.
        pendingNewWildHP    = result.newWildHP
        pendingNewPlayerHP  = result.playerTakesDamage ? max(0, playerHP - 1) : playerHP
        pendingCriticalHit  = result.criticalHit

        lastPlayerAction = action
        lastWildAction   = result.wildResponse
        animationID += 1

        phase = .wildTurn(wildAction: result.wildResponse, wildHP: wildHP)
    }

    private func handlePlayerFlee() {
        WKInterfaceDevice.current().play(.click)
        phase = .playerFled
    }

    // Called by BattleHUDView once the full animation sequence finishes.
    // By this point wildHP and playerHP have already been updated via their bindings.
    private func resolveOutcome() {
        let resolvedWildHP   = wildHP
        let resolvedPlayerHP = playerHP
        let wildResponse     = lastWildAction
        let playerAction     = lastPlayerAction

        Task {
            try? await Task.sleep(for: .milliseconds(200))

            if resolvedWildHP <= 0 {
                gsm.increaseHappiness(by: GameConstants.happinessPerBattleWin)
                WKInterfaceDevice.current().play(.directionDown)
                phase = .fled
                return
            }

            if wildResponse == .run && playerAction == .dodge {
                WKInterfaceDevice.current().play(.directionDown)
                phase = .fled
                return
            }

            if resolvedPlayerHP <= 0 {
                gsm.increaseHappiness(by: -GameConstants.happinessBattleLoss)
                WKInterfaceDevice.current().play(.failure)
                phase = .failed
                return
            }

            phase = .playerTurn(wildHP: resolvedWildHP)
        }
    }
}
