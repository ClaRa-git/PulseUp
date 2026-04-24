import XCTest
import SwiftData
@testable import PulseUp

final class WorkoutServiceTests: XCTestCase {

    var container: ModelContainer!
    var context:   ModelContext!
    var sut:       WorkoutService!

    override func setUpWithError() throws {
        let config = ModelConfiguration(isStoredInMemoryOnly: true)
        container  = try ModelContainer(
            for: WorkoutSession.self,
            configurations: config
        )
        context = ModelContext(container)
        sut     = WorkoutService(context: context)
    }

    override func tearDownWithError() throws {
        container = nil
        context   = nil
        sut       = nil
    }

    // MARK: - CRUD

    func test_createWorkout_persistsCorrectly() throws {
        sut.createWorkout(activityType: "running", durationMinutes: 30, intensityLevel: 3)
        let all = try sut.fetchAll()
        XCTAssertEqual(all.count, 1)
        XCTAssertEqual(all.first?.activityType, "running")
        XCTAssertEqual(all.first?.durationMinutes, 30)
        XCTAssertEqual(all.first?.source, "manual")
    }

    func test_updateWorkout_updatesValues() throws {
        let session = sut.createWorkout(activityType: "walking", durationMinutes: 20, intensityLevel: 2)
        sut.updateWorkout(session, activityType: "running", durationMinutes: 45, intensityLevel: 4)
        XCTAssertEqual(session.activityType, "running")
        XCTAssertEqual(session.durationMinutes, 45)
        XCTAssertEqual(session.intensityLevel, 4)
    }

    func test_deleteWorkout_removesFromContext() throws {
        let session = sut.createWorkout(activityType: "cycling", durationMinutes: 60, intensityLevel: 3)
        sut.deleteWorkout(session)
        let all = try sut.fetchAll()
        XCTAssertTrue(all.isEmpty)
    }

    // MARK: - Fetch par date

    func test_fetchSessions_returnsOnlyTodaySessions() throws {
        let today     = Date.now
        let yesterday = Calendar.current.date(byAdding: .day, value: -1, to: today)!

        sut.createWorkout(activityType: "running",  durationMinutes: 30, intensityLevel: 3, startDate: today)
        sut.createWorkout(activityType: "cycling",  durationMinutes: 45, intensityLevel: 2, startDate: yesterday)

        let todaySessions = try sut.fetchSessions(for: today)
        XCTAssertEqual(todaySessions.count, 1)
        XCTAssertEqual(todaySessions.first?.activityType, "running")
    }

    func test_fetchSessions_returnsEmpty_whenNoneToday() throws {
        let yesterday = Calendar.current.date(byAdding: .day, value: -1, to: Date.now)!
        sut.createWorkout(activityType: "walking", durationMinutes: 30, intensityLevel: 1, startDate: yesterday)

        let todaySessions = try sut.fetchSessions(for: .now)
        XCTAssertTrue(todaySessions.isEmpty)
    }

    func test_fetchSessions_range() throws {
        let today     = Date.now
        let yesterday = Calendar.current.date(byAdding: .day, value: -1, to: today)!
        let twoDaysAgo = Calendar.current.date(byAdding: .day, value: -2, to: today)!

        sut.createWorkout(activityType: "running", durationMinutes: 30, intensityLevel: 3, startDate: today)
        sut.createWorkout(activityType: "cycling", durationMinutes: 45, intensityLevel: 2, startDate: yesterday)
        sut.createWorkout(activityType: "walking", durationMinutes: 20, intensityLevel: 1, startDate: twoDaysAgo)

        let sessions = try sut.fetchSessions(from: yesterday, to: today)
        XCTAssertEqual(sessions.count, 2)
    }

    // MARK: - workoutScore

    func test_workoutScore_0_whenNoSession() throws {
        let score = try sut.workoutScore(for: .now)
        XCTAssertEqual(score, 0)
    }

    func test_workoutScore_60_whenIntensity1() throws {
        sut.createWorkout(activityType: "walking", durationMinutes: 30, intensityLevel: 1)
        let score = try sut.workoutScore(for: .now)
        XCTAssertEqual(score, 60)
    }

    func test_workoutScore_70_whenIntensity2() throws {
        sut.createWorkout(activityType: "cycling", durationMinutes: 30, intensityLevel: 2)
        let score = try sut.workoutScore(for: .now)
        XCTAssertEqual(score, 70)
    }

    func test_workoutScore_100_whenIntensity5() throws {
        sut.createWorkout(activityType: "running", durationMinutes: 45, intensityLevel: 5)
        let score = try sut.workoutScore(for: .now)
        XCTAssertEqual(score, 100) // 60 + (5-1)*10 = 100
    }

    func test_workoutScore_cappedAt100() throws {
        // Même si plusieurs séances à intensité max
        sut.createWorkout(activityType: "running",  durationMinutes: 60, intensityLevel: 5)
        sut.createWorkout(activityType: "strength", durationMinutes: 60, intensityLevel: 5)
        let score = try sut.workoutScore(for: .now)
        XCTAssertEqual(score, 100)
    }

    func test_workoutScore_averagesIntensityAcrossSessions() throws {
        // intensité 2 + intensité 4 → moyenne 3 → 60 + (3-1)*10 = 80
        sut.createWorkout(activityType: "walking", durationMinutes: 30, intensityLevel: 2)
        sut.createWorkout(activityType: "running", durationMinutes: 30, intensityLevel: 4)
        let score = try sut.workoutScore(for: .now)
        XCTAssertEqual(score, 80)
    }

    // MARK: - totalDuration

    func test_totalDuration_sumsAllSessions() throws {
        sut.createWorkout(activityType: "running",  durationMinutes: 30, intensityLevel: 3)
        sut.createWorkout(activityType: "mobility", durationMinutes: 15, intensityLevel: 1)
        let total = try sut.totalDuration(for: .now)
        XCTAssertEqual(total, 45)
    }

    func test_totalDuration_0_whenNoSession() throws {
        let total = try sut.totalDuration(for: .now)
        XCTAssertEqual(total, 0)
    }

    func test_totalDuration_ignoresOtherDays() throws {
        let yesterday = Calendar.current.date(byAdding: .day, value: -1, to: Date.now)!
        sut.createWorkout(activityType: "running", durationMinutes: 60, intensityLevel: 3, startDate: yesterday)
        sut.createWorkout(activityType: "walking", durationMinutes: 20, intensityLevel: 1)

        let total = try sut.totalDuration(for: .now)
        XCTAssertEqual(total, 20)
    }
}
