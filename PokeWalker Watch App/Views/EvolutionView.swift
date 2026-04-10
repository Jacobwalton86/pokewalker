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

// MARK: - Eevee choice screen

/// Shows 3 Eeveelution options; player uses left/right to cycle, center to confirm.
struct EeveeChoiceView: View {

    let options: [PokemonSpecies]       // [vaporeon, jolteon, flareon]
    let stone: Item
    let onChoice: (PokemonSpecies) -> Void
    let onCancel: () -> Void

    @Binding var buttonEvent: GameButton?
    @State private var selectedIndex: Int = 0

    var body: some View {
        ZStack {
            Color.lcdBg.ignoresSafeArea()

            VStack(spacing: 4) {
                Text("EVOLVE INTO?")
                    .pixelFont(size: 7)
                    .foregroundColor(.lcdInk)

                if !options.isEmpty {
                    let chosen = options[selectedIndex]

                    PixelSpriteView(imageName: chosen.spriteName,
                                    width: SpriteConstants.smallWidth,
                                    height: SpriteConstants.smallHeight)

                    Text(chosen.displayName.uppercased())
                        .pixelFont(size: 8)
                        .foregroundColor(.lcdInk)

                    HStack(spacing: 8) {
                        Text("◀")
                            .pixelFont(size: 6)
                            .foregroundColor(selectedIndex > 0 ? .lcdInk : .lcdDim)
                        Text("●")
                            .pixelFont(size: 6)
                            .foregroundColor(.lcdInk)
                        Text("▶")
                            .pixelFont(size: 6)
                            .foregroundColor(selectedIndex < options.count - 1 ? .lcdInk : .lcdDim)
                    }
                }
            }
            .padding(.vertical, 8)
        }
        .onChange(of: buttonEvent) { _, event in
            guard let event else { return }
            buttonEvent = nil
            switch event {
            case .left:
                if selectedIndex > 0 {
                    selectedIndex -= 1
                } else {
                    onCancel()
                }
            case .right:
                if selectedIndex < options.count - 1 {
                    selectedIndex += 1
                }
            case .center:
                guard !options.isEmpty else { return }
                onChoice(options[selectedIndex])
            case .centerLong:
                break
            }
        }
    }
}
