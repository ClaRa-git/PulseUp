import SwiftUI
import SwiftData

@Observable
final class HabitsViewModel {

    var habits: [Habit] = []
    var isLoading: Bool = false
    var showAddHabit: Bool = false
    var habitToEdit: Habit? = nil
    var errorMessage: String? = nil

    private let modelContext: ModelContext
    private let today = Calendar.current.startOfDay(for: Date())

    init(modelContext: ModelContext) {
        self.modelContext = modelContext
    }

    // MARK: - Chargement
    func loadHabits() {
        isLoading = true
        defer { isLoading = false }
        let descriptor = FetchDescriptor<Habit>(
            predicate: #Predicate { !$0.isArchived },
            sortBy: [SortDescriptor(\.createdAt)]
        )
        habits = (try? modelContext.fetch(descriptor)) ?? []
    }

    // MARK: - Computed
    var habitsForToday: [Habit] {
        habits.filter { isActiveToday($0) }
    }

    var completedToday: [Habit] {
        habitsForToday.filter { isCompletedToday($0) }
    }

    var pendingToday: [Habit] {
        habitsForToday.filter { !isCompletedToday($0) }
    }

    var completionRate: Double {
        guard !habitsForToday.isEmpty else { return 0 }
        return Double(completedToday.count) / Double(habitsForToday.count)
    }

    // MARK: - Complétion — filtré par habitId
    func toggleCompletion(for habit: Habit) {
        let descriptor = FetchDescriptor<HabitLog>()
        let allLogs = (try? modelContext.fetch(descriptor)) ?? []

        let todayLog = allLogs.first {
            $0.habitId == habit.id &&
            Calendar.current.isDate($0.date, inSameDayAs: today)
        }

        if let log = todayLog {
            modelContext.delete(log)
        } else {
            let log = HabitLog(habitId: habit.id, date: today)
            modelContext.insert(log)
        }

        try? modelContext.save()
        loadHabits()
    }

    // MARK: - CRUD
    func addHabit(name: String, icon: String, colorHex: String,
                  frequency: String, targetDays: [Int], reminderTime: Date?) {
        let habit = Habit(name: name, icon: icon, colorHex: colorHex)
        habit.frequency    = frequency
        habit.targetDays   = targetDays
        habit.reminderTime = reminderTime
        modelContext.insert(habit)
        try? modelContext.save()
        loadHabits()
    }

    func updateHabit(_ habit: Habit, name: String, icon: String, colorHex: String,
                     frequency: String, targetDays: [Int], reminderTime: Date?) {
        habit.name         = name
        habit.icon         = icon
        habit.colorHex     = colorHex
        habit.frequency    = frequency
        habit.targetDays   = targetDays
        habit.reminderTime = reminderTime
        try? modelContext.save()
        loadHabits()
    }

    func archiveHabit(_ habit: Habit) {
        habit.isArchived = true
        // Supprimer les logs liés
        let descriptor = FetchDescriptor<HabitLog>()
        let logs = (try? modelContext.fetch(descriptor)) ?? []
        logs.filter { $0.habitId == habit.id }
            .forEach { modelContext.delete($0) }
        try? modelContext.save()
        loadHabits()
    }

    func deleteHabit(_ habit: Habit) {
        // Supprimer les logs liés
        let descriptor = FetchDescriptor<HabitLog>()
        let logs = (try? modelContext.fetch(descriptor)) ?? []
        logs.filter { $0.habitId == habit.id }
            .forEach { modelContext.delete($0) }
        modelContext.delete(habit)
        try? modelContext.save()
        loadHabits()
    }

    // MARK: - Streak — filtré par habitId
    func currentStreak(for habit: Habit) -> Int {
        let descriptor = FetchDescriptor<HabitLog>()
        let allLogs = (try? modelContext.fetch(descriptor)) ?? []
        let habitLogs = allLogs.filter { $0.habitId == habit.id }

        let calendar = Calendar.current
        var streak = 0
        var checkDate = today

        for _ in 0..<365 {
            let hasLog = habitLogs.contains {
                calendar.isDate($0.date, inSameDayAs: checkDate)
            }
            if hasLog {
                streak += 1
                checkDate = calendar.date(
                    byAdding: .day, value: -1, to: checkDate
                ) ?? checkDate
            } else { break }
        }
        return streak
    }

    // MARK: - Helpers
    private func isActiveToday(_ habit: Habit) -> Bool {
        let weekday = Calendar.current.component(.weekday, from: today)
        // weekday iOS aujourd'hui = ?
        print("Weekday iOS aujourd'hui: \(weekday)")
        return habit.targetDays.contains(weekday)
    }

    func isCompletedToday(_ habit: Habit) -> Bool {
        let descriptor = FetchDescriptor<HabitLog>()
        let allLogs = (try? modelContext.fetch(descriptor)) ?? []
        return allLogs.contains {
            $0.habitId == habit.id &&
            Calendar.current.isDate($0.date, inSameDayAs: today)
        }
    }
}
