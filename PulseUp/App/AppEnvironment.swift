import SwiftUI
import SwiftData

// MARK: - AppEnvironment
/// Point central d'injection de tous les services.
/// Passé via .environment() dans PulseUpApp — accessible partout via @Environment.
@MainActor
@Observable
final class AppEnvironment {

    let habitService:       HabitService
    let workoutService:     WorkoutService
    let sleepService:       SleepService
    let taskService:        TaskService
    let scoreService:       ScoreService
    let dashboardService:   DashboardService
    let healthKitService:   HealthKitService
    let notificationService: NotificationService
    let badgeService: BadgeService
    let exportService: ExportService

    init(modelContext: ModelContext) {
        // Services de base
        self.habitService    = HabitService(context: modelContext)
        self.workoutService  = WorkoutService(context: modelContext)
        self.sleepService    = SleepService(context: modelContext)
        self.taskService     = TaskService(context: modelContext)
        self.healthKitService    = HealthKitService(context: modelContext)
        self.notificationService = NotificationService()

        // ScoreService dépend des 4 services de base
        self.scoreService = ScoreService(
            context:        modelContext,
            habitService:   habitService,
            workoutService: workoutService,
            sleepService:   sleepService,
            taskService:    taskService
        )

        // DashboardService dépend de tous
        self.dashboardService = DashboardService(
            scoreService:   scoreService,
            habitService:   habitService,
            workoutService: workoutService,
            sleepService:   sleepService,
            taskService:    taskService
        )
        self.badgeService = BadgeService(
            context: modelContext,
            scoreService: scoreService
        )
        self.exportService = ExportService(context: modelContext)
    }

    // MARK: - Setup au lancement

    /// À appeler dans PulseUpApp après init — setup asynchrone non bloquant.
    func setupOnLaunch(profile: UserProfile?) {
        guard let profile, profile.notificationsEnabled else { return }

        // Replanifie les rappels habitudes au cas où ils auraient été purgés par iOS
        Task.detached(priority: .background) { [weak self] in
            guard let self else { return }
            let habits = (try? self.habitService.fetchActiveHabits()) ?? []
            self.notificationService.rescheduleAllHabitReminders(from: habits)
            self.notificationService.scheduleInactivityAlert(hour: profile.dailyEndHour - 1)
        }
    }
}
