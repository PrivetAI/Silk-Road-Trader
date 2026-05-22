import SwiftUI

// Desert silk road palette — warm sand / terracotta primary, teal accent, gold highlights,
// dark brown text. Light scheme throughout.
enum CaravanPalette {
    // Backgrounds
    static let background = Color(red: 0.97, green: 0.93, blue: 0.85)       // pale sand
    static let backgroundDeep = Color(red: 0.93, green: 0.86, blue: 0.74)  // deeper sand
    static let panel = Color(red: 0.99, green: 0.97, blue: 0.92)           // parchment panel
    static let panelRaised = Color(red: 0.91, green: 0.83, blue: 0.70)     // raised parchment edge
    static let panelDeep = Color(red: 0.95, green: 0.90, blue: 0.81)

    // Map / route
    static let mapSand = Color(red: 0.90, green: 0.81, blue: 0.66)
    static let mapSandAlt = Color(red: 0.86, green: 0.76, blue: 0.60)
    static let route = Color(red: 0.74, green: 0.58, blue: 0.40)
    static let routeActive = Color(red: 0.20, green: 0.56, blue: 0.55)

    // Brand
    static let terracotta = Color(red: 0.80, green: 0.40, blue: 0.27)      // primary terracotta
    static let terracottaDeep = Color(red: 0.67, green: 0.31, blue: 0.20)
    static let terracottaLight = Color(red: 0.90, green: 0.56, blue: 0.42)

    static let teal = Color(red: 0.13, green: 0.52, blue: 0.51)            // teal accent
    static let tealDeep = Color(red: 0.08, green: 0.40, blue: 0.40)
    static let tealLight = Color(red: 0.40, green: 0.71, blue: 0.69)

    static let gold = Color(red: 0.85, green: 0.65, blue: 0.22)            // gold
    static let goldDeep = Color(red: 0.71, green: 0.52, blue: 0.13)
    static let goldLight = Color(red: 0.96, green: 0.80, blue: 0.40)

    // Text — dark brown
    static let textPrimary = Color(red: 0.24, green: 0.16, blue: 0.10)
    static let textSecondary = Color(red: 0.43, green: 0.34, blue: 0.25)
    static let textMuted = Color(red: 0.58, green: 0.50, blue: 0.41)

    // Semantics
    static let up = Color(red: 0.16, green: 0.52, blue: 0.32)              // price up (good to sell)
    static let down = Color(red: 0.74, green: 0.27, blue: 0.22)            // price down
    static let success = Color(red: 0.20, green: 0.56, blue: 0.40)
    static let warn = Color(red: 0.80, green: 0.46, blue: 0.16)
    static let danger = Color(red: 0.74, green: 0.27, blue: 0.22)
    static let lock = Color(red: 0.70, green: 0.62, blue: 0.52)
}

enum CaravanMetrics {
    static let corner: CGFloat = 16
    static let cornerSmall: CGFloat = 10
}

// Reusable raised parchment panel background.
struct CaravanPanel: ViewModifier {
    var corner: CGFloat = CaravanMetrics.corner
    func body(content: Content) -> some View {
        content
            .background(
                RoundedRectangle(cornerRadius: corner, style: .continuous)
                    .fill(CaravanPalette.panel)
                    .overlay(
                        RoundedRectangle(cornerRadius: corner, style: .continuous)
                            .stroke(CaravanPalette.panelRaised, lineWidth: 1)
                    )
            )
    }
}

extension View {
    func caravanPanel(corner: CGFloat = CaravanMetrics.corner) -> some View {
        modifier(CaravanPanel(corner: corner))
    }
}

// Background gradient used across screens.
struct CaravanBackground: View {
    var body: some View {
        LinearGradient(
            colors: [CaravanPalette.background, CaravanPalette.backgroundDeep],
            startPoint: .top,
            endPoint: .bottom
        )
        .ignoresSafeArea()
    }
}

// Number formatting helpers.
enum CaravanFmt {
    static func gold(_ value: Int) -> String {
        return grouped(value) + "g"
    }
    static func grouped(_ value: Int) -> String {
        let neg = value < 0
        var n = abs(value)
        if n == 0 { return "0" }
        var parts: [String] = []
        while n > 0 {
            let chunk = n % 1000
            n /= 1000
            if n > 0 {
                parts.insert(String(format: "%03d", chunk), at: 0)
            } else {
                parts.insert(String(chunk), at: 0)
            }
        }
        return (neg ? "-" : "") + parts.joined(separator: ",")
    }
    static func price(_ value: Int) -> String { grouped(value) }
}
