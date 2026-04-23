import XCTest
import SwiftData
@testable import PulseUp

final class HabitServiceTests: XCTestCase {

    var container: ModelContainer!
    var context:   ModelContext!
    var sut:       HabitService!   // System Under Test

    override func setUpWithError() throws {
        // Container en mémoire — aucun effet sur le disque
        let config = ModelConfiguration(isStoredInMemoryOnly: true)
        container  = try ModelContainer(
            for: Habit.self, HabitLog.self,
            configurations: config
        )
        context = ModelContext(container)
        sut     = HabitService(context: context)
    }

    override func tearDownWithError() throws {
        container = nil
        context   = nil
        sut       = nil
    }


    func test_createHabit_persistsCorrectly() throws {
        let habit = sut.createHabit(name: "Méditer", icon: "brain.head.profile", colorHex: "#FF6B6B")
        let fetched = try sut.fetchActiveHabits()

        XCTAssertEqual(fetched.count, 1)
        XCTAssertEqual(fetched.first?.name, "Méditer")
        XCTAssertEqual(habit.isArchived, false)
    }

    func test_archiveHabit_removesFromActiveList() throws {
        let habit = sut.createHabit(name: "Lire")
        sut.archiveHabit(habit)

        let active = try sut.fetchActiveHabits()
        XCTAssertTrue(active.isEmpty)
        XCTAssertTrue(habit.isArchived)
    }

    func test_deleteHabit_removesFromContext() throws {
        let habit = sut.createHabit(name: "Courir")
        sut.deleteHabit(habit)

        let active = try sut.fetchActiveHabits()
        XCTAssertTrue(active.isEmpty)
    }


    func test_completeHabit_createsLog() throws {
        let habit = sut.createHabit(name: "Yoga")
        let today = Date.now

        let log = sut.completeHabit(habit, on: today)

        XCTAssertNotNil(log)
        XCTAssertTrue(sut.isCompleted(habit, on: today))
    }

    func test_completeHabit_isIdempotent() throws {
        let habit = sut.createHabit(name: "Yoga")
        let today = Date.now

        sut.completeHabit(habit, on: today)
        let secondLog = sut.completeHabit(habit, on: today) // doit être ignoré

        XCTAssertNil(secondLog)
        XCTAssertEqual(habit.logs.count, 1)
    }

    func test_uncompleteHabit_removesLog() throws {
        let habit = sut.createHabit(name: "Yoga")
        let today = Date.now

        sut.completeHabit(habit, on: today)
        XCTAssertTrue(sut.isCompleted(habit, on: today))

        sut.uncompleteHabit(habit, on: today)
        XCTAssertFalse(sut.isCompleted(habit, on: today))
    }

    func test_completionIsIsolatedPerDay() throws {
        let habit     = sut.createHabit(name: "Lire")
        let today     = Date.now
        let yesterday = Calendar.current.date(byAdding: .day, value: -1, to: today)!

        sut.completeHabit(habit, on: yesterday)

        XCTAssertTrue(sut.isCompleted(habit, on: yesterday))
        XCTAssertFalse(sut.isCompleted(habit, on: today))
    }


    func test_currentStreak_zero_whenNoLogs() throws {
        let habit = sut.createHabit(name: "Sprints")
        XCTAssertEqual(sut.currentStreak(for: habit), 0)
    }

    func test_currentStreak_one_whenOnlyToday() throws {
        let habit = sut.createHabit(name: "Sprints")
        sut.completeHabit(habit, on: .now)
        XCTAssertEqual(sut.currentStreak(for: habit), 1)
    }

    func test_currentStreak_countsConsecutiveDays() throws {
        let habit = sut.createHabit(name: "Sprints")
        let today = Calendar.current.startOfDay(for: .now)

        for offset in 0 ..< 5 {
            let day = Calendar.current.date(byAdding: .day, value: -offset, to: today)!
            sut.completeHabit(habit, on: day)
        }

        XCTAssertEqual(sut.currentStreak(for: habit), 5)
    }

    func test_currentStreak_breaksOnMissingDay() throws {
        let habit = sut.createHabit(name: "Sprints")
        let today = Calendar.current.startOfDay(for: .now)

        // Complété aujourd'hui et il y a 2 jours — trou hier
        sut.completeHabit(habit, on: today)
        let twoDaysAgo = Calendar.current.date(byAdding: .day, value: -2, to: today)!
        sut.completeHabit(habit, on: twoDaysAgo)

        XCTAssertEqual(sut.currentStreak(for: habit), 1)
    }

    func test_bestStreak_longestConsecutiveRun() throws {
        let habit = sut.createHabit(name: "Méditer")
        let today = Calendar.current.startOfDay(for: .now)

        // Série de 3 il y a 10 jours
        for offset in 10 ..< 13 {
            let day = Calendar.current.date(byAdding: .day, value: -offset, to: today)!
            sut.completeHabit(habit, on: day)
        }
        // Série de 2 aujourd'hui + hier
        for offset in 0 ..< 2 {
            let day = Calendar.current.date(byAdding: .day, value: -offset, to: today)!
            sut.completeHabit(habit, on: day)
        }

        XCTAssertEqual(sut.bestStreak(for: habit), 3)
    }


    func test_dailySummary_returnsCorrectCounts() throws {
        sut.createHabit(name: "H1") // daily
        sut.createHabit(name: "H2") // daily
        let h3 = sut.createHabit(name: "H3")
        sut.completeHabit(h3, on: .now)

        let summary = try sut.dailySummary(for: .now)

        XCTAssertEqual(summary.expected,  3)
        XCTAssertEqual(summary.completed, 1)
    }


    func test_weekdayHabit_notExpectedOnWeekend() throws {
        var habit     = sut.createHabit(name: "Daily standup")
        habit.frequency  = "weekdays"
        habit.targetDays = [2, 3, 4, 5, 6]

        // Samedi : weekday = 7
        var components        = Calendar.current.dateComponents([.yearForWeekOfYear, .weekOfYear], from: .now)
        components.weekday    = 7
        let saturday          = Calendar.current.date(from: components) ?? .now

        let expected = try sut.habitsExpected(for: saturday)
        XCTAssertFalse(expected.contains { $0.name == "Daily standup" })
    }
}
