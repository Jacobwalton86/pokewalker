import SwiftUI

struct ContentView: View {

    @EnvironmentObject var gsm: GameStateManager
    @EnvironmentObject var pedometer: PedometerManager
    @Environment(\.scenePhase) var scenePhase

    var body: some View {
        Group {
            if !gsm.state.hasChosenStarter {
                StarterSelectView()
            } else {
                MainView()
            }
        }
        .background(Color.walkerBackground)
        .onReceive(pedometer.$sessionSteps) { steps in
            gsm.applyPedometerUpdate(steps: steps)
        }
        .onChange(of: scenePhase) { _, phase in
            switch phase {
            case .active:
                gsm.checkAndResetSessionIfNeeded()
                let sessionStart = gsm.state.lastSessionDate
                pedometer.startTracking(from: sessionStart)
            case .background, .inactive:
                gsm.save()
            default:
                break
            }
        }
    }
}
