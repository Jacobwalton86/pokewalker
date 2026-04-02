import SwiftUI

extension View {
    /// Apply the pixel font at a given size.
    func pixelFont(size: CGFloat) -> some View {
        self.font(.custom("PressStart2P-Regular", size: size))
    }

    /// Standard LCD-style row divider card style for sub-screens.
    func lcdCard() -> some View {
        self
            .background(Color.lcdBg)
            .overlay(
                RoundedRectangle(cornerRadius: 3)
                    .strokeBorder(Color.lcdLine, lineWidth: 1)
            )
            .clipShape(RoundedRectangle(cornerRadius: 3))
    }
}

// MARK: - Image pixel rendering helper
extension Image {
    func pixelArt(width: CGFloat, height: CGFloat) -> some View {
        self
            .interpolation(.none)
            .resizable()
            .scaledToFit()
            .frame(width: width, height: height)
    }
}
