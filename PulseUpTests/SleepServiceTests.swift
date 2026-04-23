import XCTest
import SwiftData
@testable import PulseUp

final class SleepServiceTests: XCTestCase {

    var container: ModelContainer!
    var context:   ModelContext!
    var sut:       SleepService!

    override func setUpWithError() throws {
        let config = ModelConfiguration(isStoredInMemoryOnly: true)
        container  = try ModelContainer(
            for: SleepEntry.self, EnergyEntry.self,
            configurations: config
        )
        context = ModelContext(container)
        sut     = SleepService(context: context)
    }

    override func tearDownWithError() throws {
        container = nil
        context   = nil
        sut       = nil
    }

    // MARK: - SleepEntry

    func test_createSleepEntry_persistsCorrectly() throws {
        sut.createSleepEntry(hoursSlept: 7.5, qualityRating: 4)
        let entries = try sut.fetchAllSleepEntries()
        XCTAssertEqual(entries.count, 1)
        XCTAssertEqual(entries.first?.hoursSlept, 7.5)
        XCTAssertEqual(entries.first?.qualityRating, 4)
    }

    func test_fetchSleepEntry_returnsNilWhenNone() throws {
        let entry = try sut.fetchSleepEntry(for: .now)
        XCTAssertNil(entry)
    }

    func test_updateSleepEntry_updatesValues() throws {
        let entry = sut.createSleepEntry(hoursSlept: 6.0, qualityRating: 3)
        sut.updateSleepEntry(entry, hoursSlept: 8.0, qualityRating: 5)
        XCTAssertEqual(entry.hoursSlept, 8.0)
        XCTAssertEqual(entry.qualityRating, 5)
    }

    func test_deleteSleepEntry_removesFromContext() throws {
        let entry = sut.createSleepEntry(hoursSlept: 7.0, qualityRating: 4)
        sut.deleteSleepEntry(entry)
        let entries = try sut.fetchAllSleepEntries()
        XCTAssertTrue(entries.isEmpty)
    }

    // MARK: - sleepScore

    func test_sleepScore_returnsNeutral50_whenNoEntry() throws {
        let score = try sut.sleepScore(for: .now)
        XCTAssertEqual(score, 50)
    }

    func test_sleepScore_perfect_8h_quality5() throws {
        sut.createSleepEntry(hoursSlept: 8.0, qualityRating: 5)
        let score = try sut.sleepScore(for: .now)
        XCTAssertEqual(score, 100)
    }

    func test_sleepScore_cappedAt100() throws {
        sut.createSleepEntry(hoursSlept: 12.0, qualityRating: 5)
        let score = try sut.sleepScore(for: .now)
        XCTAssertEqual(score, 100)
    }

    func test_sleepScore_lowHours_lowQuality() throws {
        // 4h / 8h * 60 = 30, quality 1/5 * 40 = 8 → 38
        sut.createSleepEntry(hoursSlept: 4.0, qualityRating: 1)
        let score = try sut.sleepScore(for: .now)
        XCTAssertEqual(score, 38)
    }

    // MARK: - EnergyEntry

    func test_createEnergyEntry_persistsCorrectly() throws {
        sut.createEnergyEntry(level: 7)
        let entry = try sut.fetchEnergyEntry(for: .now)
        XCTAssertNotNil(entry)
        XCTAssertEqual(entry?.level, 7)
    }

    func test_energyScore_returnsNeutral50_whenNoEntry() throws {
        let score = try sut.energyScore(for: .now)
        XCTAssertEqual(score, 50)
    }

    func test_energyScore_level10_returns100() throws {
        sut.createEnergyEntry(level: 10)
        let score = try sut.energyScore(for: .now)
        XCTAssertEqual(score, 100)
    }

    func test_energyScore_level5_returns50() throws {
        sut.createEnergyEntry(level: 5)
        let score = try sut.energyScore(for: .now)
        XCTAssertEqual(score, 50)
    }

    // MARK: - Agrégation

    func test_averageHoursSlept_overRange() throws {
        let today     = Date.now
        let yesterday = Calendar.current.date(byAdding: .day, value: -1, to: today)!
        sut.createSleepEntry(date: today,     hoursSlept: 8.0, qualityRating: 4)
        sut.createSleepEntry(date: yesterday, hoursSlept: 6.0, qualityRating: 3)

        let avg = try sut.averageHoursSlept(from: yesterday, to: today)
        XCTAssertEqual(avg, 7.0, accuracy: 0.01)
    }
}
