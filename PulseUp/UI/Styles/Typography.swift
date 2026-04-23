
import SwiftUI

// MARK: - Typographie PulseUp
extension Font {
    // Display
    static let displayLarge  = Font.system(size: 48, weight: .bold, design: .rounded)
    static let displayMedium = Font.system(size: 34, weight: .bold, design: .rounded)

    // Titres
    static let titleLg = Font.system(size: 22, weight: .bold, design: .rounded)
    static let titleMd = Font.system(size: 18, weight: .semibold, design: .rounded)
    static let titleSm = Font.system(size: 15, weight: .semibold, design: .rounded)

    // Corps
    static let bodyMd = Font.system(size: 15, weight: .regular, design: .default)
    static let bodySm = Font.system(size: 13, weight: .regular, design: .default)

    // Labels
    static let labelMd = Font.system(size: 12, weight: .medium, design: .default)
    static let labelSm = Font.system(size: 11, weight: .medium, design: .default)
}
