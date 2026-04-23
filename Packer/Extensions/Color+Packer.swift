import SwiftUI

extension Color {
    static let packerBackground = Color(hex: "EDECE5")
    static let packerPrimary    = Color(hex: "3F4E30")
    static let packerText       = Color(hex: "141217")
    static let packerSecondary  = Color(hex: "634990")
    static let packerSand        = Color(hex: "DCDCD3")
    static let packerDestructive = Color(hex: "D7263D")

    init(hex: String) {
        var cleaned = hex.trimmingCharacters(in: .whitespacesAndNewlines)
        if cleaned.hasPrefix("#") { cleaned.removeFirst() }

        var rgb: UInt64 = 0
        Scanner(string: cleaned).scanHexInt64(&rgb)

        let r = Double((rgb & 0xFF0000) >> 16) / 255.0
        let g = Double((rgb & 0x00FF00) >> 8)  / 255.0
        let b = Double( rgb & 0x0000FF)        / 255.0
        self.init(red: r, green: g, blue: b)
    }
}
