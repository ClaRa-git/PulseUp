import Foundation
import SwiftData

// MARK: - SleepService
/// Logique métier sommeil & énergie : CRUD, score, agrégation.
final class SleepService {

    private let context: ModelContext

    init(context: ModelContext) {
        self.context = context
    }

    // MARK: - SleepEntry CRUD

    @discardableResult
    func createSleepEntry(
        date: Date = .now,
        hoursSlept: Double,
        qualityRating: Int,
        bedTime: Date? = nil,
        wakeTime: Date? = nil,
        source: String = "manual"
    ) -> SleepEntry {
        let entry = SleepEntry(date: date, hoursSlept: hoursSlept, qualityRating: qualityRating)
        entry.bedTime = bedTime
        entry.wakeTime = wakeTime
        entry.source = source
        context.insert(entry)
        save()
        return entry
    }

    func updateSleepEntry(
        _ entry: SleepEntry,
        hoursSlept: Double? = nil,
        qualityRating: Int? = nil,
        bedTime: Date? = nil,
        wakeTime: Date? = nil
    ) {
        if let hoursSlept { entry.hoursSlept = hoursSlept }
        if let qualityRating { entry.qualityRating = qualityRating }
        entry.bedTime = bedTime
        entry.wakeTime = wakeTime
        save()
    }

    func deleteSleepEntry(_ entry: SleepEntry) {
        context.delete(entry)
        save()
    }

    /// Entrée sommeil pour un jour donné (nil si non saisie).
    func fetchSleepEntry(for date: Date) throws -> SleepEntry? {
        let startOfDay = Calendar.current.startOfDay(for: date)
        let descriptor = FetchDescriptor<SleepEntry>(
            predicate: #Predicate { $0.date == startOfDay }
        )
        return try context.fetch(descriptor).first
    }

    func fetchAllSleepEntries() throws -> [SleepEntry] {
        let descriptor = FetchDescriptor<SleepEntry>(
            sortBy: [SortDescriptor(\.date, order: .reverse)]
        )
        return try context.fetch(descriptor)
    }

    // MARK: - EnergyEntry CRUD

    @discardableResult
    func createEnergyEntry(
        date: Date = .now,
        level: Int,
        note: String? = nil
    ) -> EnergyEntry {
        let entry = EnergyEntry(date: date, level: level)
        entry.note = note
        context.insert(entry)
        save()
        return entry
    }

    func updateEnergyEntry(
        _ entry: EnergyEntry,
        level: Int,
        note: String? = nil
    ) {
        entry.level = level
        entry.note = note
        save()
    }

    func deleteEnergyEntry(_ entry: EnergyEntry) {
        context.delete(entry)
        save()
    }

    /// Entrée énergie pour un jour donné (nil si non saisie).
    func fetchEnergyEntry(for date: Date) throws -> EnergyEntry? {
        let startOfDay = Calendar.current.startOfDay(for: date)
        let descriptor = FetchDescriptor<EnergyEntry>(
            predicate: #Predicate { $0.date == startOfDay }
        )
        return try context.fetch(descriptor).first
    }

    // MARK: - Scores

    /// Score sommeil pour une journée (0-100).
    /// Formule : (heures / 8.0 * 60) + (qualité / 5.0 * 40), neutre 50 si pas de données.
    func sleepScore(for date: Date) throws -> Int {
        guard let entry = try fetchSleepEntry(for: date) else { return 50 }
        let hoursPart = min(60, (entry.hoursSlept / 8.0) * 60)
        let qualityPart = (Double(entry.qualityRating) / 5.0) * 40
        return min(100, Int(hoursPart + qualityPart))
    }

    /// Score énergie pour une journée (0-100), neutre 50 si pas de données.
    func energyScore(for date: Date) throws -> Int {
        guard let entry = try fetchEnergyEntry(for: date) else { return 50 }
        return min(100, entry.level * 10)
    }

    // MARK: - Agrégation historique

    /// Moyenne des heures de sommeil sur une plage.
    func averageHoursSlept(from start: Date, to end: Date) throws -> Double {
        let startDay = Calendar.current.startOfDay(for: start)
        let endDay = Calendar.current.startOfDay(for: end)
        let descriptor = FetchDescriptor<SleepEntry>(
            predicate: #Predicate { $0.date >= startDay && $0.date <= endDay }
        )
        let entries = try context.fetch(descriptor)
        guard !entries.isEmpty else { return 0 }
        return entries.map(\.hoursSlept).reduce(0, +) / Double(entries.count)
    }

    /// Moyenne du niveau d'énergie sur une plage.
    func averageEnergyLevel(from start: Date, to end: Date) throws -> Double {
        let startDay = Calendar.current.startOfDay(for: start)
        let endDay = Calendar.current.startOfDay(for: end)
        let descriptor = FetchDescriptor<EnergyEntry>(
            predicate: #Predicate { $0.date >= startDay && $0.date <= endDay }
        )
        let entries = try context.fetch(descriptor)
        guard !entries.isEmpty else { return 0 }
        return Double(entries.map(\.level).reduce(0, +)) / Double(entries.count)
    }

    // MARK: - Private

    private func save() {
        do {
            try context.save()
        } catch {
            print("[SleepService] Save error: \(error)")
        }
    }
}