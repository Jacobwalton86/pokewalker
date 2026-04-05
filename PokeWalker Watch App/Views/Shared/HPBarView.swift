import SwiftUI

/// 4-segment HP bar used in battles.
struct HPBarView: View {

    let current: Int    // 0–BattleConstants.maxHP
    let max: Int = BattleConstants.maxHP
    var segmentWidth: CGFloat = 16
    var segmentHeight: CGFloat = 10

    var body: some View {
        HStack(spacing: segmentWidth <= 11 ? 2 : 3) {
            ForEach(0..<max, id: \.self) { index in
                RoundedRectangle(cornerRadius: 2)
                    .fill(index < current ? segmentColor(index) : Color.walkerBorder.opacity(0.4))
                    .frame(width: segmentWidth, height: segmentHeight)
                    .overlay(
                        RoundedRectangle(cornerRadius: 2)
                            .strokeBorder(Color.walkerBorder, lineWidth: 0.5)
                    )
            }
        }
    }

    private func segmentColor(_ index: Int) -> Color {
        switch current {
        case 1:    return .red
        case 2:    return .yellow
        default:   return .walkerAccent
        }
    }
}

#Preview {
    VStack(spacing: 8) {
        HPBarView(current: 4)
        HPBarView(current: 3)
        HPBarView(current: 2)
        HPBarView(current: 1)
        HPBarView(current: 0)
    }
    .padding()
    .background(Color.black)
}
