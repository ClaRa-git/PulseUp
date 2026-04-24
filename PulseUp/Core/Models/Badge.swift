import SwiftUI
import SwiftData

// MARK: - Badge Model
@Model
final class Badge {
    var id: UUID
    var identifier: String    // clé unique ex: "first_habit", "streak_7"
    var unlockedAt: Date
    var isSeen: Bool          // pour le badge "nouveau" dans l'UI

    init(identifier: String) {
        self.id         = UUID()
        self.identifier = identifier
        self.unlockedAt = Date()
        self.isSeen     = false
    }
}
