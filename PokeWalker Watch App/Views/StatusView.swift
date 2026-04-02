import SwiftUI

struct StatusView: View {

    @EnvironmentObject var gsm: GameStateManager
    let onBack: () -> Void

    var body: some View {
        ZStack {
            Color.lcdBg.ignoresSafeArea()

            ScrollView {
                VStack(alignment: .leading, spacing: 10) {
                    HStack {
                        Text(gsm.activePokemon.species.displayName.uppercased())
                            .pixelFont(size: 9)
                            .foregroundColor(.lcdInk)
                        Spacer()
                        Text("Lv\(gsm.activePokemon.level)")
                            .pixelFont(size: 9)
                            .foregroundColor(.lcdDim)
                    }

                    VStack(alignment: .leading, spacing: 3) {
                        Text("EXP")
                            .pixelFont(size: 6)
                            .foregroundColor(.lcdDim)
                        ExpBarView(progress: gsm.activePokemon.levelProgress)
                        Text("\(gsm.activePokemon.exp - gsm.activePokemon.expForCurrentLevel) / \(gsm.activePokemon.expForNextLevel - gsm.activePokemon.expForCurrentLevel)")
                            .pixelFont(size: 5)
                            .foregroundColor(.lcdDim)
                    }

                    divider
                    statRow("HAPPY", value: "\(gsm.activePokemon.happiness)/255")

                    divider
                    statRow("STEPS TODAY",    value: "\(gsm.state.sessionSteps)")
                    statRow("WATTS TODAY",    value: "\(gsm.state.sessionWatts)W")
                    statRow("CAUGHT",         value: "\(gsm.state.sessionCatches)/3")
                    statRow("ITEMS FOUND",    value: "\(gsm.state.bag.count)/3")

                    divider
                    statRow("TOTAL WATTS",    value: "\(gsm.state.totalWatts)W")
                    statRow("LIFETIME STEPS", value: "\(gsm.state.lifetimeSteps)")

                    if !gsm.state.capturedThisSession.isEmpty {
                        divider
                        Text("CAUGHT TODAY")
                            .pixelFont(size: 6)
                            .foregroundColor(.lcdDim)
                        ForEach(gsm.state.capturedThisSession) { poke in
                            HStack {
                                Text("• \(poke.species.displayName.uppercased())")
                                    .pixelFont(size: 6)
                                    .foregroundColor(.lcdInk)
                                Spacer()
                                Text("Lv\(poke.level)")
                                    .pixelFont(size: 6)
                                    .foregroundColor(.lcdDim)
                            }
                        }
                    }
                }
                .padding(.horizontal, 12)
                .padding(.vertical, 8)
            }
        }
    }

    private var divider: some View {
        Rectangle()
            .fill(Color.lcdLine.opacity(0.5))
            .frame(height: 1)
    }

    private func statRow(_ label: String, value: String) -> some View {
        HStack {
            Text(label)
                .pixelFont(size: 6)
                .foregroundColor(.lcdDim)
            Spacer()
            Text(value)
                .pixelFont(size: 6)
                .foregroundColor(.lcdInk)
                .monospacedDigit()
        }
    }
}
