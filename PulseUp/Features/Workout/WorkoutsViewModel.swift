
import Foundation
import SwiftData
 
// MARK: - WorkoutViewModel
@Observable
final class WorkoutViewModel {
 
    var sessions: [WorkoutSession] = []
    var isLoading: Bool            = false
    var errorMessage: String?      = nil
    var selectedDate: Date         = .now
 
    /// Séances du jour sélectionné uniquement (pour le dashboard).
    var todaySessions: [WorkoutSession] {
        let start = Calendar.current.startOfDay(for: selectedDate)
        let end   = Calendar.current.date(byAdding: .day, value: 1, to: start)!
        return sessions.filter { $0.startDate >= start && $0.startDate < end }
    }
 
    private let workoutService: WorkoutService
 
    init(workoutService: WorkoutService) {
        self.workoutService = workoutService
    }
 
    // MARK: Intents
 
    func loadSessions() {
        isLoading = true
        do {
            sessions = try workoutService.fetchAll()
        } catch {
            errorMessage = "Impossible de charger les séances."
        }
        isLoading = false
    }
 
    func addSession(
        activityType: String,
        durationMinutes: Int,
        intensityLevel: Int,
        startDate: Date,
        estimatedCalories: Int?,
        note: String?
    ) {
        workoutService.createWorkout(
            activityType: activityType,
            durationMinutes: durationMinutes,
            intensityLevel: intensityLevel,
            startDate: startDate,
            estimatedCalories: estimatedCalories,
            note: note
        )
        loadSessions()
    }
 
    func updateSession(
        _ session: WorkoutSession,
        activityType: String,
        durationMinutes: Int,
        intensityLevel: Int,
        note: String?
    ) {
        workoutService.updateWorkout(
            session,
            activityType: activityType,
            durationMinutes: durationMinutes,
            intensityLevel: intensityLevel,
            note: note
        )
        loadSessions()
    }
 
    func deleteSession(_ session: WorkoutSession) {
        workoutService.deleteWorkout(session)
        loadSessions()
    }
 
    func workoutScore(for date: Date) -> Int {
        (try? workoutService.workoutScore(for: date)) ?? 0
    }
}
