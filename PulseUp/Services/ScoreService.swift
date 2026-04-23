
import Foundation
import SwiftData

// MARK: - ScoreService
/// Calcule et persiste le DailyScore à partir des données de tous les services.
/// Point de convergence Sprint 4 — dépend de HabitService, WorkoutService, SleepService, TaskService.
final class ScoreService {

    private let context:        ModelContext
    private let habitService:   HabitService
    private let workoutService: WorkoutService
    private let sleepService:   SleepService
    private let taskService:    TaskService

    init(
        context:        ModelContext,
        habitService:   HabitService,
        workoutService: WorkoutService,
        sleepService:   SleepService,
        taskService:    TaskService
    ) {
        self.context        = context
        self.habitService   = habitService
        self.workoutService = workoutService
        self.sleepService   = sleepService
        self.taskService    = taskService
    }

    // MARK: - Calcul principal

    /// Calcule le score complet pour une date, le persiste et le retourne.
    /// Appeler à chaque ouverture du dashboard ou sur demande explicite.
    @discardableResult
    func computeAndSave(for date: Date) throws -> DailyScore {
        let score = try fetchOrCreate(for: date)

        score.habitScore        = try computeHabitScore(for: date)
        score.workoutScore      = try computeWorkoutScore(for: date)
        score.sleepScore        = try computeSleepScore(for: date)
        score.productivityScore = try computeProductivityScore(for: date)
        score.energyScore       = try computeEnergyScore(for: date)
        score.globalScore       = computeGlobalScore(from: score)
        score.computedAt        = Date()

        try context.save()
        return score
    }

    /// Score global uniquement (sans persistance) — utile pour previews.
    func previewScore(for date: Date) throws -> Int {
        let habit        = try computeHabitScore(for: date)
        let workout      = try computeWorkoutScore(for: date)
        let sleep        = try computeSleepScore(for: date)
        let productivity = try computeProductivityScore(for: date)
        let energy       = try computeEnergyScore(for: date)

        return Int(
            Double(habit)        * 0.30 +
            Double(workout)      * 0.25 +
            Double(sleep)        * 0.20 +
            Double(productivity) * 0.15 +
            Double(energy)       * 0.10
        )
    }

    // MARK: - Fetch

    func fetchScore(for date: Date) throws -> DailyScore? {
        let startOfDay = Calendar.current.startOfDay(for: date)
        let descriptor = FetchDescriptor<DailyScore>(
            predicate: #Predicate { $0.date == startOfDay }
        )
        return try context.fetch(descriptor).first
    }

    /// Scores des 7 derniers jours (pour WeeklyBarChart).
    func fetchWeeklyScores(ending date: Date = .now) throws -> [DailyScore] {
        let end   = Calendar.current.startOfDay(for: date)
        let start = Calendar.current.date(byAdding: .day, value: -6, to: end)!
        let descriptor = FetchDescriptor<DailyScore>(
            predicate: #Predicate { $0.date >= start && $0.date <= end },
            sortBy: [SortDescriptor(\.date)]
        )
        return try context.fetch(descriptor)
    }

    // MARK: - Scores par composant (publics pour DashboardService)

    func computeHabitScore(for date: Date) throws -> Int {
        let summary = try habitService.dailySummary(for: date)
        guard summary.expected > 0 else { return 50 } // neutre si aucune habitude
        return Int((Double(summary.completed) / Double(summary.expected)) * 100)
    }

    func computeWorkoutScore(for date: Date) throws -> Int {
        try workoutService.workoutScore(for: date) // 0 si pas de séance (normal)
    }

    func computeSleepScore(for date: Date) throws -> Int {
        try sleepService.sleepScore(for: date) // 50 neutre si pas de données
    }

    func computeProductivityScore(for date: Date) throws -> Int {
        try taskService.productivityScore(for: date) // 50 neutre si aucune tâche
    }

    func computeEnergyScore(for date: Date) throws -> Int {
        try sleepService.energyScore(for: date) // 50 neutre si pas de données
    }

    // MARK: - Private

    private func fetchOrCreate(for date: Date) throws -> DailyScore {
        if let existing = try fetchScore(for: date) { return existing }
        let score = DailyScore(date: date)
        context.insert(score)
        return score
    }

    private func computeGlobalScore(from score: DailyScore) -> Int {
        Int(
            Double(score.habitScore)        * 0.30 +
            Double(score.workoutScore)      * 0.25 +
            Double(score.sleepScore)        * 0.20 +
            Double(score.productivityScore) * 0.15 +
            Double(score.energyScore)       * 0.10
        )
    }
}
