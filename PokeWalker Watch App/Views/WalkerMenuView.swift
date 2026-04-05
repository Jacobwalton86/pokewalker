import SwiftUI

// The 6 Pokéwalker menu options, in order left→right
struct WalkerMenuItem {
    let index: Int          // 1–6
    let assetName: String   // name inside Assets.xcassets/UI/
    let label: String       // displayed below the icons
    let implemented: Bool
}

private let menuItems: [WalkerMenuItem] = [
    WalkerMenuItem(index: 1, assetName: "UI/menu_radar",    label: "POKÉ RADAR",  implemented: true),
    WalkerMenuItem(index: 2, assetName: "UI/menu_dowsing",  label: "DOWSING",     implemented: true),
    WalkerMenuItem(index: 3, assetName: "UI/menu_connect",  label: "CONNECTION",  implemented: false),
    WalkerMenuItem(index: 4, assetName: "UI/menu_trainer",  label: "INFOS",       implemented: true),
    WalkerMenuItem(index: 5, assetName: "UI/menu_pokemon",  label: "IN TEAM",     implemented: true),
    WalkerMenuItem(index: 6, assetName: "UI/menu_settings", label: "PARAMETERS",  implemented: true),
]

struct WalkerMenuView: View {

    let selection: Int   // 1–6
    let currentWatts: Int

    var body: some View {
        VStack(spacing: 0) {

            // ── Watts display ─────────────────────────────────────────────────
            Text("\(currentWatts)W")
                .pixelFont(size: 8)
                .foregroundColor(.lcdInk)
                .padding(.top, 6)

            // ── Icon row ──────────────────────────────────────────────────────
            HStack(spacing: 0) {
                ForEach(menuItems, id: \.index) { item in
                    menuIcon(item)
                }
            }
            .frame(maxWidth: .infinity)
            .padding(.top, 10)
            .padding(.horizontal, 4)

            // ── Selection indicator dots ──────────────────────────────────────
            HStack(spacing: 6) {
                ForEach(menuItems, id: \.index) { item in
                    Circle()
                        .fill(item.index == selection ? Color.lcdInk : Color.lcdInk.opacity(0.22))
                        .frame(width: 4, height: 4)
                }
            }
            .padding(.top, 6)

            // ── Divider ───────────────────────────────────────────────────────
            Rectangle()
                .fill(Color.lcdLine)
                .frame(height: 1)
                .padding(.top, 6)

            // ── Label of current selection ────────────────────────────────────
            Spacer()

            if let item = menuItems.first(where: { $0.index == selection }) {
                VStack(spacing: 4) {
                    Text(item.label)
                        .pixelFont(size: 10)
                        .foregroundColor(.lcdInk)

                    if !item.implemented {
                        Text("NOT YET AVAILABLE")
                            .pixelFont(size: 7)
                            .foregroundColor(.lcdDim)
                    }
                }
            }

            Spacer()
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Color.lcdBg)
    }

    // MARK: - Icon cell

    private func menuIcon(_ item: WalkerMenuItem) -> some View {
        let isSelected = item.index == selection

        return ZStack {
            // Highlight background for selected item
            RoundedRectangle(cornerRadius: 3)
                .fill(isSelected ? Color.lcdInk : Color.clear)
                .frame(width: 28, height: 28)

            // White-bg PNGs: multiply removes white on gray bg;
            // colorInvert+screen shows bright icon on the dark selected bg.
            if isSelected {
                Image(item.assetName)
                    .interpolation(.none)
                    .resizable()
                    .scaledToFit()
                    .frame(width: 20, height: 20)
                    .colorInvert()
                    .blendMode(.screen)
            } else {
                Image(item.assetName)
                    .interpolation(.none)
                    .resizable()
                    .scaledToFit()
                    .frame(width: 20, height: 20)
                    .blendMode(.multiply)
            }
        }
        .frame(maxWidth: .infinity)
        .opacity(item.implemented ? 1.0 : 0.45)
    }
}
