import SwiftUI

#if canImport(UIKit)
import UIKit
#endif

#if canImport(AppKit)
import AppKit
#endif

extension Color {

    static let habitColor        = Color(hex: "#FF6B6B")
    static let workoutColor      = Color(hex: "#4ECDC4")
    static let sleepColor        = Color(hex: "#A78BFA")
    static let productivityColor = Color(hex: "#F59E0B")
    static let energyColor       = Color(hex: "#34D399")

    static let scoreHigh   = Color(hex: "#34D399")
    static let scoreMedium = Color(hex: "#F59E0B")
    static let scoreLow    = Color(hex: "#FF6B6B")

    #if canImport(UIKit)
    static let cardBg = Color(uiColor: .secondarySystemBackground)
    static let appBg  = Color(uiColor: .systemBackground)
    #elseif canImport(AppKit)
    static let cardBg = Color(nsColor: .windowBackgroundColor)
    static let appBg  = Color(nsColor: .controlBackgroundColor)
    #else
    static let cardBg = Color.gray.opacity(0.12)
    static let appBg  = Color.white
    #endif

    static let brand = Color(hex: "#4F8EF7")

    static func scoreColor(for value: Int) -> Color {
        switch value {
        case 75...100:
            return .scoreHigh
        case 40..<75:
            return .scoreMedium
        default:
            return .scoreLow
        }
    }

    static func categoryColor(_ category: String) -> Color {
        switch category {
        case "habits":
            return .habitColor
        case "workout":
            return .workoutColor
        case "sleep":
            return .sleepColor
        case "productivity":
            return .productivityColor
        case "energy":
            return .energyColor
        default:
            return .brand
        }
    }
}
