import SwiftUI

// MARK: - Crown Selector
// Must be its own struct (not inline modifiers on a parent container) so the
// crown sequencer can attach to a stable, concrete view identity.
// Content is generic (not AnyView) to preserve that identity — type erasure
// via AnyView is what causes "Crown Sequencer set up without a view property".

struct CrownSelector<Content: View>: View {
    let count: Int
    @Binding var selectedIndex: Int
    @ViewBuilder let content: () -> Content

    @State private var crownValue: Double = 0

    var body: some View {
        content()
            .focusable()
            .onAppear {
                crownValue = Double(selectedIndex)
            }
            .digitalCrownRotation(
                $crownValue,
                from: 0,
                through: Double(max(count - 1, 0)),
                by: 1,
                sensitivity: .medium,
                isContinuous: false,
                isHapticFeedbackEnabled: true
            )
            .onChange(of: crownValue) { _, val in
                guard count > 0 else { return }
                selectedIndex = min(max(Int(val.rounded()), 0), count - 1)
            }
            .onChange(of: selectedIndex) { _, idx in
                if Int(crownValue.rounded()) != idx {
                    crownValue = Double(idx)
                }
            }
    }
}
