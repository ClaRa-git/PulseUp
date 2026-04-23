
import Foundation
import SwiftData
 

// MARK: - SleepEnergyViewModel
@Observable
final class SleepEnergyViewModel {
 
    var sleepEntry: SleepEntry?    = nil
    var energyEntry: EnergyEntry?  = nil
    var isLoading: Bool            = false
    var errorMessage: String?      = nil
    var selectedDate: Date         = .now
 
    private let sleepService: SleepService
 
    init(sleepService: SleepService) {
        self.sleepService = sleepService
    }
 
    // MARK: Intents
 
    func loadEntries() {
        isLoading = true
        do {
            sleepEntry  = try sleepService.fetchSleepEntry(for: selectedDate)
            energyEntry = try sleepService.fetchEnergyEntry(for: selectedDate)
        } catch {
            errorMessage = "Impossible de charger les données."
        }
        isLoading = false
    }
 
    // MARK: Sommeil
 
    func saveSleepEntry(
        hoursSlept: Double,
        qualityRating: Int,
        bedTime: Date?,
        wakeTime: Date?
    ) {
        if let existing = sleepEntry {
            sleepService.updateSleepEntry(
                existing,
                hoursSlept: hoursSlept,
                qualityRating: qualityRating,
                bedTime: bedTime,
                wakeTime: wakeTime
            )
        } else {
            sleepService.createSleepEntry(
                date: selectedDate,
                hoursSlept: hoursSlept,
                qualityRating: qualityRating,
                bedTime: bedTime,
                wakeTime: wakeTime
            )
        }
        loadEntries()
    }
 
    func deleteSleepEntry() {
        guard let entry = sleepEntry else { return }
        sleepService.deleteSleepEntry(entry)
        sleepEntry = nil
    }
 
    // MARK: Énergie
 
    func saveEnergyEntry(level: Int, note: String?) {
        if let existing = energyEntry {
            sleepService.updateEnergyEntry(existing, level: level, note: note)
        } else {
            sleepService.createEnergyEntry(date: selectedDate, level: level, note: note)
        }
        loadEntries()
    }
 
    func deleteEnergyEntry() {
        guard let entry = energyEntry else { return }
        sleepService.deleteEnergyEntry(entry)
        energyEntry = nil
    }
 
    // MARK: Scores (pour le dashboard)
 
    func sleepScore(for date: Date) -> Int {
        (try? sleepService.sleepScore(for: date)) ?? 50
    }
 
    func energyScore(for date: Date) -> Int {
        (try? sleepService.energyScore(for: date)) ?? 50
    }
}
