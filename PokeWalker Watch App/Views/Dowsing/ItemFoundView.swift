import SwiftUI
import WatchKit

struct ItemFoundView: View {

    let item: Item
    let onDismiss: () -> Void

    var body: some View {
        ZStack {
            Color.walkerBackground.ignoresSafeArea()

            VStack(spacing: 10) {
                Spacer()

                Text("FOUND!")
                    .pixelFont(size: 12)
                    .foregroundColor(.walkerRare)

                Text(item.symbol)
                    .font(.system(size: 36))

                Text(item.displayName.uppercased())
                    .pixelFont(size: 8)
                    .foregroundColor(.walkerText)

                Spacer()

                Button {
                    onDismiss()
                } label: {
                    Text("TAKE IT!")
                        .pixelFont(size: 7)
                        .foregroundColor(.black)
                        .padding(.horizontal, 20)
                        .padding(.vertical, 8)
                        .background(Capsule().fill(Color.walkerRare))
                }
                .buttonStyle(.plain)
                .padding(.bottom, 8)
            }
        }
        .onAppear {
            WKInterfaceDevice.current().play(.success)
        }
    }
}
