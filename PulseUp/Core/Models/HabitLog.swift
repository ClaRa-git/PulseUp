import Foundation
import SwiftData

@Model
final class HabitLog {
    var id: UUID
    var habitId: UUID        // ← nouveau — lie le log à son habitude
    var date: Date
    var completedAt: Date
    var note: String?

    init(habitId: UUID, date: Date, note: String? = nil) {
        self.id          = UUID()
        self.habitId     = habitId
        self.date        = Calendar.current.startOfDay(for: date)
        self.completedAt = Date()
        self.note        = note
    }
}
