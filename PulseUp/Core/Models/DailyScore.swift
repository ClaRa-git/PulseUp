import Foundation
import SwiftData

@Model
final class DailyScore {
    var id: UUID
    var date: Date
    var globalScore: Int
    var habitScore: Int
    var workoutScore: Int
    var sleepScore: Int
    var productivityScore: Int
    var energyScore: Int
    var computedAt: Date

    init(date: Date) {
        self.id = UUID()
        self.date = Calendar.current.startOfDay(for: date)
        self.globalScore = 0
        self.habitScore = 0
        self.workoutScore = 0
        self.sleepScore = 0
        self.productivityScore = 0
        self.energyScore = 0
        self.computedAt = Date()
    }
}
