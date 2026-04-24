import Foundation
import SwiftData

// MARK: - BadgeService
final class BadgeService {

    private let context: ModelContext
    private let scoreService: ScoreService

    init(context: ModelContext,
         scoreService: ScoreService) {
        self.context      = context
        self.scoreService = scoreService
    }

    // MARK: - Badges débloqués
    func fetchUnlocked() throws -> [Badge] {
        let descriptor = FetchDescriptor<Badge>(
            sortBy: [SortDescriptor(\.unlockedAt, order: .reverse)]
        )
        return try context.fetch(descriptor)
    }

    func isUnlocked(_ identifier: String) -> Bool {
        let descriptor = FetchDescriptor<Badge>(
            predicate: #Predicate { $0.identifier == identifier }
        )
        return ((try? context.fetch(descriptor))?.isEmpty == false)
    }

    // MARK: - Évaluation complète
    @discardableResult
    func evaluateAndUnlock() -> [BadgeDefinition] {
        var newlyUnlocked: [BadgeDefinition] = []

        for definition in BadgeDefinition.all {
            guard !isUnlocked(definition.identifier) else { continue }
            if shouldUnlock(definition) {
                unlock(definition)
                newlyUnlocked.append(definition)
            }
        }
        return newlyUnlocked
    }

    // MARK: - Logique par badge
    private func shouldUnlock(_ def: BadgeDefinition) -> Bool {
        switch def.identifier {

        // MARK: Habitudes — accès direct aux logs
        case "first_habit_complete":
            let logs = fetchLogs()
            return !logs.isEmpty

        case "habit_streak_3":
            return checkStreakInLogs(fetchLogs(), days: 3)

        case "habit_streak_7":
            return checkStreakInLogs(fetchLogs(), days: 7)

        case "habit_streak_30":
            return checkStreakInLogs(fetchLogs(), days: 30)

        case "all_habits_day":
            let habits   = fetchHabits()
            let logs     = fetchLogs()
            let weekday  = Calendar.current.component(.weekday, from: Date())
            let expected = habits.filter { $0.targetDays.contains(weekday) }
            let doneToday = logs.filter { Calendar.current.isDateInToday($0.date) }
            return !expected.isEmpty && doneToday.count >= expected.count

        // MARK: Sport
        case "first_workout":
            return !fetchWorkouts().isEmpty

        case "workout_5_total":
            return fetchWorkouts().count >= 5

        case "workout_20_total":
            return fetchWorkouts().count >= 20

        case "workout_intensity_5":
            return fetchWorkouts().contains { $0.intensityLevel == 5 }

        // MARK: Sommeil
        case "first_sleep":
            return !fetchSleepEntries().isEmpty

        case "sleep_8h":
            return fetchSleepEntries().contains { $0.hoursSlept >= 8.0 }

        case "sleep_quality_5":
            return fetchSleepEntries().contains { $0.qualityRating == 5 }

        // MARK: Score
        case "score_50_first":
            return fetchScores().contains { $0.globalScore >= 50 }

        case "score_75_first":
            return fetchScores().contains { $0.globalScore >= 75 }

        case "score_100_first":
            return fetchScores().contains { $0.globalScore == 100 }

        // MARK: Régularité
        case "consistency_7_days":
            return checkConsecutiveDays(7)

        case "consistency_30_days":
            return checkConsecutiveDays(30)

        default:
            return false
        }
    }

    // MARK: - Unlock
    private func unlock(_ definition: BadgeDefinition) {
        let badge = Badge(identifier: definition.identifier)
        context.insert(badge)
        try? context.save()
    }

    // MARK: - Fetch directs (sans passer par les services)
    private func fetchLogs() -> [HabitLog] {
        let descriptor = FetchDescriptor<HabitLog>(
            sortBy: [SortDescriptor(\.date, order: .reverse)]
        )
        return (try? context.fetch(descriptor)) ?? []
    }

    private func fetchHabits() -> [Habit] {
        let descriptor = FetchDescriptor<Habit>(
            predicate: #Predicate { !$0.isArchived }
        )
        return (try? context.fetch(descriptor)) ?? []
    }

    private func fetchWorkouts() -> [WorkoutSession] {
        let descriptor = FetchDescriptor<WorkoutSession>()
        return (try? context.fetch(descriptor)) ?? []
    }

    private func fetchSleepEntries() -> [SleepEntry] {
        let descriptor = FetchDescriptor<SleepEntry>()
        return (try? context.fetch(descriptor)) ?? []
    }

    private func fetchScores() -> [DailyScore] {
        let descriptor = FetchDescriptor<DailyScore>()
        return (try? context.fetch(descriptor)) ?? []
    }

    // MARK: - Streak dans les logs
    private func checkStreakInLogs(_ logs: [HabitLog], days: Int) -> Bool {
        let calendar = Calendar.current
        var streak = 0
        for offset in 0..<days {
            let date = calendar.date(byAdding: .day, value: -offset, to: Date()) ?? Date()
            let hasLog = logs.contains {
                calendar.isDate($0.date, inSameDayAs: date)
            }
            if hasLog { streak += 1 } else { break }
        }
        return streak >= days
    }

    // MARK: - Régularité consécutive
    private func checkConsecutiveDays(_ days: Int) -> Bool {
        let calendar  = Calendar.current
        let logs      = fetchLogs()
        let sleeps    = fetchSleepEntries()
        let workouts  = fetchWorkouts()

        var streak = 0
        for offset in 0..<days {
            let date = calendar.date(byAdding: .day, value: -offset, to: Date()) ?? Date()
            let hasLog     = logs.contains     { calendar.isDate($0.date,      inSameDayAs: date) }
            let hasSleep   = sleeps.contains   { calendar.isDate($0.date,      inSameDayAs: date) }
            let hasWorkout = workouts.contains  { calendar.isDate($0.startDate, inSameDayAs: date) }

            if hasLog || hasSleep || hasWorkout { streak += 1 } else { break }
        }
        return streak >= days
    }
}
