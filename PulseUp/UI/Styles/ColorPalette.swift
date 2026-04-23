
import SwiftUI

// MARK: - Palette globale PulseUp
extension Color {

    // Catégories
    static let habitColor        = Color(hex: "#FF6B6B")
    static let workoutColor      = Color(hex: "#4ECDC4")
    static let sleepColor        = Color(hex: "#A78BFA")
    static let productivityColor = Color(hex: "#F59E0B")
    static let energyColor       = Color(hex: "#34D399")

    // Score
    static let scoreHigh   = Color(hex: "#34D399")  // ≥ 75
    static let scoreMedium = Color(hex: "#F59E0B")  // 40-74
    static let scoreLow    = Color(hex: "#FF6B6B")  // < 40

    // Surfaces
    static let cardBg      = Color(.secondarySystemBackground)
    static let appBg       = Color(.systemBackground)

    // Accent brand
    static let brand       = Color(hex: "#4F8EF7")

    // MARK: Score → couleur dynamique
    static func scoreColor(for value: Int) -> Color {
        switch value {
        case 75...100: return .scoreHigh
        case 40..<75:  return .scoreMedium
        default:       return .scoreLow
        }
    }

    // MARK: Couleur par catégorie
    static func categoryColor(_ category: String) -> Color {
        switch category {
        case "habits":       return .habitColor
        case "workout":      return .workoutColor
        case "sleep":        return .sleepColor
        case "productivity": return .productivityColor
        case "energy":       return .energyColor
        default:             return .brand
        }
    }
}
