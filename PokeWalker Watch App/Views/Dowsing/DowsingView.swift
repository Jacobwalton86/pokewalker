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
    @Binding var buttonEvent: GameButton?

    @State private var phase: DowsingPhase = .searching
    @State private var attemptsLeft: Int = 2
    @State private var pendingItem: Item? = nil
    @State private var pulsing: Bool = false

    var body: some View {
        ZStack {
            Color.lcdBg

            switch phase {
            case .searching:
                searchingView

            case .hint(let direction):
                hintView(direction)

            case .found(let item):
                ItemFoundView(item: item)

            case .empty:
                emptyView

            case .bagFull:
                bagFullView
            }
        }
        .onAppear { startDowsing() }
        .onChange(of: buttonEvent) { _, event in
            guard let event else { return }
            buttonEvent = nil
            handleButtonEvent(event)
        }
    }

    // MARK: - Button handling

    private func handleButtonEvent(_ event: GameButton) {
        switch phase {
        case .hint:
            switch event {
            case .center:
                if attemptsLeft > 0 { continueSearch() } else { onBack() }
            case .left, .right:
                onBack()
            }
        case .found(let item):
            if event == .center {
                gsm.addItemToBag(item)
                onBack()
            }
        case .empty, .bagFull:
            onBack()
        case .searching:
            break
        }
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
        VStack(spacing: 0) {
            Text("SIGNAL!")
                .pixelFont(size: 9)
                .foregroundColor(.walkerRare)
                .padding(.top, 10)

            Spacer()

            Text(direction.symbol)
                .font(.system(size: 38))
                .foregroundColor(.walkerAccent)
            Text("TO THE \(direction.label)")
                .pixelFont(size: 6)
                .foregroundColor(.lcdInk)
                .padding(.top, 4)

            Spacer()

            // Button guide
            Rectangle()
                .fill(Color.lcdLine)
                .frame(height: 1)

            HStack(spacing: 0) {
                Text("BACK")
                    .foregroundColor(.lcdDim)
                    .frame(maxWidth: .infinity)
                if attemptsLeft > 0 {
                    Text("SEARCH")
                        .foregroundColor(.walkerAccent)
                        .frame(maxWidth: .infinity)
                } else {
                    Text("BACK")
                        .foregroundColor(.lcdDim)
                        .frame(maxWidth: .infinity)
                }
                Text("BACK")
                    .foregroundColor(.lcdDim)
                    .frame(maxWidth: .infinity)
            }
            .font(.custom("PressStart2P-Regular", size: 5))
            .padding(.vertical, 6)
            .background(Color.lcdDateBg)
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
                .font(.custom("PressStart2P-Regular", size: 5))
                .foregroundColor(.lcdDim)
                .padding(.vertical, 6)
                .frame(maxWidth: .infinity)
                .background(Color.lcdDateBg)
        }
    }

    private var bagFullView: some View {
        VStack(spacing: 0) {
            Spacer()
            Image(systemName: "bag.fill")
                .font(.system(size: 28))
                .foregroundColor(.lcdDim)
            Text("BAG FULL!")
                .pixelFont(size: 9)
                .foregroundColor(.red)
                .padding(.top, 6)
            Text("Max 3 items")
                .pixelFont(size: 6)
                .foregroundColor(.lcdDim)
                .padding(.top, 4)
            Spacer()

            Rectangle()
                .fill(Color.lcdLine)
                .frame(height: 1)
            Text("PRESS ANY BUTTON")
                .font(.custom("PressStart2P-Regular", size: 5))
                .foregroundColor(.lcdDim)
                .padding(.vertical, 6)
                .frame(maxWidth: .infinity)
                .background(Color.lcdDateBg)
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
