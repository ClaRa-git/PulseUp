import Foundation
import SwiftData

@Model
final class WorkoutSession {
    var id: UUID
    var activityType: String
    var startDate: Date
    var durationMinutes: Int
    var intensityLevel: Int
    var estimatedCalories: Int?
    var note: String?
    var source: String

    init(activityType: String,
         durationMinutes: Int,
         intensityLevel: Int) {
        self.id = UUID()
        self.activityType = activityType
        self.startDate = Date()
        self.durationMinutes = durationMinutes
        self.intensityLevel = intensityLevel
        self.source = "manual"
    }
}
