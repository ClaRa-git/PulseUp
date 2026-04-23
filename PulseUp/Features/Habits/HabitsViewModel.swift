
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

    // MARK: - Habitudes actives aujourd'hui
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

    // MARK: - Validation du jour (1 seul log par jour)
    func toggleCompletion(for habit: Habit) {
        if isCompletedToday(habit) {
            // Supprimer le log du jour
            if let log = habit.logs.first(where: {
                Calendar.current.isDate($0.date, inSameDayAs: today)
            }) {
                modelContext.delete(log)
            }
        } else {
            // Créer un nouveau log
            let log = HabitLog(date: today)
            habit.logs.append(log)
        }

        try? modelContext.save()
    }

    // MARK: - CRUD
    func addHabit(name: String, icon: String, colorHex: String,
                  frequency: String, targetDays: [Int], reminderTime: Date?) {
        let habit = Habit(name: name, icon: icon, colorHex: colorHex)
        habit.frequency = frequency
        habit.targetDays = targetDays
        habit.reminderTime = reminderTime
        modelContext.insert(habit)
        try? modelContext.save()
        loadHabits()
    }

    func updateHabit(_ habit: Habit, name: String, icon: String, colorHex: String,
                     frequency: String, targetDays: [Int], reminderTime: Date?) {
        habit.name = name
        habit.icon = icon
        habit.colorHex = colorHex
        habit.frequency = frequency
        habit.targetDays = targetDays
        habit.reminderTime = reminderTime
        try? modelContext.save()
        loadHabits()
    }

    func archiveHabit(_ habit: Habit) {
        habit.isArchived = true
        try? modelContext.save()
        loadHabits()
    }

    func deleteHabit(_ habit: Habit) {
        modelContext.delete(habit)
        try? modelContext.save()
        loadHabits()
    }

    // MARK: - Streak courant
    func currentStreak(for habit: Habit) -> Int {
        let calendar = Calendar.current
        var streak = 0
        var checkDate = today

        while true {
            let hasLog = habit.logs.contains {
                calendar.isDate($0.date, inSameDayAs: checkDate)
            }
            if hasLog {
                streak += 1
                checkDate = calendar.date(byAdding: .day, value: -1, to: checkDate) ?? checkDate
            } else {
                break
            }
        }
        return streak
    }

    // MARK: - Helpers privés
    private func isActiveToday(_ habit: Habit) -> Bool {
        let weekday = Calendar.current.component(.weekday, from: today)
        return habit.targetDays.contains(weekday)
    }

    func isCompletedToday(_ habit: Habit) -> Bool {
        habit.logs.contains {
            Calendar.current.isDate($0.date, inSameDayAs: today)
        }
    }
}
