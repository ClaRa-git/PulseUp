import Foundation
import SwiftData

@Model
final class EnergyEntry {
    var id: UUID
    var date: Date
    var level: Int
    var note: String?

    init(date: Date, level: Int, note: String? = nil) {
        self.id = UUID()
        self.date = Calendar.current.startOfDay(for: date)
        self.level = level
        self.note = note
    }
}
