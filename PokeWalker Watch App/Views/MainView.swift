import SwiftUI
import WatchKit

// ── Navigation state ──────────────────────────────────────────────────────────

enum WalkerScreen: Equatable {
    case walking
    case menu(selection: Int)   // 1 = Radar … 6 = Parameters
    case radar
    case dowsing
    case status
    case bag
    case team
    case parameters
    case evolutionCutscene(from: PokemonSpecies, to: PokemonSpecies)
    static func == (lhs: WalkerScreen, rhs: WalkerScreen) -> Bool {
        switch (lhs, rhs) {
        case (.walking, .walking): return true
        case (.menu(let a), .menu(let b)): return a == b
        case (.radar, .radar): return true
        case (.dowsing, .dowsing): return true
        case (.status, .status): return true
        case (.bag, .bag): return true
        case (.team, .team): return true
        case (.parameters, .parameters): return true
        case (.evolutionCutscene(let a, let b), .evolutionCutscene(let c, let d)):
            return a == c && b == d
        default: return false
        }
    }
}

// Physical button events forwarded to active game screens
enum GameButton { case left, center, centerLong, right }

// ── Root view ─────────────────────────────────────────────────────────────────

struct MainView: View {

    @EnvironmentObject var gsm: GameStateManager
    @State private var screen: WalkerScreen = .walking
    @State private var lastMenuSelection: Int = 1
    @State private var pendingButton: GameButton? = nil
    @State private var screenBeforeEvolution: WalkerScreen = .walking

    // Live clock for the bottom bar
    @State private var now = Date()
    private let clockTimer = Timer.publish(every: 1, on: .main, in: .common).autoconnect()

    var body: some View {
        GeometryReader { geo in
            // Pre-compute the LCD inner area height once so every child uses the same value.
            let lcdBezelH  = geo.size.height * 0.50        // total bezel zone
            let lcdInnerH  = lcdBezelH - 6                 // subtract 3 px bezel each side
            let redH       = geo.size.height * 0.24
            let buttonsH   = geo.size.height * 0.26

            ZStack(alignment: .top) {

                // ── LAYER 0: Static shell ────────────────────────────────────
                VStack(spacing: 0) {
                    Color.pokeRed.frame(height: redH)
                    Color.pokeBand.frame(height: lcdBezelH)
                    Color.pokeWhite
                }
                .frame(width: geo.size.width, height: geo.size.height)

                // ── LAYER 1: LCD content (only this changes) ─────────────────
                VStack(spacing: 0) {
                    Color.clear.frame(height: redH)

                    ZStack {
                        RoundedRectangle(cornerRadius: 9)
                            .fill(Color.pokeBand)

                        lcdContent(lcdInnerH: lcdInnerH, screenW: geo.size.width)
                            .frame(width: geo.size.width - 12, height: lcdInnerH)
                            .clipShape(RoundedRectangle(cornerRadius: 6))
                            .padding(3)
                    }
                    .frame(width: geo.size.width - 6, height: lcdBezelH)

                    Spacer()
                }
                .frame(width: geo.size.width, height: geo.size.height)

                // ── LAYER 2: Buttons (always on top) ─────────────────────────
                VStack(spacing: 0) {
                    Spacer()
                    HStack(spacing: 0) {
                        Spacer()
                        PokéButton(symbol: "◀", size: 36) { leftButtonTapped() }
                        Spacer()
                        PokéButton(symbol: nil,  size: 40, action: { centerButtonTapped() }, longAction: { centerButtonLongPressed() })
                        Spacer()
                        PokéButton(symbol: "▶", size: 36) { rightButtonTapped() }
                        Spacer()
                    }
                    .frame(width: geo.size.width, height: buttonsH)
                }
                .frame(width: geo.size.width, height: geo.size.height)
            }
            .frame(width: geo.size.width, height: geo.size.height)
        }
        .ignoresSafeArea()
        .persistentSystemOverlays(.hidden)
        .onReceive(clockTimer) { date in now = date }
        .onReceive(gsm.$pendingEvolution.compactMap { $0 }) { evo in
            screenBeforeEvolution = screen
            gsm.pendingEvolution = nil
            goTo(.evolutionCutscene(from: evo.from, to: evo.to))
            // Apply the evolution in game state
            gsm.evolveActivePokemon(into: evo.to)
        }
    }

