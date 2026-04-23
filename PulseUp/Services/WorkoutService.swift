
import Foundation
import SwiftData

// MARK: - WorkoutService
/// Logique métier séances sportives : CRUD, agrégation journalière.
/// Pas de séance = score 0 (comportement normal, pas une pénalité).
final class WorkoutService {

    private let context: ModelContext

    init(context: ModelContext) {
        self.context = context
    }

    // MARK: - CRUD

    @discardableResult
    func createWorkout(
        activityType: String,
        durationMinutes: Int,
        intensityLevel: Int,
        startDate: Date = .now,
        estimatedCalories: Int? = nil,
        note: String? = nil,
        source: String = "manual"
    ) -> WorkoutSession {
        let session = WorkoutSession(
            activityType: activityType,
            durationMinutes: durationMinutes,
            intensityLevel: intensityLevel
        )
        session.startDate          = startDate
        session.estimatedCalories  = estimatedCalories
        session.note               = note
        session.source             = source
        context.insert(session)
        save()
        return session
    }

    func updateWorkout(
        _ session: WorkoutSession,
        activityType: String? = nil,
        durationMinutes: Int? = nil,
        intensityLevel: Int? = nil,
        startDate: Date? = nil,
        estimatedCalories: Int? = nil,
        note: String? = nil
    ) {
        if let activityType      { session.activityType     = activityType }
        if let durationMinutes   { session.durationMinutes  = durationMinutes }
        if let intensityLevel    { session.intensityLevel   = intensityLevel }
        if let startDate         { session.startDate        = startDate }
        if let estimatedCalories { session.estimatedCalories = estimatedCalories }
        if let note              { session.note             = note }
        save()
    }

    func deleteWorkout(_ session: WorkoutSession) {
        context.delete(session)
        save()
    }

    // MARK: - Fetch

    func fetchAll() throws -> [WorkoutSession] {
        let descriptor = FetchDescriptor<WorkoutSession>(
            sortBy: [SortDescriptor(\.startDate, order: .reverse)]
        )
        return try context.fetch(descriptor)
    }

    /// Séances du jour (minuit → minuit).
    func fetchSessions(for date: Date) throws -> [WorkoutSession] {
        let start = Calendar.current.startOfDay(for: date)
        let end   = Calendar.current.date(byAdding: .day, value: 1, to: start)!
        let descriptor = FetchDescriptor<WorkoutSession>(
            predicate: #Predicate { $0.startDate >= start && $0.startDate < end }
        )
        return try context.fetch(descriptor)
    }

    /// Séances sur une plage de dates (pour l'historique).
    func fetchSessions(from start: Date, to end: Date) throws -> [WorkoutSession] {
        let descriptor = FetchDescriptor<WorkoutSession>(
            predicate: #Predicate { $0.startDate >= start && $0.startDate <= end },
            sortBy: [SortDescriptor(\.startDate, order: .reverse)]
        )
        return try context.fetch(descriptor)
    }

    // MARK: - Agrégation (utilisé par ScoreService)

    /// Score sport pour une journée (0-100).
    /// Formule : 1 séance = 60 pts de base + bonus intensité moyenne.
    func workoutScore(for date: Date) throws -> Int {
        let sessions = try fetchSessions(for: date)
        guard !sessions.isEmpty else { return 0 }

        let avgIntensity = Double(sessions.map(\.intensityLevel).reduce(0, +)) / Double(sessions.count)
        return min(100, 60 + Int((avgIntensity - 1) * 10))
    }

    /// Durée totale en minutes pour une journée.
    func totalDuration(for date: Date) throws -> Int {
        let sessions = try fetchSessions(for: date)
        return sessions.map(\.durationMinutes).reduce(0, +)
    }

    // MARK: - Private

    private func save() {
        do {
            try context.save()
        } catch {
            print("[WorkoutService] Save error: \(error)")
        }
    }
}
