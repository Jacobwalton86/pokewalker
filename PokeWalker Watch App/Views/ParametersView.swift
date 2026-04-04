import SwiftUI

struct ParametersView: View {

    @EnvironmentObject var gsm: GameStateManager
    let onBack: () -> Void
    @State private var showRoadSelect = false

    var body: some View {
        ZStack {
            Color.lcdBg.ignoresSafeArea()

            if showRoadSelect {
                RouteSelectView(onBack: { showRoadSelect = false })
            } else {
                mainView
            }
        }
    }

    // MARK: - Main screen

    private var mainView: some View {
        VStack(spacing: 0) {
            Text("PARAMETERS")
                .pixelFont(size: 7)
                .foregroundColor(.lcdInk)
                .padding(.top, 8)
                .padding(.bottom, 6)

            Rectangle()
                .fill(Color.lcdLine.opacity(0.5))
                .frame(height: 1)

            Spacer()

            Button {
                showRoadSelect = true
            } label: {
                HStack(spacing: 8) {
                    Image("UI/menu_radar")
                        .interpolation(.none)
                        .resizable()
                        .scaledToFit()
                        .frame(width: 16, height: 16)
                        .blendMode(.multiply)
                    Text("CHANGE ROAD")
                        .pixelFont(size: 7)
                        .foregroundColor(.lcdInk)
                }
            }
            .buttonStyle(.plain)

            Spacer()
        }
    }
}
