import SwiftUI

@main
struct PokeWalkerApp: App {

    @StateObject private var gsm = GameStateManager()
    @StateObject private var pedometer = PedometerManager()

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environmentObject(gsm)
                .environmentObject(pedometer)
        }
    }
}
