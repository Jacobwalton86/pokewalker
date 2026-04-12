import SwiftUI
import WatchKit

private enum DowsingPhase {
    case probing
    case found(Item)
    case empty
}

private let slotCount = GameConstants.dowsingSlots
private let maxDigs   = GameConstants.dowsingMaxDigs

struct DowsingView: View {

    @EnvironmentObject var gsm: GameStateManager
    let onBack: () -> Void
    @Binding var buttonEvent: GameButton?

    @State private var phase: DowsingPhase = .probing
    @State private var itemPosition: Int?  = nil
    @State private var probePosition: Int  = 2
    @State private var digsLeft: Int       = maxDigs
    @State private var dugPositions: Set<Int> = []
    /// Pre-baked noise bars for the "no item" case so the signal doesn't flicker.
    @State private var noiseMap: [Int] = Array(repeating: 1, count: slotCount)

    var body: some View {
        ZStack {
            Color.lcdBg
            switch phase {
            case .probing:
                probingView
            case .found(let item):
                ItemFoundView(item: item)
            case .empty:
                emptyView
            }
        }
        .onAppear { setup() }
        .onChange(of: buttonEvent) { _, event in
            guard let event else { return }
            buttonEvent = nil
            handleButton(event)
        }
    }

    // MARK: - Setup

    private func setup() {
        gsm.spendDowsingWatts()
        if Double.random(in: 0..<1) < GameConstants.dowsingFindChance {
            itemPosition = Int.random(in: 0..<slotCount)
        }
        noiseMap = (0..<slotCount).map { _ in Int.random(in: 1...2) }
    }

    // MARK: - Button handling

    private func handleButton(_ event: GameButton) {
        switch phase {
        case .probing:
            switch event {
            case .left:
                guard probePosition > 0 else { return }
                probePosition -= 1
                WKInterfaceDevice.current().play(.click)
            case .right:
                guard probePosition < slotCount - 1 else { return }
                probePosition += 1
                WKInterfaceDevice.current().play(.click)
            case .center:
                dig()
            case .centerLong:
                onBack()
            }
        case .found:
            guard event == .center else { return }
            if case .found(let item) = phase { gsm.addItemToBag(item) }
            onBack()
        case .empty:
            onBack()
        }
    }

    // MARK: - Dig logic

    private func dig() {
        guard digsLeft > 0, !dugPositions.contains(probePosition) else { return }
        digsLeft -= 1

        if probePosition == itemPosition {
            let item = RoadItemDrop.roll(from: gsm.currentRoad.itemPool) ?? .xcandyS
            WKInterfaceDevice.current().play(.success)
            phase = .found(item)
        } else {
            dugPositions.insert(probePosition)
            WKInterfaceDevice.current().play(.failure)
            if digsLeft == 0 {
                Task {
                    try? await Task.sleep(for: .seconds(0.6))
                    phase = .empty
                }
            }
        }
    }

    // MARK: - Signal strength (1–4 bars)

    private func signalStrength(at pos: Int) -> Int {
        guard let itemPos = itemPosition else { return noiseMap[pos] }
        switch abs(itemPos - pos) {
        case 0:  return 4
        case 1:  return 3
        case 2:  return 2
        default: return 1
        }
    }

    // MARK: - Views

    private var probingView: some View {
        VStack(spacing: 0) {
            Text("DOWSING")
                .pixelFont(size: 8)
                .foregroundColor(.lcdInk)
                .padding(.top, 8)

            Spacer()

            // Slot row
            HStack(spacing: 4) {
                ForEach(0..<slotCount, id: \.self) { i in
                    slotCell(index: i)
                }
            }
            .padding(.horizontal, 8)

            // Live signal meter for current probe position
            signalMeter(strength: signalStrength(at: probePosition))
                .padding(.top, 10)

            Text("\(digsLeft) DIG\(digsLeft == 1 ? "" : "S") LEFT")
                .pixelFont(size: 6)
                .foregroundColor(.lcdDim)
                .padding(.top, 4)

            Spacer()

            // Button legend
            Rectangle()
                .fill(Color.lcdLine)
                .frame(height: 1)
            HStack(spacing: 0) {
                Text("◄")
                    .foregroundColor(probePosition > 0 ? .walkerAccent : .lcdDim)
                    .frame(maxWidth: .infinity)
                Text("DIG")
                    .foregroundColor(dugPositions.contains(probePosition) ? .lcdDim : .walkerAccent)
                    .frame(maxWidth: .infinity)
                Text("►")
                    .foregroundColor(probePosition < slotCount - 1 ? .walkerAccent : .lcdDim)
                    .frame(maxWidth: .infinity)
            }
            .pixelFont(size: 7)
            .padding(.vertical, 6)
            .background(Color.lcdDateBg)
        }
    }

    private func slotCell(index: Int) -> some View {
        let isCurrent = index == probePosition
        let isDug     = dugPositions.contains(index)
        return ZStack {
            RoundedRectangle(cornerRadius: 2)
                .fill(isCurrent ? Color.walkerAccent.opacity(0.25) : Color.lcdDateBg)
            RoundedRectangle(cornerRadius: 2)
                .stroke(isCurrent ? Color.walkerAccent : Color.lcdLine,
                        lineWidth: isCurrent ? 1.5 : 0.8)
            Group {
                if isDug {
                    Text("×")
                        .font(.system(size: 11, weight: .bold))
                        .foregroundColor(.red.opacity(0.6))
                } else if isCurrent {
                    Text("▼")
                        .font(.system(size: 8))
                        .foregroundColor(.walkerAccent)
                }
            }
        }
        .frame(width: 22, height: 22)
    }

    private func signalMeter(strength: Int) -> some View {
        HStack(spacing: 4) {
            Text("SIG")
                .pixelFont(size: 6)
                .foregroundColor(.lcdDim)
            HStack(alignment: .bottom, spacing: 2) {
                ForEach(1...4, id: \.self) { bar in
                    RoundedRectangle(cornerRadius: 1)
                        .fill(bar <= strength ? Color.walkerAccent : Color.lcdLine)
                        .frame(width: 5, height: CGFloat(3 + bar * 3))
                }
            }
        }
    }

    private var emptyView: some View {
        VStack(spacing: 0) {
            Spacer()
            Image(systemName: "magnifyingglass")
                .font(.system(size: 28))
                .foregroundColor(.lcdDim)
            Text("NOTHING\nFOUND")
                .pixelFont(size: 8)
                .foregroundColor(.lcdDim)
                .multilineTextAlignment(.center)
                .padding(.top, 6)
            Spacer()
            Rectangle()
                .fill(Color.lcdLine)
                .frame(height: 1)
            Text("PRESS ANY BUTTON")
                .pixelFont(size: 5)
                .foregroundColor(.lcdDim)
                .padding(.vertical, 6)
                .frame(maxWidth: .infinity)
                .background(Color.lcdDateBg)
        }
    }
}
