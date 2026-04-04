import SwiftUI

struct RouteSelectView: View {

    @EnvironmentObject var gsm: GameStateManager
    let onBack: () -> Void

    var body: some View {
        ZStack {
            Color.lcdBg.ignoresSafeArea()

            ScrollView {
                VStack(spacing: 6) {
                    Text("CHOOSE ROAD")
                        .pixelFont(size: 7)
                        .foregroundColor(.lcdDim)
                        .padding(.top, 4)

                    ForEach(Road.all) { road in
                        roadRow(road)
                    }
                }
                .padding(.horizontal, 8)
                .padding(.bottom, 8)
            }
        }
    }

    @ViewBuilder
    private func roadRow(_ road: Road) -> some View {
        let isUnlocked = road.wattsRequired <= gsm.state.totalWatts
        let isActive   = road.id == gsm.state.currentRoadID

        Button {
            guard isUnlocked else { return }
            gsm.setRoad(road)
            onBack()
        } label: {
            HStack(spacing: 8) {
                Circle()
                    .fill(isActive ? Color.walkerAccent : Color.clear)
                    .frame(width: 6, height: 6)
                    .overlay(Circle().strokeBorder(Color.lcdLine, lineWidth: 1))

                VStack(alignment: .leading, spacing: 2) {
                    Text(road.name.uppercased())
                        .pixelFont(size: 6)
                        .foregroundColor(isUnlocked ? .lcdInk : .lcdDim)
                    if !isUnlocked {
                        Text("\(road.wattsRequired)W to unlock")
                            .pixelFont(size: 5)
                            .foregroundColor(.lcdDim.opacity(0.7))
                    }
                }

                Spacer()

                if isUnlocked {
                    Image(systemName: "checkmark")
                        .font(.system(size: 9))
                        .foregroundColor(.walkerAccent)
                }
            }
            .padding(.horizontal, 10)
            .padding(.vertical, 7)
            .background(isActive ? Color.lcdLine.opacity(0.2) : Color.lcdBg)
            .overlay(
                RoundedRectangle(cornerRadius: 4)
                    .strokeBorder(isActive ? Color.walkerAccent : Color.lcdLine, lineWidth: isActive ? 1.5 : 1)
            )
            .clipShape(RoundedRectangle(cornerRadius: 4))
            .opacity(isUnlocked ? 1.0 : 0.5)
        }
        .buttonStyle(.plain)
        .disabled(!isUnlocked)
    }
}
