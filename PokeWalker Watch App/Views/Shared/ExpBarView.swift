import SwiftUI

/// Thin EXP progress bar.
struct ExpBarView: View {

    let progress: Double    // 0.0–1.0

    var body: some View {
        GeometryReader { geo in
            ZStack(alignment: .leading) {
                Capsule()
                    .fill(Color.walkerBorder.opacity(0.4))
                Capsule()
                    .fill(Color.walkerAccent)
                    .frame(width: geo.size.width * min(max(progress, 0), 1))
                    .animation(.linear(duration: 0.3), value: progress)
            }
        }
        .frame(height: 4)
    }
}
