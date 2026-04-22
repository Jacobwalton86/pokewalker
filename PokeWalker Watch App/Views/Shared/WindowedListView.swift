import SwiftUI

/// Three-row windowed list used by TeamView, PokedexView, and RouteSelectView.
/// Shows the previous row (dimmed), the selected row (highlighted), and the next row (dimmed).
/// Intended to be placed inside a CrownSelector so crown rotation drives selectedIndex.
struct WindowedListView<Row: View>: View {

  let count: Int
  let selectedIndex: Int
  var rowHeight: CGFloat = 44
  @ViewBuilder let row: (Int) -> Row

  var body: some View {
    let safeIndex = max(0, min(selectedIndex, count - 1))
    let prev = safeIndex > 0 ? safeIndex - 1 : nil
    let next = safeIndex < count - 1 ? safeIndex + 1 : nil

    VStack(spacing: 0) {
      Spacer()

      Group {
        if let p = prev {
          row(p).frame(height: rowHeight).opacity(0.45)
        } else {
          Color.clear.frame(height: rowHeight)
        }
      }

      Divider().background(Color.lcdLine.opacity(0.4)).padding(.horizontal, 6)

      row(safeIndex)
        .frame(height: rowHeight)
        .background(Color.lcdInk.opacity(0.12))

      Divider().background(Color.lcdLine.opacity(0.4)).padding(.horizontal, 6)

      Group {
        if let n = next {
          row(n).frame(height: rowHeight).opacity(0.45)
        } else {
          Color.clear.frame(height: rowHeight)
        }
      }

      Spacer()
    }
  }
}
