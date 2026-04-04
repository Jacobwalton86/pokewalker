import SwiftUI

struct BagView: View {

    @EnvironmentObject var gsm: GameStateManager
    let onBack: () -> Void

    var body: some View {
        ZStack {
            Color.lcdBg.ignoresSafeArea()

            VStack(spacing: 4) {
                Text("BAG")
                    .pixelFont(size: 8)
                    .foregroundColor(.lcdInk)
                    .padding(.top, 6)

                Text("\(gsm.state.bag.count)/3 ITEMS")
                    .pixelFont(size: 6)
                    .foregroundColor(.lcdDim)

                if gsm.state.bag.isEmpty {
                    Spacer()
                    Text("EMPTY")
                        .pixelFont(size: 7)
                        .foregroundColor(.lcdDim.opacity(0.6))
                    Spacer()
                } else {
                    List(gsm.state.bag.indices, id: \.self) { index in
                        HStack {
                            Image("UI/item_sprite")
                                .interpolation(.none)
                                .resizable()
                                .scaledToFit()
                                .frame(width: 14, height: 14)
                            Text(gsm.state.bag[index].displayName.uppercased())
                                .pixelFont(size: 6)
                                .foregroundColor(.lcdInk)
                        }
                        .listRowBackground(Color.lcdBg)
                    }
                    .listStyle(.plain)
                    .background(Color.lcdBg)
                }
            }
        }
    }
}
