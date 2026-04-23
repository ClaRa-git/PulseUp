import Foundation
import SwiftData

@Model
final class Habit {
    var id: UUID
    var name: String
    var icon: String
    var colorHex: String
    var frequency: String
    var targetDays: [Int]
    var reminderTime: Date?
    var isArchived: Bool
    var createdAt: Date

    @Relationship(deleteRule: .cascade)
    var logs: [HabitLog]

    init(name: String,
         icon: String = "checkmark.circle",
         colorHex: String = "#4F8EF7") {
        self.id = UUID()
        self.name = name
        self.icon = icon
        self.colorHex = colorHex
        self.frequency = "daily"
        self.targetDays = [1,2,3,4,5,6,7]
        self.reminderTime = nil
        self.isArchived = false
        self.createdAt = Date()
        self.logs = []
    }
}
