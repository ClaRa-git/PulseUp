import Foundation
import SwiftData

final class HabitService {

    private let context: ModelContext

    init(context: ModelContext) {
        self.context = context
    }

    
    @discardableResult
    func createHabit(
        name: String,
        icon: String = "checkmark.circle",
        colorHex: String = "#4F8EF7",
        frequency: String = "daily",
        targetDays: [Int] = [1, 2, 3, 4, 5, 6, 7],
        reminderTime: Date? = nil
    ) -> Habit {
        let habit = Habit(name: name, icon: icon, colorHex: colorHex)
        habit.frequency = frequency
        habit.targetDays = targetDays
        habit.reminderTime = reminderTime
        context.insert(habit)
        save()
        return habit
    }

    func updateHabit(
        _ habit: Habit,
        name: String? = nil,
        icon: String? = nil,
        colorHex: String? = nil,
        frequency: String? = nil,
        targetDays: [Int]? = nil,
        reminderTime: Date? = nil
    ) {
        if let name       { habit.name        = name }
        if let icon       { habit.icon        = icon }
        if let colorHex   { habit.colorHex    = colorHex }
        if let frequency  { habit.frequency   = frequency }
        if let targetDays { habit.targetDays  = targetDays }
        habit.reminderTime = reminderTime
        save()
    }

    func archiveHabit(_ habit: Habit) {
        habit.isArchived = true
        save()
    }

    func deleteHabit(_ habit: Habit) {
        context.delete(habit)
        save()
    }


    func fetchActiveHabits() throws -> [Habit] {
        let descriptor = FetchDescriptor<Habit>(
            predicate: #Predicate { !$0.isArchived },
            sortBy: [SortDescriptor(\.createdAt)]
        )
        return try context.fetch(descriptor)
    }


    func habitsExpected(for date: Date) throws -> [Habit] {
        let all = try fetchActiveHabits()
        let weekday = Calendar.current.component(.weekday, from: date) // 1 = dim, 7 = sam
        return all.filter { habit in
            isHabitExpected(habit, on: weekday)
        }
    }

    
    func isCompleted(_ habit: Habit, on date: Date) -> Bool {
        let startOfDay = Calendar.current.startOfDay(for: date)
        return habit.logs.contains { log in
            Calendar.current.startOfDay(for: log.date) == startOfDay
        }
    }


    @discardableResult
    func completeHabit(_ habit: Habit, on date: Date = .now, note: String? = nil) -> HabitLog? {
        guard !isCompleted(habit, on: date) else { return nil }

        let log = HabitLog(habitId: habit.id, date: date)
        log.note = note
        habit.logs.append(log)
        context.insert(log)
        save()
        return log
    }


    func uncompleteHabit(_ habit: Habit, on date: Date = .now) {
        let startOfDay = Calendar.current.startOfDay(for: date)
        if let log = habit.logs.first(where: {
            Calendar.current.startOfDay(for: $0.date) == startOfDay
        }) {
            context.delete(log)
            save()
        }
    }


    func currentStreak(for habit: Habit) -> Int {
        let sortedDays = completedDays(for: habit).sorted(by: >)
        guard let first = sortedDays.first else { return 0 }

        let today     = Calendar.current.startOfDay(for: .now)
        let yesterday = Calendar.current.date(byAdding: .day, value: -1, to: today)!

        // La série doit être ancrée sur aujourd'hui ou hier
        guard first == today || first == yesterday else { return 0 }

        var streak = 0
        var cursor = first
        for day in sortedDays {
            if day == cursor {
                streak += 1
                cursor = Calendar.current.date(byAdding: .day, value: -1, to: cursor)!
            } else {
                break
            }
        }
        return streak
    }


    func bestStreak(for habit: Habit) -> Int {
        let sortedDays = completedDays(for: habit).sorted(by: >)
        guard !sortedDays.isEmpty else { return 0 }

        var best    = 1
        var current = 1
        for i in 1 ..< sortedDays.count {
            let expected = Calendar.current.date(byAdding: .day, value: -1, to: sortedDays[i - 1])!
            if sortedDays[i] == expected {
                current += 1
                best = max(best, current)
            } else {
                current = 1
            }
        }
        return best
    }


    func dailySummary(for date: Date) throws -> (expected: Int, completed: Int) {
        let expected  = try habitsExpected(for: date)
        let completed = expected.filter { isCompleted($0, on: date) }
        return (expected.count, completed.count)
    }


    private func isHabitExpected(_ habit: Habit, on weekday: Int) -> Bool {
        switch habit.frequency {
        case "daily":    return true
        case "weekdays": return (2...6).contains(weekday)   // lun–ven (Calendar weekday)
        case "weekends": return weekday == 1 || weekday == 7 // dim ou sam
        case "custom":   return habit.targetDays.contains(weekday)
        default:         return true
        }
    }

    private func completedDays(for habit: Habit) -> [Date] {
        habit.logs.map { Calendar.current.startOfDay(for: $0.date) }
    }

    private func save() {
        do {
            try context.save()
        } catch {
            // En production : logger l'erreur (OSLog ou Crashlytics V2)
            print("[HabitService] Save error: \(error)")
        }
    }
}