    // MARK: - Button actions

    private func leftButtonTapped() {
        WKInterfaceDevice.current().play(.click)
        withAnimation(.easeInOut(duration: 0.12)) {
            switch screen {
            case .walking:
                screen = .menu(selection: 6)
            case .menu(let s):
                screen = s > 1 ? .menu(selection: s - 1) : .walking
            case .radar, .dowsing, .team, .parameters:
                pendingButton = .left
            case .status, .bag:
                screen = .menu(selection: lastMenuSelection)
            case .evolutionCutscene:
                pendingButton = .left
            }
        }
    }

    private func centerButtonTapped() {
        WKInterfaceDevice.current().play(.click)
        withAnimation(.easeInOut(duration: 0.12)) {
            switch screen {
            case .walking:
                screen = .menu(selection: 3)
            case .menu(let s):
                executeMenuSelection(s)
            case .radar, .dowsing, .team, .parameters:
                pendingButton = .center
            case .status, .bag:
                screen = .walking
            case .evolutionCutscene:
                pendingButton = .center
            }
        }
    }

    private func centerButtonLongPressed() {
        guard case .team = screen else { return }
        WKInterfaceDevice.current().play(.directionUp)
        pendingButton = .centerLong
    }

    private func rightButtonTapped() {
        WKInterfaceDevice.current().play(.click)
        withAnimation(.easeInOut(duration: 0.12)) {
            switch screen {
            case .walking:
                screen = .menu(selection: 1)
            case .menu(let s):
                screen = s < 6 ? .menu(selection: s + 1) : .walking
            case .radar, .dowsing, .team:
                pendingButton = .right
            case .status, .bag, .parameters:
                break
            case .evolutionCutscene:
                pendingButton = .right
            }
        }
    }

    private func executeMenuSelection(_ selection: Int) {
        let destination: WalkerScreen?
        switch selection {
        case 1: destination = .radar
        case 2: destination = .dowsing
        case 4: destination = .status
        case 5: destination = .team
        case 6: destination = .parameters
        default: destination = nil
        }
        if let dest = destination {
            lastMenuSelection = selection
            screen = dest
        }
    }

    // MARK: - LCD content switcher

    @ViewBuilder
    private func lcdContent(lcdInnerH: CGFloat, screenW: CGFloat) -> some View {
        switch screen {
        case .walking:
            walkingView(lcdInnerH: lcdInnerH, screenW: screenW)
                .transition(.opacity)

        case .menu(let sel):
            WalkerMenuView(selection: sel, currentWatts: gsm.state.currentWatts)
                .transition(.opacity)

        case .radar:
            PokeRadarView(onBack: { goTo(.walking) }, buttonEvent: $pendingButton)
                .transition(.opacity)

        case .dowsing:
            DowsingView(onBack: { goTo(.walking) }, buttonEvent: $pendingButton)
                .transition(.opacity)

        case .status:
            StatusView(onBack: { goTo(.walking) })
                .transition(.opacity)

        case .bag:
            BagView(onBack: { goTo(.walking) })
                .transition(.opacity)

        case .team:
            TeamView(
                onBack: { goTo(.menu(selection: lastMenuSelection)) },
                onPokemonSelected: { goTo(.walking) },
                buttonEvent: $pendingButton,
                onEvolution: { from, to in
                    screenBeforeEvolution = .team
                    goTo(.evolutionCutscene(from: from, to: to))
                }
            )
            .transition(.opacity)

        case .parameters:
            ParametersView(onBack: { goTo(.menu(selection: lastMenuSelection)) }, onWalking: { goTo(.walking) }, buttonEvent: $pendingButton)
                .transition(.opacity)

        case .evolutionCutscene(let from, let to):
            EvolutionView(
                fromSpecies: from,
                toSpecies: to,
                onDismiss: { goTo(screenBeforeEvolution == .team ? .team : .walking) },
                buttonEvent: $pendingButton
            )
            .transition(.opacity)
        }
    }

