import SwiftUI

struct ParametersView: View {

    @EnvironmentObject var gsm: GameStateManager
    let onBack: () -> Void
    @State private var confirming = false
    @State private var showRoadSelect = false

    var body: some View {
        ZStack {
            Color.lcdBg.ignoresSafeArea()

            if showRoadSelect {
                RouteSelectView(onBack: { showRoadSelect = false })
            } else if confirming {
                confirmView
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
                .frame(height: 12)

            Button {
                confirming = true
            } label: {
                HStack(spacing: 8) {
                    Image("UI/menu_settings")
                        .interpolation(.none)
                        .resizable()
                        .scaledToFit()
                        .frame(width: 16, height: 16)
                        .blendMode(.multiply)
                    Text("CHANGE PAL")
                        .pixelFont(size: 7)
                        .foregroundColor(.lcdInk)
                }
            }
            .buttonStyle(.plain)

            Spacer()
        }
    }

    // MARK: - Confirmation screen

    private var confirmView: some View {
        VStack(spacing: 8) {
            Spacer()

            Text("CHANGE PAL?")
                .pixelFont(size: 7)
                .foregroundColor(.lcdInk)
                .multilineTextAlignment(.center)

            Text("PAL DATA\nWILL BE LOST")
                .pixelFont(size: 5)
                .foregroundColor(.lcdDim)
                .multilineTextAlignment(.center)
                .lineSpacing(3)

            HStack(spacing: 20) {
                Button {
                    confirming = false
                } label: {
                    Text("NO")
                        .pixelFont(size: 8)
                        .foregroundColor(.lcdDim)
                }
                .buttonStyle(.plain)

                Button {
                    gsm.resetForNewStarter()
                } label: {
                    Text("YES")
                        .pixelFont(size: 8)
                        .foregroundColor(.lcdInk)
                }
                .buttonStyle(.plain)
            }

            Spacer()
        }
    }
}
