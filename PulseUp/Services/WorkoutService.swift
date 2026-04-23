import Foundation
import SwiftData

// MARK: - WorkoutService (stub — sera complété par Dev A)
final class WorkoutService {

    private let context: ModelContext

    init(context: ModelContext) {
        self.context = context
    }

    func fetchAll() throws -> [WorkoutSession] {
        let descriptor = FetchDescriptor<WorkoutSession>(
            sortBy: [SortDescriptor(\.startDate, order: .reverse)]
        )
        return try context.fetch(descriptor)
    }

    @discardableResult
    func createWorkout(activityType: String, durationMinutes: Int,
                       intensityLevel: Int, startDate: Date,
                       estimatedCalories: Int?, note: String?) -> WorkoutSession {
        let session = WorkoutSession(
            activityType: activityType,
            durationMinutes: durationMinutes,
            intensityLevel: intensityLevel
        )
        session.startDate = startDate
        session.estimatedCalories = estimatedCalories
        session.note = note
        context.insert(session)
        try? context.save()
        return session
    }

    func updateWorkout(_ session: WorkoutSession, activityType: String,
                       durationMinutes: Int, intensityLevel: Int,
                       note: String?) {
        session.activityType = activityType
        session.durationMinutes = durationMinutes
        session.intensityLevel = intensityLevel
        session.note = note
        try? context.save()
    }

    func deleteWorkout(_ session: WorkoutSession) {
        context.delete(session)
        try? context.save()
    }

    func workoutScore(for date: Date) throws -> Int {
        let all = try fetchAll()
        let todays = all.filter {
            Calendar.current.isDate($0.startDate, inSameDayAs: date)
        }
        guard !todays.isEmpty else { return 0 }
        let avg = Double(todays.reduce(0) { $0 + $1.intensityLevel }) / Double(todays.count)
        return min(100, 60 + Int((avg - 1) * 10))
    }
}
