import SwiftUI
import WatchKit

private enum DowsingPhase {
    case choosing
    case revealing(Item, at: Int)   // brief pause showing the "found" tuft sprite
    case found(Item)
    case empty
}

struct DowsingView: View {

    @EnvironmentObject var gsm: GameStateManager
    let onBack: () -> Void
    @Binding var buttonEvent: GameButton?

    @State private var phase: DowsingPhase = .choosing
    @State private var hasItem: Bool       = false
    @State private var itemPosition: Int   = 0
    @State private var cursorPosition: Int = 2
    @State private var attemptsLeft: Int   = GameConstants.dowsingAttempts
    @State private var checkedPositions: Set<Int> = []
    /// Shown after the first miss — nil until then.
    @State private var hint: HintResult?   = nil

    private let tufts = GameConstants.dowsingTufts

    var body: some View {
        ZStack {
            Color.lcdBg
            switch phase {
            case .choosing:
                choosingView
            case .revealing:
                choosingView   // same grid, tuftCell handles the found sprite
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
        hasItem      = Double.random(in: 0..<1) < GameConstants.dowsingFindChance
        itemPosition = Int.random(in: 0..<tufts)
    }

    // MARK: - Hint

    private enum HintResult {
        case near   // item is exactly 1 tuft away from the checked position
        case far    // item is 2+ tufts away
    }

    // MARK: - Button handling

    private func handleButton(_ event: GameButton) {
        switch phase {
        case .choosing, .revealing:
            switch event {
            case .left:
                guard cursorPosition > 0 else { return }
                cursorPosition -= 1
                WKInterfaceDevice.current().play(.click)
            case .right:
                guard cursorPosition < tufts - 1 else { return }
                cursorPosition += 1
                WKInterfaceDevice.current().play(.click)
            case .center:
                checkTuft()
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

    // MARK: - Check logic

    private func checkTuft() {
        guard !checkedPositions.contains(cursorPosition) else { return }
        checkedPositions.insert(cursorPosition)
        attemptsLeft -= 1

        if hasItem && cursorPosition == itemPosition {
            let item = RoadItemDrop.roll(from: gsm.currentRoad.itemPool) ?? .xcandyS
            WKInterfaceDevice.current().play(.success)
            phase = .revealing(item, at: cursorPosition)
            Task {
                try? await Task.sleep(for: .seconds(0.8))
                phase = .found(item)
            }
            return
        }

        WKInterfaceDevice.current().play(.failure)

        if attemptsLeft > 0 {
            // First miss — reveal near/far hint.
            // If no item, pick a plausible random hint so the UI stays consistent.
            let dist = hasItem
                ? abs(itemPosition - cursorPosition)
                : (Bool.random() ? 1 : Int.random(in: 2...4))
            hint = dist == 1 ? .near : .far
        } else {
            // Second miss — game over.
            Task {
                try? await Task.sleep(for: .seconds(0.5))
                phase = .empty
            }
        }
    }

    // MARK: - Choosing view

    private var choosingView: some View {
        GeometryReader { geo in
            VStack(spacing: 0) {
                // Header — sits tight to the top of the LCD area
                HStack {
                    Text("DOWSING")
                        .pixelFont(size: 8)
                        .foregroundColor(.lcdInk)
                    Spacer()
                    Text("TRY \(GameConstants.dowsingAttempts - attemptsLeft + 1)/\(GameConstants.dowsingAttempts)")
                        .pixelFont(size: 6)
                        .foregroundColor(.lcdDim)
                }
                .padding(.horizontal, 8)
                .padding(.top, 14)
                .padding(.bottom, 4)

                Rectangle()
                    .fill(Color.lcdLine)
                    .frame(height: 1)

                // Tuft row — fills the full width with zero inter-cell gap
                let tuftSize = geo.size.width / CGFloat(tufts)
                HStack(spacing: 0) {
                    ForEach(0..<tufts, id: \.self) { i in
                        tuftCell(index: i, size: tuftSize)
                            .frame(width: tuftSize, height: tuftSize)
                            .clipped()
                    }
                }
                .padding(.top, 6)

                // Hint — fixed height so layout never shifts
                hintArea
                    .frame(height: 28)
                    .padding(.top, 4)

                Spacer()

                // Button legend
                Rectangle()
                    .fill(Color.lcdLine)
                    .frame(height: 1)
                HStack(spacing: 0) {
                    Text("◄")
                        .foregroundColor(cursorPosition > 0 ? .walkerAccent : .lcdDim)
                        .frame(maxWidth: .infinity)
                    Text("CHECK")
                        .foregroundColor(checkedPositions.contains(cursorPosition) ? .lcdDim : .walkerAccent)
                        .frame(maxWidth: .infinity)
                    Text("►")
                        .foregroundColor(cursorPosition < tufts - 1 ? .walkerAccent : .lcdDim)
                        .frame(maxWidth: .infinity)
                }
                .pixelFont(size: 6)
                .padding(.vertical, 6)
                .background(Color.lcdDateBg)
            }
        }
    }

    @ViewBuilder
    private var hintArea: some View {
        if let h = hint {
            VStack(spacing: 2) {
                Text(h == .near ? "IT'S NEAR!" : "IT'S FAR...")
                    .pixelFont(size: 8)
                    .foregroundColor(h == .near ? .walkerRare : .lcdDim)
                Text(h == .near ? "check adjacent tufts" : "skip at least 2 tufts")
                    .pixelFont(size: 5)
                    .foregroundColor(.lcdDim)
            }
        } else {
            Color.clear
        }
    }

    // MARK: - Tuft cell

    private func tuftCell(index: Int, size: CGFloat) -> some View {
        let isCursor  = index == cursorPosition
        let isChecked = checkedPositions.contains(index)
        let isReveal: Bool
        if case .revealing(_, let revealIdx) = phase { isReveal = index == revealIdx } else { isReveal = false }

        // Draw images ~25% larger than the cell so transparent padding fills with neighbours
        let imgSize = size * 1.25

        return ZStack {
            if isReveal {
                Image("UI/grass_turf_item_found")
                    .resizable()
                    .interpolation(.none)
                    .frame(width: imgSize, height: imgSize)
                    .blendMode(.multiply)
            } else if isChecked {
                Image("UI/grass_turf")
                    .resizable()
                    .interpolation(.none)
                    .frame(width: imgSize, height: imgSize)
                    .colorMultiply(Color(white: 0.25))
                    .blendMode(.multiply)
            } else {
                Image("UI/grass_turf")
                    .resizable()
                    .interpolation(.none)
                    .frame(width: imgSize, height: imgSize)
                    .colorMultiply(isCursor ? Color.walkerAccent : .white)
                    .blendMode(.multiply)
            }
        }
    }

    // MARK: - Empty view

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
