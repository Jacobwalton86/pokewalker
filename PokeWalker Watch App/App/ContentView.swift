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
        .onChange(of: gsm.state.hasChosenStarter) { _, hasChosen in
            guard hasChosen else { return }
            // Pedometer baseline was just anchored to Date() in completeStarterSelection.
            // Restart tracking from that anchor so no pre-selection steps are credited.
            pedometer.restartSession(from: gsm.state.lastSessionDate)
        }
        .onChange(of: scenePhase) { _, phase in
            switch phase {
            case .active:
                gsm.checkAndResetSessionIfNeeded()
                let sessionStart = gsm.state.lastSessionDate
                pedometer.startTracking(from: sessionStart)
            case .background, .inactive:
                pedometer.stopTracking()
                gsm.save()
            default:
                break
            }
        }
    }
}
