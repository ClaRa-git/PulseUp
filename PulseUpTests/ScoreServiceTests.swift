import XCTest
import SwiftData
@testable import PulseUp

final class ScoreServiceTests: XCTestCase {

    var container:      ModelContainer!
    var context:        ModelContext!
    var habitService:   HabitService!
    var workoutService: WorkoutService!
    var sleepService:   SleepService!
    var taskService:    TaskService!
    var sut:            ScoreService!

    override func setUpWithError() throws {
        let config = ModelConfiguration(isStoredInMemoryOnly: true)
        container = try ModelContainer(
            for: Habit.self, HabitLog.self, WorkoutSession.self,
                SleepEntry.self, EnergyEntry.self, TaskEntry.self, DailyScore.self,
            configurations: config
        )
        context        = ModelContext(container)
        habitService   = HabitService(context: context)
        workoutService = WorkoutService(context: context)
        sleepService   = SleepService(context: context)
        taskService    = TaskService(context: context)
        sut            = ScoreService(
            context:        context,
            habitService:   habitService,
            workoutService: workoutService,
            sleepService:   sleepService,
            taskService:    taskService
        )
    }

    override func tearDownWithError() throws {
        container = nil; context = nil
        habitService = nil; workoutService = nil
        sleepService = nil; taskService = nil; sut = nil
    }

    // MARK: - Scores neutres (aucune donnée)

    func test_globalScore_allNeutral_whenNoData() throws {
        // Aucune habitude, séance, sommeil, tâche, énergie
        // habit=50, workout=0, sleep=50, productivity=50, energy=50
        // global = 50*0.30 + 0*0.25 + 50*0.20 + 50*0.15 + 50*0.10 = 37
        let score = try sut.computeAndSave(for: .now)
        XCTAssertEqual(score.habitScore,        50)
        XCTAssertEqual(score.workoutScore,       0)
        XCTAssertEqual(score.sleepScore,        50)
        XCTAssertEqual(score.productivityScore, 50)
        XCTAssertEqual(score.energyScore,       50)
        XCTAssertEqual(score.globalScore,       37)
    }

    // MARK: - Score habitudes

    func test_habitScore_100_whenAllCompleted() throws {
        let h1 = habitService.createHabit(name: "H1")
        let h2 = habitService.createHabit(name: "H2")
        habitService.completeHabit(h1, on: .now)
        habitService.completeHabit(h2, on: .now)

        let score = try sut.computeHabitScore(for: .now)
        XCTAssertEqual(score, 100)
    }

    func test_habitScore_50_whenHalfCompleted() throws {
        let h1 = habitService.createHabit(name: "H1")
        habitService.createHabit(name: "H2")
        habitService.completeHabit(h1, on: .now)

        let score = try sut.computeHabitScore(for: .now)
        XCTAssertEqual(score, 50)
    }

    func test_habitScore_neutral50_whenNoHabits() throws {
        let score = try sut.computeHabitScore(for: .now)
        XCTAssertEqual(score, 50)
    }

    // MARK: - Score sport

    func test_workoutScore_0_whenNoSession() throws {
        let score = try sut.computeWorkoutScore(for: .now)
        XCTAssertEqual(score, 0)
    }

    func test_workoutScore_60_whenIntensity1() throws {
        workoutService.createWorkout(activityType: "walking", durationMinutes: 30, intensityLevel: 1)
        let score = try sut.computeWorkoutScore(for: .now)
        XCTAssertEqual(score, 60) // 60 + (1-1)*10 = 60
    }

    func test_workoutScore_100_whenIntensity5() throws {
        workoutService.createWorkout(activityType: "running", durationMinutes: 45, intensityLevel: 5)
        let score = try sut.computeWorkoutScore(for: .now)
        XCTAssertEqual(score, 100) // 60 + (5-1)*10 = 100
    }

    // MARK: - Score sommeil

    func test_sleepScore_neutral50_whenNoEntry() throws {
        let score = try sut.computeSleepScore(for: .now)
        XCTAssertEqual(score, 50)
    }

    func test_sleepScore_100_whenPerfect() throws {
        sleepService.createSleepEntry(hoursSlept: 8.0, qualityRating: 5)
        let score = try sut.computeSleepScore(for: .now)
        XCTAssertEqual(score, 100)
    }

    // MARK: - Score productivité

    func test_productivityScore_neutral50_whenNoTasks() throws {
        let score = try sut.computeProductivityScore(for: .now)
        XCTAssertEqual(score, 50)
    }

    func test_productivityScore_100_whenAllDone() throws {
        let t = taskService.createTask(title: "Tâche 1")
        taskService.completeTask(t)
        let score = try sut.computeProductivityScore(for: .now)
        XCTAssertEqual(score, 100)
    }

    // MARK: - Persistance

    func test_computeAndSave_persistsDailyScore() throws {
        try sut.computeAndSave(for: .now)
        let fetched = try sut.fetchScore(for: .now)
        XCTAssertNotNil(fetched)
    }

    func test_computeAndSave_updatesExistingScore() throws {
        try sut.computeAndSave(for: .now)

        // Ajoute des données puis recalcule
        let h = habitService.createHabit(name: "Méditer")
        habitService.completeHabit(h, on: .now)
        let score = try sut.computeAndSave(for: .now)

        XCTAssertGreaterThan(score.habitScore, 50)
    }

    // MARK: - Score global formule

    func test_globalScore_formula_isCorrect() throws {
        // Données contrôlées : habit=100, workout=100, sleep=100, prod=100, energy=100
        let h = habitService.createHabit(name: "H")
        habitService.completeHabit(h, on: .now)
        workoutService.createWorkout(activityType: "running", durationMinutes: 45, intensityLevel: 5)
        sleepService.createSleepEntry(hoursSlept: 8.0, qualityRating: 5)
        let t = taskService.createTask(title: "T")
        taskService.completeTask(t)
        sleepService.createEnergyEntry(level: 10)

        let score = try sut.computeAndSave(for: .now)
        XCTAssertEqual(score.globalScore, 100)
    }
}
