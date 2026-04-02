import SwiftUI

/// Watt counter widget.
struct WattCounterView: View {

    let watts: Int

    var body: some View {
        HStack(spacing: 4) {
            Text("W")
                .pixelFont(size: 7)
                .foregroundColor(.walkerDimText)
            Text("\(watts)")
                .pixelFont(size: 10)
                .foregroundColor(.walkerText)
                .monospacedDigit()
        }
    }
}
