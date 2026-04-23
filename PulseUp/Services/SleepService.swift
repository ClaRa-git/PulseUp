
import Foundation
import SwiftData

// MARK: - SleepService (stub — sera complété par Dev A)
final class SleepService {

    private let context: ModelContext

    init(context: ModelContext) {
        self.context = context
    }

    // MARK: - Sleep

    func fetchSleepEntry(for date: Date) throws -> SleepEntry? {
        let descriptor = FetchDescriptor<SleepEntry>()
        let all = try context.fetch(descriptor)
        return all.first {
            Calendar.current.isDate($0.date, inSameDayAs: date)
        }
    }

    @discardableResult
    func createSleepEntry(date: Date, hoursSlept: Double, qualityRating: Int,
                          bedTime: Date?, wakeTime: Date?) -> SleepEntry {
        let entry = SleepEntry(date: date, hoursSlept: hoursSlept,
                               qualityRating: qualityRating)
        entry.bedTime  = bedTime
        entry.wakeTime = wakeTime
        context.insert(entry)
        try? context.save()
        return entry
    }

    func updateSleepEntry(_ entry: SleepEntry, hoursSlept: Double,
                          qualityRating: Int, bedTime: Date?, wakeTime: Date?) {
        entry.hoursSlept    = hoursSlept
        entry.qualityRating = qualityRating
        entry.bedTime       = bedTime
        entry.wakeTime      = wakeTime
        try? context.save()
    }

    func deleteSleepEntry(_ entry: SleepEntry) {
        context.delete(entry)
        try? context.save()
    }

    func sleepScore(for date: Date) throws -> Int {
        guard let entry = try fetchSleepEntry(for: date) else { return 50 }
        return min(100, Int((entry.hoursSlept / 8.0 * 60) +
                            (Double(entry.qualityRating) / 5.0 * 40)))
    }

    // MARK: - Energy

    func fetchEnergyEntry(for date: Date) throws -> EnergyEntry? {
        let descriptor = FetchDescriptor<EnergyEntry>()
        let all = try context.fetch(descriptor)
        return all.first {
            Calendar.current.isDate($0.date, inSameDayAs: date)
        }
    }

    @discardableResult
    func createEnergyEntry(date: Date, level: Int, note: String?) -> EnergyEntry {
        let entry = EnergyEntry(date: date, level: level)
        entry.note = note
        context.insert(entry)
        try? context.save()
        return entry
    }

    func updateEnergyEntry(_ entry: EnergyEntry, level: Int, note: String?) {
        entry.level = level
        entry.note  = note
        try? context.save()
    }

    func deleteEnergyEntry(_ entry: EnergyEntry) {
        context.delete(entry)
        try? context.save()
    }

    func energyScore(for date: Date) throws -> Int {
        guard let entry = try fetchEnergyEntry(for: date) else { return 50 }
        return entry.level * 10
    }
}
