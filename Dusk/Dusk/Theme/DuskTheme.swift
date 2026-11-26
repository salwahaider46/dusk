import SwiftUI

enum DuskTheme {
    // MARK: - Colors
    static let background     = Color(red: 0.42, green: 0.49, blue: 0.42)
    static let cardBackground = Color(red: 0.29, green: 0.37, blue: 0.29)
    static let tabSelected    = Color(red: 0.24, green: 0.31, blue: 0.24)
    static let tabUnselected  = Color(red: 0.55, green: 0.62, blue: 0.55)
    static let buttonLight    = Color(red: 0.80, green: 0.86, blue: 0.78)
    static let buttonDark     = Color(red: 0.24, green: 0.31, blue: 0.24)
    static let settingsCard   = Color(red: 0.94, green: 0.94, blue: 0.92)
    static let segmentActive  = Color(red: 0.24, green: 0.31, blue: 0.24)
    static let inputBackground = Color(red: 0.94, green: 0.94, blue: 0.92)
    static let textPrimary    = Color.white
    static let textSecondary  = Color.white.opacity(0.75)
    static let textDark       = Color(red: 0.15, green: 0.15, blue: 0.15)
    static let toggleTint     = Color(red: 0.30, green: 0.70, blue: 0.45)

    // MARK: - Fonts
    static func titleFont() -> Font { .system(size: 24, weight: .bold) }
    static func headingFont() -> Font { .system(size: 28, weight: .bold) }
    static func bodyFont() -> Font { .system(size: 16, weight: .regular) }
    static func captionFont() -> Font { .system(size: 13, weight: .regular) }

    // MARK: - Spacing
    static let padding: CGFloat = 20
    static let cornerRadius: CGFloat = 16
    static let tabBarHeight: CGFloat = 72
}

// MARK: - View modifiers
extension View {
    func duskBackground() -> some View {
        self.background(DuskTheme.background.ignoresSafeArea())
    }

    func duskCard() -> some View {
        self
            .background(DuskTheme.cardBackground)
            .cornerRadius(DuskTheme.cornerRadius)
    }

    func duskPillButton(dark: Bool = false) -> some View {
        self
            .padding(.horizontal, 24)
            .padding(.vertical, 14)
            .background(dark ? DuskTheme.buttonDark : DuskTheme.buttonLight)
            .cornerRadius(50)
    }
}
