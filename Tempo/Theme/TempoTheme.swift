import SwiftUI

enum TempoTheme {
    static let backgroundTop = Color(hex: 0x141312)
    static let backgroundBottom = Color(hex: 0x1C1B1A)
    static let primaryText = Color(hex: 0xC8C4BF)
    static let secondaryText = Color(hex: 0x7A7670)
    static let accent = Color(hex: 0x8A9A84)
    static let overdue = Color(hex: 0xA8897A)
    static let track = Color(hex: 0x2A2927)
    static let divider = Color(hex: 0x2E2C2A)

    static var backgroundGradient: LinearGradient {
        LinearGradient(
            colors: [backgroundTop, backgroundBottom],
            startPoint: .top,
            endPoint: .bottom
        )
    }

    static func color(for progressAccent: ProgressAccent) -> Color {
        switch progressAccent {
        case .accent:
            return Self.accent
        case .overdue:
            return overdue
        case .none:
            return secondaryText
        }
    }
}

extension Color {
    init(hex: UInt32, opacity: Double = 1) {
        let red = Double((hex >> 16) & 0xFF) / 255
        let green = Double((hex >> 8) & 0xFF) / 255
        let blue = Double(hex & 0xFF) / 255
        self.init(.sRGB, red: red, green: green, blue: blue, opacity: opacity)
    }
}