    private func goTo(_ destination: WalkerScreen) {
        withAnimation(.easeInOut(duration: 0.12)) {
            pendingButton = nil
            screen = destination
        }
    }

    // MARK: - Date/time helpers

    private var dateString: String {
        let f = DateFormatter()
        f.dateFormat = "MMM d"
        return f.string(from: now).uppercased()
    }

    // MARK: - Walking screen

    private func walkingView(lcdInnerH: CGFloat, screenW: CGFloat) -> some View {
        let bottomBarH: CGFloat = 26
        let dividerH:   CGFloat = 1.5
        let spriteZoneH = lcdInnerH - bottomBarH - dividerH

        // Size sprite to fit within the zone preserving the 64×48 aspect ratio
        let maxSpriteW = screenW * 0.60
        let maxSpriteH = spriteZoneH * 0.92
        let spriteW = min(maxSpriteW, maxSpriteH * (64.0 / 48.0))
        let spriteH = spriteW * (48.0 / 64.0)

        return VStack(spacing: 0) {

            // Sprite + environment zone
            ZStack(alignment: .bottom) {
                Color.lcdBg

                // Ground strip
                Color.lcdLine.opacity(0.45)
                    .frame(height: 5)

                // Road environment decoration
                HStack(alignment: .bottom, spacing: 0) {
                    if let imageName = gsm.currentRoad.previewImageName {
                        Image(imageName)
                            .interpolation(.none)
                            .resizable()
                            .scaledToFit()
                            .frame(height: 28)
                            .blendMode(.multiply)
                            .padding(.leading, 5)
                            .padding(.bottom, 5)
                    } else {
                        HStack(alignment: .bottom, spacing: 3) {
                            PixelTree(width: 11, height: 20)
                            PixelTree(width:  8, height: 13)
                            PixelTree(width: 10, height: 17)
                        }
                        .padding(.leading, 5)
                        .padding(.bottom, 5)
                    }
                    Spacer()
                }

                // Pokémon walking animation + happiness bubble
                HStack {
                    Spacer()
                    AnimatedSpriteView(
                        species: gsm.activePokemon.species,
                        width:  spriteW,
                        height: spriteH
                    )
                    .padding(.bottom, 5)
                    .padding(.trailing, 2)
                    .overlay(alignment: .topLeading) {
                        if let icon = happinessBubbleIcon(gsm.activePokemon.happiness) {
                            HappySpeechBubble(icon: icon)
                                .offset(x: -4, y: 4)
                        }
                    }
                }
            }
            .frame(height: spriteZoneH)

            // LCD divider
            Rectangle()
                .fill(Color.lcdInk)
                .frame(height: dividerH)

            // Date (left) + Step count (right)
            HStack(spacing: 4) {
                Text(dateString)
                    .pixelFont(size: 9)
                    .foregroundColor(.lcdInk)
                Spacer()
                Text("\(gsm.sessionSteps)")
                    .pixelFont(size: 11)
                    .foregroundColor(.lcdInk)
                    .monospacedDigit()
            }
            .padding(.horizontal, 10)
            .frame(height: bottomBarH)
            .background(Color.lcdDateBg)
        }
    }
}

// MARK: - Sub-components

private struct PixelTree: View {
    let width: CGFloat
    let height: CGFloat

    var body: some View {
        VStack(spacing: 0) {
            Rectangle()
                .fill(Color.lcdInk)
                .frame(width: width, height: height * 0.70)
            Rectangle()
                .fill(Color.lcdInk)
                .frame(width: max(3, width * 0.33), height: height * 0.30)
        }
    }
}

