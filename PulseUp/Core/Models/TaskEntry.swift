
import Foundation
import SwiftData

@Model
final class TaskEntry {
    var id: UUID
    var date: Date
    var title: String
    var isCompleted: Bool
    var completedAt: Date?
    var priority: Int

    init(date: Date,
         title: String,
         priority: Int = 2) {
        self.id = UUID()
        self.date = Calendar.current.startOfDay(for: date)
        self.title = title
        self.isCompleted = false
        self.priority = priority
    }
}
