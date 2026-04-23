import Foundation
import SwiftData

// MARK: - HistoryDayEntry
/// Snapshot d'une journée pour l'affichage dans HistoryView.
struct HistoryDayEntry: Identifiable {
    let id         = UUID()
    let date:        Date
    let globalScore: Int
    let habitScore:  Int
    let workoutScore: Int
    let sleepScore:  Int
    let productivityScore: Int
    let energyScore: Int

    // Données brutes pour les mini-infos
    let habitsCompleted: Int
    let habitsExpected:  Int
    let workoutMinutes:  Int
    let hoursSlept:      Double?
    let tasksCompleted:  Int
    let tasksTotal:      Int

    var hasData: Bool { globalScore > 0 }

    var shortDateLabel: String {
        let f = DateFormatter()
        f.dateFormat = "EEE d"
        f.locale = Locale(identifier: "fr_FR")
        return f.string(from: date).capitalized
    }

    var monthLabel: String {
        let f = DateFormatter()
        f.dateFormat = "MMMM yyyy"
        f.locale = Locale(identifier: "fr_FR")
        return f.string(from: date).capitalized
    }
}

// MARK: - HistoryPeriod
enum HistoryPeriod: String, CaseIterable, Identifiable {
    case week  = "7 jours"
    case month = "30 jours"
    case threeMonths = "3 mois"

    var id: String { rawValue }

    var dayCount: Int {
        switch self {
        case .week:        return 7
        case .month:       return 30
        case .threeMonths: return 90
        }
    }
}

// MARK: - HistoryViewModel
@Observable
final class HistoryViewModel {

    var entries:        [HistoryDayEntry] = []
    var selectedPeriod: HistoryPeriod     = .week
    var isLoading:      Bool              = false
    var errorMessage:   String?           = nil

    // Stats résumées pour le header
    var averageScore:   Int  { guard !scoredEntries.isEmpty else { return 0 }
                               return scoredEntries.map(\.globalScore).reduce(0, +) / scoredEntries.count }
    var bestScore:      Int  { scoredEntries.map(\.globalScore).max() ?? 0 }
    var activeDays:     Int  { scoredEntries.count }

    private var scoredEntries: [HistoryDayEntry] { entries.filter(\.hasData) }

    private let modelContext: ModelContext

    init(modelContext: ModelContext) {
        self.modelContext = modelContext
    }

    // MARK: - Intent

    func load() {
        isLoading    = true
        errorMessage = nil
        entries      = buildEntries(for: selectedPeriod)
        isLoading    = false
    }

    func changePeriod(_ period: HistoryPeriod) {
        selectedPeriod = period
        load()
    }

    // MARK: - Construction des entrées

    private func buildEntries(for period: HistoryPeriod) -> [HistoryDayEntry] {
        let calendar  = Calendar.current
        let todayStart = calendar.startOfDay(for: Date())

        // Fetch une seule fois toutes les données nécessaires
        let scores   = fetchAllScores()
        let habits   = fetchActiveHabits()
        let sessions = fetchAllWorkouts()
        let sleepEntries  = fetchAllSleep()
        let tasks    = fetchAllTasks()

        return (0 ..< period.dayCount).compactMap { daysAgo -> HistoryDayEntry? in
            guard let date = calendar.date(byAdding: .day, value: -daysAgo, to: todayStart) else { return nil }

            // DailyScore persisté
            let score = scores.first { calendar.isDate($0.date, inSameDayAs: date) }

            // Habitudes
            let weekday        = calendar.component(.weekday, from: date)
            let expectedHabits = habits.filter { $0.targetDays.contains(weekday) }
            let completedHabits = expectedHabits.filter { habit in
                habit.logs.contains { calendar.isDate($0.date, inSameDayAs: date) }
            }

            // Sport
            let daySessions   = sessions.filter { calendar.isDate($0.startDate, inSameDayAs: date) }
            let workoutMinutes = daySessions.map(\.durationMinutes).reduce(0, +)

            // Sommeil
            let sleepEntry = sleepEntries.first { calendar.isDate($0.date, inSameDayAs: date) }

            // Tâches
            let dayTasks       = tasks.filter { calendar.isDate($0.date, inSameDayAs: date) }
            let completedTasks = dayTasks.filter(\.isCompleted).count

            return HistoryDayEntry(
                date:              date,
                globalScore:       score?.globalScore       ?? 0,
                habitScore:        score?.habitScore        ?? 0,
                workoutScore:      score?.workoutScore      ?? 0,
                sleepScore:        score?.sleepScore        ?? 0,
                productivityScore: score?.productivityScore ?? 0,
                energyScore:       score?.energyScore       ?? 0,
                habitsCompleted:   completedHabits.count,
                habitsExpected:    expectedHabits.count,
                workoutMinutes:    workoutMinutes,
                hoursSlept:        sleepEntry?.hoursSlept,
                tasksCompleted:    completedTasks,
                tasksTotal:        dayTasks.count
            )
        }.reversed() // du plus ancien au plus récent
    }

    // MARK: - Fetch helpers (sans throw — silencieux comme Dev B)

    private func fetchAllScores() -> [DailyScore] {
        let end   = Calendar.current.startOfDay(for: Date())
        let start = Calendar.current.date(byAdding: .day, value: -(selectedPeriod.dayCount - 1), to: end)!
        let descriptor = FetchDescriptor<DailyScore>(
            predicate: #Predicate { $0.date >= start && $0.date <= end }
        )
        return (try? modelContext.fetch(descriptor)) ?? []
    }

    private func fetchActiveHabits() -> [Habit] {
        let descriptor = FetchDescriptor<Habit>(
            predicate: #Predicate { !$0.isArchived }
        )
        return (try? modelContext.fetch(descriptor)) ?? []
    }

    private func fetchAllWorkouts() -> [WorkoutSession] {
        let end   = Calendar.current.startOfDay(for: Date())
        let start = Calendar.current.date(byAdding: .day, value: -(selectedPeriod.dayCount - 1), to: end)!
        let descriptor = FetchDescriptor<WorkoutSession>(
            predicate: #Predicate { $0.startDate >= start }
        )
        return (try? modelContext.fetch(descriptor)) ?? []
    }

    private func fetchAllSleep() -> [SleepEntry] {
        let end   = Calendar.current.startOfDay(for: Date())
        let start = Calendar.current.date(byAdding: .day, value: -(selectedPeriod.dayCount - 1), to: end)!
        let descriptor = FetchDescriptor<SleepEntry>(
            predicate: #Predicate { $0.date >= start && $0.date <= end }
        )
        return (try? modelContext.fetch(descriptor)) ?? []
    }

    private func fetchAllTasks() -> [TaskEntry] {
        let end   = Calendar.current.startOfDay(for: Date())
        let start = Calendar.current.date(byAdding: .day, value: -(selectedPeriod.dayCount - 1), to: end)!
        let descriptor = FetchDescriptor<TaskEntry>(
            predicate: #Predicate { $0.date >= start && $0.date <= end }
        )
        return (try? modelContext.fetch(descriptor)) ?? []
    }
}
