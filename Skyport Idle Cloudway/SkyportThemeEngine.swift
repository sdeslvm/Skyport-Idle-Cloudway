import Foundation
import SwiftUI
import UIKit

// MARK: - Skyport Theme Engine

class SkyportThemeEngine: ObservableObject {
    static let shared = SkyportThemeEngine()

    @Published var currentTheme: SkyportAppTheme = .daybreak
    @Published var isDarkMode: Bool = false

    enum SkyportAppTheme: String, CaseIterable {
        case daybreak = "daybreak"
        case midday = "midday"
        case dusk = "dusk"
        case midnight = "midnight"

        var displayName: String {
            switch self {
            case .daybreak: return "Daybreak"
            case .midday: return "Midday"
            case .dusk: return "Dusk"
            case .midnight: return "Midnight"
            }
        }

        var primaryColorHex: String {
            switch self {
            case .daybreak: return "#87CEEB"
            case .midday: return "#00BFFF"
            case .dusk: return "#483D8B"
            case .midnight: return "#000080"
            }
        }

        var secondaryColorHex: String {
            switch self {
            case .daybreak: return "#F0E68C"
            case .midday: return "#87CEFA"
            case .dusk: return "#E6E6FA"
            case .midnight: return "#191970"
            }
        }

        var accentColorHex: String {
            switch self {
            case .daybreak: return "#FFA07A"
            case .midday: return "#FFFFFF"
            case .dusk: return "#FFD700"
            case .midnight: return "#FFFFFF"
            }
        }
    }

    private init() {
        loadThemeSettings()
    }

    private func loadThemeSettings() {
        if let themeString = UserDefaults.standard.string(forKey: "SkyportCurrentTheme"),
           let theme = SkyportAppTheme(rawValue: themeString) {
            currentTheme = theme
        }
        isDarkMode = UserDefaults.standard.bool(forKey: "SkyportDarkMode")
    }

    func saveThemeSettings() {
        UserDefaults.standard.set(currentTheme.rawValue, forKey: "SkyportCurrentTheme")
        UserDefaults.standard.set(isDarkMode, forKey: "SkyportDarkMode")
    }

    func setTheme(_ theme: SkyportAppTheme) {
        currentTheme = theme
        saveThemeSettings()
    }

    func toggleDarkMode() {
        isDarkMode.toggle()
        saveThemeSettings()
    }

    func getPrimaryColor() -> Color {
        return Color(hex: currentTheme.primaryColorHex)
    }

    func getSecondaryColor() -> Color {
        return Color(hex: currentTheme.secondaryColorHex)
    }

    func getAccentColor() -> Color {
        return Color(hex: currentTheme.accentColorHex)
    }

    func getBackgroundGradient() -> LinearGradient {
        return LinearGradient(
            gradient: Gradient(colors: [
                getPrimaryColor().opacity(0.9),
                getSecondaryColor().opacity(0.7)
            ]),
            startPoint: .top,
            endPoint: .bottom
        )
    }
}
