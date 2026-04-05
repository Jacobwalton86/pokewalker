import SwiftUI
import WatchKit

struct ItemFoundView: View {

    let item: Item

    var body: some View {
        VStack(spacing: 0) {
            Spacer()

            Text("FOUND!")
                .pixelFont(size: 12)
                .foregroundColor(.walkerRare)

            Image("UI/item_sprite")
                .interpolation(.none)
                .resizable()
                .scaledToFit()
                .frame(width: 32, height: 32)
                .padding(.top, 6)

            Text(item.displayName.uppercased())
                .pixelFont(size: 8)
                .foregroundColor(.walkerText)
                .padding(.top, 4)

            Spacer()

            Rectangle()
                .fill(Color.lcdLine)
                .frame(height: 1)
            Text("○ TAKE IT")
                .font(.custom("PressStart2P-Regular", size: 5))
                .foregroundColor(.walkerAccent)
                .padding(.vertical, 6)
                .frame(maxWidth: .infinity)
                .background(Color.lcdDateBg)
        }
        .onAppear {
            WKInterfaceDevice.current().play(.success)
        }
    }
}
