import SwiftUI

enum AppTheme: String, CaseIterable, Identifiable {
    case gradient = "紫色渐变"
    case system = "系统主题"

    var id: String { rawValue }
}

struct ThemeColors {
    let primary: Color
    let success: Color
    let warning: Color
    let danger: Color
    let background: Color
    let cardBackground: Color
    let textPrimary: Color
    let textSecondary: Color
    let sidebarBackground: Color
}

class ThemeManager: ObservableObject {
    static let shared = ThemeManager()

    @Published var currentTheme: AppTheme {
        didSet {
            UserDefaults.standard.set(currentTheme.rawValue, forKey: "selectedTheme")
        }
    }

    @Published var isDarkMode: Bool = false

    private init() {
        let saved = UserDefaults.standard.string(forKey: "selectedTheme")
        currentTheme = AppTheme(rawValue: saved ?? "") ?? .gradient
        updateSystemAppearance()
    }

    func updateSystemAppearance() {
        isDarkMode = NSApp.effectiveAppearance.name == .darkAqua
    }

    var colors: ThemeColors {
        switch currentTheme {
        case .gradient:
            return ThemeColors(
                primary: Color(hex: "8B5CF6"),
                success: Color(hex: "30D158"),
                warning: Color(hex: "FFD60A"),
                danger: Color(hex: "FF453A"),
                background: Color(hex: "1E1E2E"),
                cardBackground: Color(hex: "2A2A3C"),
                textPrimary: .white,
                textSecondary: Color.white.opacity(0.6),
                sidebarBackground: Color(hex: "1E293B")
            )
        case .system:
            return isDarkMode ? systemDark : systemLight
        }
    }

    private var systemDark: ThemeColors {
        ThemeColors(
            primary: Color(hex: "0A84FF"),
            success: Color(hex: "34C759"),
            warning: Color(hex: "FF9F0A"),
            danger: Color(hex: "FF3B30"),
            background: Color(hex: "1C1C1E"),
            cardBackground: Color(hex: "2C2C2E"),
            textPrimary: .white,
            textSecondary: Color.white.opacity(0.6),
            sidebarBackground: Color(hex: "1C1C1E")
        )
    }

    private var systemLight: ThemeColors {
        ThemeColors(
            primary: Color(hex: "007AFF"),
            success: Color(hex: "34C759"),
            warning: Color(hex: "FF9500"),
            danger: Color(hex: "FF3B30"),
            background: Color(hex: "F5F5F7"),
            cardBackground: .white,
            textPrimary: Color(hex: "000000"),
            textSecondary: Color(hex: "3C3C43").opacity(0.6),
            sidebarBackground: Color(hex: "F5F5F7")
        )
    }
}

extension Color {
    init(hex: String) {
        let hex = hex.trimmingCharacters(in: CharacterSet.alphanumerics.inverted)
        var int: UInt64 = 0
        Scanner(string: hex).scanHexInt64(&int)
        let a, r, g, b: UInt64
        switch hex.count {
        case 6:
            (a, r, g, b) = (255, int >> 16, int >> 8 & 0xFF, int & 0xFF)
        case 8:
            (a, r, g, b) = (int >> 24, int >> 16 & 0xFF, int >> 8 & 0xFF, int & 0xFF)
        default:
            (a, r, g, b) = (255, 0, 0, 0)
        }
        self.init(
            .sRGB,
            red: Double(r) / 255,
            green: Double(g) / 255,
            blue: Double(b) / 255,
            opacity: Double(a) / 255
        )
    }
}
