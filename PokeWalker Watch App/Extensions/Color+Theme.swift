import SwiftUI

extension Color {
    // Pokéball shell colors
    static let pokeRed    = Color(red: 0.80, green: 0.04, blue: 0.07)   // #CC0A12
    static let pokeBand   = Color(red: 0.07, green: 0.07, blue: 0.08)   // near-black LCD bezel
    static let pokeWhite  = Color(red: 0.93, green: 0.93, blue: 0.94)   // button / lower shell
    static let pokeCase   = Color(red: 0.22, green: 0.22, blue: 0.23)   // outer watch-case border

    // LCD screen palette — gray, matching the real Pokéwalker / the Reddit reference design
    static let lcdBg      = Color(red: 0.62, green: 0.64, blue: 0.60)   // #9EA39A – main sprite area
    static let lcdDateBg  = Color(red: 0.71, green: 0.73, blue: 0.69)   // #B5BAB0 – lighter date/time row
    static let lcdInk     = Color(red: 0.11, green: 0.11, blue: 0.11)   // #1C1C1C – near-black text
    static let lcdDim     = Color(red: 0.36, green: 0.38, blue: 0.34)   // #5C6157 – muted label
    static let lcdLine    = Color(red: 0.26, green: 0.28, blue: 0.24)   // #424740 – divider

    // UI semantic tokens (used everywhere in the app)
    static let walkerBackground  = lcdBg
    static let walkerAccent      = pokeRed
    static let walkerText        = lcdInk
    static let walkerDimText     = lcdDim
    static let walkerBorder      = lcdLine
    static let walkerRare        = Color(red: 0.72, green: 0.44, blue: 0.00)  // amber
    static let walkerCommon      = lcdInk
    static let walkerVeryCommon  = lcdDim
}

extension ShapeStyle where Self == Color {
    static var walkerBackground: Color { .walkerBackground }
    static var walkerAccent: Color     { .walkerAccent }
    static var walkerText: Color       { .walkerText }
}
