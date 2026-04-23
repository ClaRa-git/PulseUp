import Foundation
import SwiftData

@Model
final class UserProfile {
    var id: UUID
    var pseudo: String
    var createdAt: Date
    var activeCategories: [String]
    var dailyStartHour: Int
    var dailyEndHour: Int
    var notificationsEnabled: Bool
    var healthKitEnabled: Bool

    init(pseudo: String) {
        self.id = UUID()
        self.pseudo = pseudo
        self.createdAt = Date()
        self.activeCategories = ["habits", "workout", "sleep", "productivity"]
        self.dailyStartHour = 7
        self.dailyEndHour = 22
        self.notificationsEnabled = true
        self.healthKitEnabled = false
    }
}
