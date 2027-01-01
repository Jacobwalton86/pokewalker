import SwiftUI

@main
struct PokeWalkerApp: App {
    var body: some Scene {
        WindowGroup {
            ContentView()
        }
    }
}

struct ContentView: View {
    var body: some View {
        VStack(spacing: 12) {
            Image(systemName: "applewatch")
                .font(.system(size: 48))
            Text("PokeWalker")
                .font(.title.bold())
            Text("Open PokeWalker on your Apple Watch to start walking.")
                .multilineTextAlignment(.center)
                .foregroundStyle(.secondary)
        }
        .padding()
    }
}
