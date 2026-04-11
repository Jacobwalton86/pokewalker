import SwiftUI
import WatchKit

// MARK: - Evolution cutscene

/// Full-screen evolution animation: old sprite → flash → new sprite → name.
/// `onDismiss` is called when the player presses center to continue.
struct EvolutionView: View {

    let fromSpecies: PokemonSpecies
    let toSpecies: PokemonSpecies
    let onDismiss: () -> Void

    @Binding var buttonEvent: GameButton?

    // Animation phases
    @State private var phase: EvolutionPhase = .showOld
    @State private var flashOpacity: Double = 0

    private enum EvolutionPhase {
        case showOld
        case flashing
        case showNew
    }

    var body: some View {
        ZStack {
            Color.lcdBg.ignoresSafeArea()

            VStack(spacing: 6) {
                Text("EVOLVING!")
                    .pixelFont(size: 8)
                    .foregroundColor(.lcdInk)

                ZStack {
                    switch phase {
                    case .showOld:
                        PixelSpriteView(imageName: fromSpecies.spriteName,
                                        width: SpriteConstants.standardWidth,
                                        height: SpriteConstants.standardHeight)
                            .transition(.opacity)
                    case .flashing:
                        Color.lcdBg
                            .frame(width: SpriteConstants.standardWidth,
                                   height: SpriteConstants.standardHeight)
                    case .showNew:
                        PixelSpriteView(imageName: toSpecies.spriteName,
                                        width: SpriteConstants.standardWidth,
                                        height: SpriteConstants.standardHeight)
                            .transition(.opacity)
                    }
                }
                .frame(width: SpriteConstants.standardWidth,
                       height: SpriteConstants.standardHeight)

                if phase == .showNew {
                    VStack(spacing: 2) {
                        Text("\(fromSpecies.displayName.uppercased())")
                            .pixelFont(size: 6)
                            .foregroundColor(.lcdDim)
                        Text("→ \(toSpecies.displayName.uppercased())!")
                            .pixelFont(size: 7)
                            .foregroundColor(.lcdInk)
                    }
                    .transition(.opacity)
                }

                if phase == .showNew {
                    Text("● CONTINUE")
                        .pixelFont(size: 6)
                        .foregroundColor(.lcdDim)
                        .padding(.top, 2)
                        .transition(.opacity)
                }
            }
            .padding(.vertical, 8)
        }
        .onAppear { startAnimation() }
        .onChange(of: buttonEvent) { _, event in
            guard let event else { return }
            buttonEvent = nil
            if phase == .showNew, event == .center {
                onDismiss()
            }
        }
    }

    private func startAnimation() {
        // Show old sprite briefly, then triple-flash, then reveal new sprite
        Task {
            try? await Task.sleep(for: .seconds(1.0))
            withAnimation(.easeInOut(duration: 0.15)) { phase = .flashing }
            try? await Task.sleep(for: .milliseconds(150))
            withAnimation(.easeInOut(duration: 0.15)) { phase = .flashing }
            try? await Task.sleep(for: .milliseconds(150))
            withAnimation(.easeInOut(duration: 0.15)) { phase = .flashing }
            try? await Task.sleep(for: .milliseconds(150))
            withAnimation(.easeIn(duration: 0.3)) { phase = .showNew }
            WKInterfaceDevice.current().play(.notification)
        }
    }
}

