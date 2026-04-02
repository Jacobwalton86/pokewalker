import SwiftUI
import WatchKit

private enum DowsingPhase {
    case searching
    case hint(direction: HintDirection)
    case found(Item)
    case empty
    case bagFull
}

enum HintDirection: CaseIterable {
    case north, south, east, west

    var symbol: String {
        switch self {
        case .north: return "↑"
        case .south: return "↓"
        case .east:  return "→"
        case .west:  return "←"
        }
    }

    var label: String {
        switch self {
        case .north: return "NORTH"
        case .south: return "SOUTH"
        case .east:  return "EAST"
        case .west:  return "WEST"
        }
    }
}

struct DowsingView: View {

    @EnvironmentObject var gsm: GameStateManager
    let onBack: () -> Void

    @State private var phase: DowsingPhase = .searching
    @State private var attemptsLeft: Int = 2
    @State private var pendingItem: Item? = nil
    @State private var pulsing: Bool = false

    var body: some View {
        ZStack {
            Color.lcdBg.ignoresSafeArea()

            switch phase {
            case .searching:
                searchingView

            case .hint(let direction):
                hintView(direction)

            case .found(let item):
                ItemFoundView(item: item) {
                    gsm.addItemToBag(item)
                    onBack()
                }

            case .empty:
                emptyView

            case .bagFull:
                bagFullView
            }
        }
        .onAppear { startDowsing() }
    }

    // MARK: - Phase views

    private var searchingView: some View {
        VStack(spacing: 12) {
            Spacer()
            Image(systemName: "scope")
                .font(.system(size: 32))
                .foregroundColor(.walkerAccent)
                .opacity(pulsing ? 0.4 : 1.0)
                .onAppear {
                    withAnimation(.easeInOut(duration: 0.8).repeatForever(autoreverses: true)) {
                        pulsing = true
                    }
                }
            Text("DOWSING...")
                .pixelFont(size: 8)
                .foregroundColor(.lcdInk)
            Text("\(attemptsLeft) search left")
                .pixelFont(size: 6)
                .foregroundColor(.lcdDim)
            Spacer()
        }
    }

    private func hintView(_ direction: HintDirection) -> some View {
        VStack(spacing: 10) {
            Spacer()
            Text("SIGNAL!")
                .pixelFont(size: 9)
                .foregroundColor(.walkerRare)
            Text(direction.symbol)
                .font(.system(size: 48))
                .foregroundColor(.walkerAccent)
            Text("TO THE \(direction.label)")
                .pixelFont(size: 6)
                .foregroundColor(.lcdInk)
            Spacer()

            if attemptsLeft > 0 {
                Button {
                    continueSearch()
                } label: {
                    Text("SEARCH AGAIN")
                        .pixelFont(size: 6)
                        .foregroundColor(.black)
                        .padding(.horizontal, 12)
                        .padding(.vertical, 7)
                        .background(Capsule().fill(Color.walkerAccent))
                }
                .buttonStyle(.plain)
                .padding(.bottom, 8)
            } else {
                Text("NO ATTEMPTS LEFT")
                    .pixelFont(size: 6)
                    .foregroundColor(.lcdDim)
                    .padding(.bottom, 12)
                Button { onBack() } label: {
                    Text("BACK")
                        .pixelFont(size: 6)
                        .foregroundColor(.lcdInk)
                }
                .buttonStyle(.plain)
                .padding(.bottom, 8)
            }
        }
    }

    private var emptyView: some View {
        VStack(spacing: 10) {
            Spacer()
            Image(systemName: "magnifyingglass")
                .font(.system(size: 28))
                .foregroundColor(.lcdDim)
            Text("NOTHING\nFOUND")
                .pixelFont(size: 8)
                .foregroundColor(.lcdDim)
                .multilineTextAlignment(.center)
            Spacer()
            Button { onBack() } label: {
                Text("OK")
                    .pixelFont(size: 8)
                    .foregroundColor(.black)
                    .padding(.horizontal, 24)
                    .padding(.vertical, 8)
                    .background(Capsule().fill(Color.walkerAccent))
            }
            .buttonStyle(.plain)
            .padding(.bottom, 8)
        }
    }

    private var bagFullView: some View {
        VStack(spacing: 10) {
            Spacer()
            Image(systemName: "bag.fill")
                .font(.system(size: 28))
                .foregroundColor(.lcdDim)
            Text("BAG FULL!")
                .pixelFont(size: 9)
                .foregroundColor(.red)
            Text("Max 3 items")
                .pixelFont(size: 6)
                .foregroundColor(.lcdDim)
            Spacer()
            Button { onBack() } label: {
                Text("OK")
                    .pixelFont(size: 8)
                    .foregroundColor(.black)
                    .padding(.horizontal, 24)
                    .padding(.vertical, 8)
                    .background(Capsule().fill(Color.walkerAccent))
            }
            .buttonStyle(.plain)
            .padding(.bottom, 8)
        }
    }

    // MARK: - Dowsing logic

    private func startDowsing() {
        guard gsm.state.bag.count < 3 else {
            phase = .bagFull
            return
        }
        gsm.recordDowsingUse()
        attemptsLeft = 1

        if Double.random(in: 0..<1) < 0.5 {
            pendingItem = gsm.currentRoute.itemPool.randomElement()
        }

        Task {
            try? await Task.sleep(for: .seconds(1.0))
            if pendingItem != nil {
                let hint = HintDirection.allCases.randomElement()!
                phase = .hint(direction: hint)
            } else {
                phase = .empty
            }
        }
    }

    private func continueSearch() {
        attemptsLeft -= 1
        phase = .searching

        Task {
            try? await Task.sleep(for: .seconds(1.0))
            if let item = pendingItem {
                phase = .found(item)
                pendingItem = nil
            } else {
                phase = .empty
            }
        }
    }
}
