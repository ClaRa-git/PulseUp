import Foundation
import SwiftData

@Model
final class HabitLog {
    var id: UUID
    var date: Date
    var completedAt: Date
    var note: String?

    init(date: Date, note: String? = nil) {
        self.id = UUID()
        self.date = Calendar.current.startOfDay(for: date)
        self.completedAt = Date()
        self.note = note
    }
}