private enum BubbleIcon {
    case heart, note
    var symbol: String { self == .heart ? "♥" : "♪" }
}

private func happinessBubbleIcon(_ happiness: Int) -> BubbleIcon? {
    if happiness >= GameConstants.happinessTierHigh   { return .heart }
    if happiness >= GameConstants.happinessTierMedHigh    { return .note  }
    return nil
}

/// Speech-bubble shape with a small downward tail at the bottom-right,
/// pointing toward the Pokémon sprite below-right.
private struct SpeechBubbleShape: Shape {
    func path(in rect: CGRect) -> Path {
        let r: CGFloat    = 3
        let tailH: CGFloat = 4
        let bH = rect.height - tailH          // bubble body height
        let tailR = rect.width - r - 1        // tail right base x
        let tailL = tailR - 5                 // tail left base x
        let tailTip = (tailL + tailR) / 2     // tail tip x (centred)

        var p = Path()
        p.move(to: CGPoint(x: r, y: 0))
        p.addLine(to: CGPoint(x: rect.width - r, y: 0))
        p.addArc(center: CGPoint(x: rect.width - r, y: r), radius: r,
                 startAngle: .degrees(-90), endAngle: .degrees(0), clockwise: false)
        p.addLine(to: CGPoint(x: rect.width, y: bH - r))
        p.addArc(center: CGPoint(x: rect.width - r, y: bH - r), radius: r,
                 startAngle: .degrees(0), endAngle: .degrees(90), clockwise: false)
        // Bottom edge with triangular tail
        p.addLine(to: CGPoint(x: tailR, y: bH))
        p.addLine(to: CGPoint(x: tailTip, y: rect.height))   // tail tip
        p.addLine(to: CGPoint(x: tailL, y: bH))
        p.addLine(to: CGPoint(x: r, y: bH))
        p.addArc(center: CGPoint(x: r, y: bH - r), radius: r,
                 startAngle: .degrees(90), endAngle: .degrees(180), clockwise: false)
        p.addLine(to: CGPoint(x: 0, y: r))
        p.addArc(center: CGPoint(x: r, y: r), radius: r,
                 startAngle: .degrees(180), endAngle: .degrees(270), clockwise: false)
        p.closeSubpath()
        return p
    }
}

private struct HappySpeechBubble: View {
    let icon: BubbleIcon
    private let bodyH: CGFloat = 14
    private let tailH: CGFloat = 4
    private let width: CGFloat = 20

    var body: some View {
        ZStack {
            SpeechBubbleShape()
                .stroke(Color.lcdInk, lineWidth: 1.5)
            Text(icon.symbol)
                .font(.system(size: 9, weight: .bold))
                .foregroundColor(.lcdInk)
                .offset(y: -tailH / 2)   // centre text in the bubble body, not the tail
        }
        .frame(width: width, height: bodyH + tailH)
    }
}

struct PokéButton: View {
    let symbol: String?
    var size: CGFloat = 36
    let action: () -> Void
    var longAction: (() -> Void)? = nil

    var body: some View {
        Button(action: action) {
            ZStack {
                Circle()
                    .fill(Color.black.opacity(0.18))
                    .frame(width: size + 4, height: size + 4)
                Circle()
                    .fill(
                        LinearGradient(
                            colors: [Color.white, Color(white: 0.82)],
                            startPoint: .top,
                            endPoint: .bottom
                        )
                    )
                    .frame(width: size, height: size)
                Circle()
                    .strokeBorder(Color.gray.opacity(0.35), lineWidth: 1)
                    .frame(width: size, height: size)
                if let sym = symbol {
                    Text(sym)
                        .font(.system(size: size * 0.28, weight: .semibold))
                        .foregroundColor(Color.lcdInk.opacity(0.55))
                }
            }
        }
        .buttonStyle(.plain)
        .simultaneousGesture(
            LongPressGesture(minimumDuration: 0.7)
                .onEnded { _ in longAction?() }
        )
    }
}
