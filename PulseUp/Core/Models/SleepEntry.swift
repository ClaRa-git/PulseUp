import Foundation
import SwiftData

@Model
final class SleepEntry {
    var id: UUID
    var date: Date
    var hoursSlept: Double
    var qualityRating: Int
    var bedTime: Date?
    var wakeTime: Date?
    var source: String

    init(date: Date,
         hoursSlept: Double,
         qualityRating: Int) {
        self.id = UUID()
        self.date = Calendar.current.startOfDay(for: date)
        self.hoursSlept = hoursSlept
        self.qualityRating = qualityRating
        self.source = "manual"
    }
}
