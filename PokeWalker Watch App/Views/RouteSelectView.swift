import SwiftUI

struct RouteSelectView: View {

  @EnvironmentObject var gsm: GameStateManager
  let onBack: () -> Void
  let onConfirm: () -> Void
  @Binding var buttonEvent: GameButton?

  @State private var selectedIndex: Int = 0

  private var roads: [Road] { Road.all }

  var body: some View {
    ZStack {
      Color.lcdBg

      VStack(spacing: 0) {
        Text("CHOOSE ROAD")
          .pixelFont(size: 7)
          .foregroundColor(.lcdDim)
          .padding(.vertical, 4)

        Rectangle()
          .fill(Color.lcdLine.opacity(0.4))
          .frame(height: 1)

        CrownSelector(count: roads.count, selectedIndex: $selectedIndex) {
          WindowedListView(count: roads.count, selectedIndex: selectedIndex) { i in
            roadRow(roads[i])
          }
        }
      }
    }
    .onAppear {
      if let idx = roads.firstIndex(where: { $0.id == gsm.state.currentRoadID }) {
        selectedIndex = idx
      }
    }
    .onChange(of: buttonEvent) { _, event in
      guard let event else { return }
      buttonEvent = nil
      handleButton(event)
    }
  }

  private func roadRow(_ road: Road) -> some View {
    let isUnlocked = road.wattsRequired <= gsm.state.totalWatts
    let isActive = road.id == gsm.state.currentRoadID

    return HStack(spacing: 8) {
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
    }
    .padding(.horizontal, 10)
    .opacity(isUnlocked ? 1.0 : 0.5)
  }

  // MARK: - Button handling

  private func handleButton(_ event: GameButton) {
    switch event {
    case .left:
      onBack()
    case .center:
      let road = roads[selectedIndex]
      guard road.wattsRequired <= gsm.state.totalWatts else { return }
      gsm.setRoad(road)
      onConfirm()
    case .right, .centerLong:
      break
    }
  }
}
