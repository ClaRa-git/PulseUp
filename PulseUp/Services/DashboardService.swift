import Foundation
import SwiftData

// MARK: - DashboardSnapshot
/// Snapshot immuable de toutes les données du dashboard pour une date.
/// Passé au ViewModel puis à la View — aucune logique dans la View.
struct DashboardSnapshot {
    let date:               Date
    let globalScore:        Int
    let habitScore:         Int
    let workoutScore:       Int
    let sleepScore:         Int
    let productivityScore:  Int
    let energyScore:        Int

    // Données brutes pour les KPICards
    let habitsCompleted:    Int
    let habitsExpected:     Int
    let workoutMinutes:     Int
    let hoursSlept:         Double?
    let sleepQuality:       Int?
    let energyLevel:        Int?
    let tasksCompleted:     Int
    let tasksTotal:         Int

    // Historique semaine pour WeeklyBarChart
    let weeklyScores:       [DailyScore]

    // Helpers
    var habitsProgress: Double {
        guard habitsExpected > 0 else { return 0 }
        return Double(habitsCompleted) / Double(habitsExpected)
    }

    var tasksProgress: Double {
        guard tasksTotal > 0 else { return 0 }
        return Double(tasksCompleted) / Double(tasksTotal)
    }
}

// MARK: - DashboardService
/// Agrège toutes les données en un DashboardSnapshot.
/// Dev B branche DashboardView dessus directement.
final class DashboardService {

    private let scoreService:   ScoreService
    private let habitService:   HabitService
    private let workoutService: WorkoutService
    private let sleepService:   SleepService
    private let taskService:    TaskService

    init(
        scoreService:   ScoreService,
        habitService:   HabitService,
        workoutService: WorkoutService,
        sleepService:   SleepService,
        taskService:    TaskService
    ) {
        self.scoreService   = scoreService
        self.habitService   = habitService
        self.workoutService = workoutService
        self.sleepService   = sleepService
        self.taskService    = taskService
    }

    // MARK: - Snapshot

    /// Construit le snapshot complet pour une date.
    /// Recalcule et persiste le DailyScore au passage.
    func buildSnapshot(for date: Date = .now) throws -> DashboardSnapshot {
        // 1. Recalcul et persistance du score
        let dailyScore = try scoreService.computeAndSave(for: date)

        // 2. Données brutes habitudes
        let habitSummary = try habitService.dailySummary(for: date)

        // 3. Sport
        let workoutMinutes = try workoutService.totalDuration(for: date)

        // 4. Sommeil & énergie
        let sleepEntry  = try sleepService.fetchSleepEntry(for: date)
        let energyEntry = try sleepService.fetchEnergyEntry(for: date)

        // 5. Tâches
        let tasks         = try taskService.fetchTasks(for: date)
        let tasksCompleted = tasks.filter(\.isCompleted).count

        // 6. Historique semaine
        let weeklyScores = try scoreService.fetchWeeklyScores(ending: date)

        return DashboardSnapshot(
            date:               date,
            globalScore:        dailyScore.globalScore,
            habitScore:         dailyScore.habitScore,
            workoutScore:       dailyScore.workoutScore,
            sleepScore:         dailyScore.sleepScore,
            productivityScore:  dailyScore.productivityScore,
            energyScore:        dailyScore.energyScore,
            habitsCompleted:    habitSummary.completed,
            habitsExpected:     habitSummary.expected,
            workoutMinutes:     workoutMinutes,
            hoursSlept:         sleepEntry?.hoursSlept,
            sleepQuality:       sleepEntry?.qualityRating,
            energyLevel:        energyEntry?.level,
            tasksCompleted:     tasksCompleted,
            tasksTotal:         tasks.count,
            weeklyScores:       weeklyScores
        )
    }
}
