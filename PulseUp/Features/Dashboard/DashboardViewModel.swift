
import SwiftUI
import SwiftData

@Observable
final class DashboardViewModel {

    // MARK: - État UI
    var globalScore: Int = 0
    var habitScore: Int = 0
    var workoutScore: Int = 0
    var sleepScore: Int = 0
    var productivityScore: Int = 0
    var energyScore: Int = 0

    var habitsCompletedToday: Int = 0
    var habitsTotalToday: Int = 0
    var hasWorkoutToday: Bool = false
    var workoutDurationToday: Int = 0
    var sleepHoursToday: Double = 0
    var sleepQualityToday: Int = 0
    var energyLevelToday: Int = 0
    var tasksCompletedToday: Int = 0
    var tasksTotalToday: Int = 0

    var weeklyScores: [DailyScorePoint] = []
    var isLoading: Bool = false
    var lastUpdated: Date = Date()

    // MARK: - Dépendances (injectées depuis AppEnvironment)
    private let modelContext: ModelContext

    init(modelContext: ModelContext) {
        self.modelContext = modelContext
    }

    // MARK: - Chargement
    @MainActor
    func loadDashboard() async {
        isLoading = true
        defer { isLoading = false }

        let today = Calendar.current.startOfDay(for: Date())

        loadHabits(for: today)
        loadWorkout(for: today)
        loadSleep(for: today)
        loadEnergy(for: today)
        loadTasks(for: today)
        loadWeeklyScores()
        computeScore()

        lastUpdated = Date()
    }

    // MARK: - Habitudes
    private func loadHabits(for date: Date) {
        let descriptor = FetchDescriptor<Habit>(
            predicate: #Predicate { !$0.isArchived }
        )
        let habits = (try? modelContext.fetch(descriptor)) ?? []

        let activeHabits = habits.filter { habit in
            isHabitActiveOn(habit: habit, date: date)
        }

        let completedCount = activeHabits.filter { habit in
            habit.logs.contains { Calendar.current.isDate($0.date, inSameDayAs: date) }
        }.count

        habitsCompletedToday = completedCount
        habitsTotalToday = activeHabits.count

        habitScore = habitsTotalToday > 0
            ? Int(Double(habitsCompletedToday) / Double(habitsTotalToday) * 100)
            : 50
    }

    private func isHabitActiveOn(habit: Habit, date: Date) -> Bool {
        let weekday = Calendar.current.component(.weekday, from: date)
        return habit.targetDays.contains(weekday)
    }

    // MARK: - Sport
    private func loadWorkout(for date: Date) {
        let descriptor = FetchDescriptor<WorkoutSession>()
        let sessions = (try? modelContext.fetch(descriptor)) ?? []

        let todaySessions = sessions.filter {
            Calendar.current.isDate($0.startDate, inSameDayAs: date)
        }

        hasWorkoutToday = !todaySessions.isEmpty
        workoutDurationToday = todaySessions.reduce(0) { $0 + $1.durationMinutes }

        if todaySessions.isEmpty {
            workoutScore = 0
        } else {
            let avgIntensity = Double(todaySessions.reduce(0) { $0 + $1.intensityLevel }) / Double(todaySessions.count)
            workoutScore = min(100, 60 + Int((avgIntensity - 1) * 10))
        }
    }

    // MARK: - Sommeil
    private func loadSleep(for date: Date) {
        let descriptor = FetchDescriptor<SleepEntry>()
        let entries = (try? modelContext.fetch(descriptor)) ?? []

        if let entry = entries.first(where: { Calendar.current.isDate($0.date, inSameDayAs: date) }) {
            sleepHoursToday = entry.hoursSlept
            sleepQualityToday = entry.qualityRating
            sleepScore = min(100, Int((entry.hoursSlept / 8.0 * 60) + (Double(entry.qualityRating) / 5.0 * 40)))
        } else {
            sleepScore = 50
        }
    }

    // MARK: - Énergie
    private func loadEnergy(for date: Date) {
        let descriptor = FetchDescriptor<EnergyEntry>()
        let entries = (try? modelContext.fetch(descriptor)) ?? []

        if let entry = entries.first(where: { Calendar.current.isDate($0.date, inSameDayAs: date) }) {
            energyLevelToday = entry.level
            energyScore = entry.level * 10
        } else {
            energyScore = 50
        }
    }

    // MARK: - Productivité
    private func loadTasks(for date: Date) {
        let descriptor = FetchDescriptor<TaskEntry>()
        let tasks = (try? modelContext.fetch(descriptor)) ?? []

        let todayTasks = tasks.filter {
            Calendar.current.isDate($0.date, inSameDayAs: date)
        }

        tasksCompletedToday = todayTasks.filter { $0.isCompleted }.count
        tasksTotalToday = todayTasks.count

        productivityScore = todayTasks.isEmpty
            ? 50
            : Int(Double(tasksCompletedToday) / Double(tasksTotalToday) * 100)
    }

    // MARK: - Score global
    private func computeScore() {
        let habitsPart = Double(habitScore) * 0.30
        let workoutPart = Double(workoutScore) * 0.25
        let sleepPart = Double(sleepScore) * 0.20
        let productivityPart = Double(productivityScore) * 0.15
        let energyPart = Double(energyScore) * 0.10

        let total = habitsPart + workoutPart + sleepPart + productivityPart + energyPart
        globalScore = Int(total.rounded())
    }
    // MARK: - Scores de la semaine (7 derniers jours)
    private func loadWeeklyScores() {
        let calendar = Calendar.current
        let descriptor = FetchDescriptor<DailyScore>()
        let scores = (try? modelContext.fetch(descriptor)) ?? []

        weeklyScores = (0..<7).map { daysAgo in
            let date = calendar.date(byAdding: .day, value: -daysAgo, to: Date()) ?? Date()
            let dayStart = calendar.startOfDay(for: date)

            let score = scores.first { calendar.isDate($0.date, inSameDayAs: dayStart) }

            return DailyScorePoint(
                date: dayStart,
                score: score?.globalScore ?? 0,
                isToday: daysAgo == 0
            )
        }.reversed()
    }
}

// MARK: - Modèle pour Swift Charts
struct DailyScorePoint: Identifiable {
    let id = UUID()
    let date: Date
    let score: Int
    let isToday: Bool

    var shortLabel: String {
        let formatter = DateFormatter()
        formatter.dateFormat = "EEE"
        formatter.locale = Locale(identifier: "fr_FR")
        return formatter.string(from: date).prefix(2).capitalized
    }
}
