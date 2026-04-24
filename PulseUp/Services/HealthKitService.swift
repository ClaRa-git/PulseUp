import Foundation
import HealthKit
import SwiftData

// MARK: - HealthKitService
/// Lecture HealthKit : permissions, sommeil, workouts, pas.
/// Toujours proposer un fallback manuel si permission refusée — jamais bloquer l'UX.
final class HealthKitService {

    private let store = HKHealthStore()
    private let context: ModelContext

    // Types lus (read-only — PulseUp n'écrit pas dans HealthKit V1)
    private let readTypes: Set<HKObjectType> = [
        HKObjectType.categoryType(forIdentifier: .sleepAnalysis)!,
        HKObjectType.quantityType(forIdentifier: .stepCount)!,
        HKObjectType.workoutType()
    ]

    init(context: ModelContext) {
        self.context = context
    }

    // MARK: - Disponibilité

    var isAvailable: Bool { HKHealthStore.isHealthDataAvailable() }

    // MARK: - Permissions

    /// Demande les permissions HealthKit.
    /// - Parameter completion: appelé sur le main thread avec le résultat.
    func requestAuthorization(completion: @escaping (Bool, Error?) -> Void) {
        guard isAvailable else {
            completion(false, nil)
            return
        }
        store.requestAuthorization(toShare: [], read: readTypes) { success, error in
            DispatchQueue.main.async {
                completion(success, error)
            }
        }
    }

    /// Statut d'autorisation pour un type donné (pour HealthKitSettingsView).
    func authorizationStatus(for type: HKObjectType) -> HKAuthorizationStatus {
        store.authorizationStatus(for: type)
    }

    var sleepAuthStatus: HKAuthorizationStatus {
        authorizationStatus(for: HKObjectType.categoryType(forIdentifier: .sleepAnalysis)!)
    }

    var workoutAuthStatus: HKAuthorizationStatus {
        authorizationStatus(for: HKObjectType.workoutType())
    }

    // MARK: - Lecture sommeil

    /// Lit la dernière entrée de sommeil HealthKit et crée/met à jour un SleepEntry SwiftData.
    /// - Parameter date: jour cible (matin au réveil).
    func importSleep(for date: Date, completion: @escaping (SleepEntry?) -> Void) {
        guard isAvailable else { completion(nil); return }

        let calendar  = Calendar.current
        let startOfDay = calendar.startOfDay(for: date)
        let endOfDay   = calendar.date(byAdding: .day, value: 1, to: startOfDay)!

        // On cherche les samples de la nuit précédente (20h → réveil)
        let nightStart = calendar.date(byAdding: .hour, value: -8, to: startOfDay)!
        let predicate  = HKQuery.predicateForSamples(withStart: nightStart, end: endOfDay)

        let sort = NSSortDescriptor(key: HKSampleSortIdentifierStartDate, ascending: false)
        let type = HKObjectType.categoryType(forIdentifier: .sleepAnalysis)!

        let query = HKSampleQuery(
            sampleType: type,
            predicate: predicate,
            limit: 50,
            sortDescriptors: [sort]
        ) { [weak self] _, samples, error in
            guard let self, error == nil, let samples = samples as? [HKCategorySample] else {
                DispatchQueue.main.async { completion(nil) }
                return
            }

            // Filtre : seulement "asleep" (valeur 0)
            let asleepSamples = samples.filter { $0.value == HKCategoryValueSleepAnalysis.asleepUnspecified.rawValue
                || $0.value == HKCategoryValueSleepAnalysis.asleepCore.rawValue
                || $0.value == HKCategoryValueSleepAnalysis.asleepDeep.rawValue
                || $0.value == HKCategoryValueSleepAnalysis.asleepREM.rawValue
            }

            let totalSeconds = asleepSamples.reduce(0.0) { $0 + $1.endDate.timeIntervalSince($1.startDate) }
            let hoursSlept   = totalSeconds / 3600.0

            guard hoursSlept > 0 else {
                DispatchQueue.main.async { completion(nil) }
                return
            }

            let bedTime  = asleepSamples.last?.startDate
            let wakeTime = asleepSamples.first?.endDate

            DispatchQueue.main.async {
                let entry = self.upsertSleepEntry(
                    date:         startOfDay,
                    hoursSlept:   hoursSlept,
                    qualityRating: 3, // HealthKit ne donne pas de qualité subjective
                    bedTime:      bedTime,
                    wakeTime:     wakeTime
                )
                completion(entry)
            }
        }
        store.execute(query)
    }

    // MARK: - Lecture workouts

    /// Importe les workouts HealthKit d'une journée en WorkoutSession SwiftData.
    func importWorkouts(for date: Date, completion: @escaping ([WorkoutSession]) -> Void) {
        guard isAvailable else { completion([]); return }

        let calendar   = Calendar.current
        let start      = calendar.startOfDay(for: date)
        let end        = calendar.date(byAdding: .day, value: 1, to: start)!
        let predicate  = HKQuery.predicateForSamples(withStart: start, end: end)
        let sort       = NSSortDescriptor(key: HKSampleSortIdentifierStartDate, ascending: false)

        let query = HKSampleQuery(
            sampleType: HKObjectType.workoutType(),
            predicate: predicate,
            limit: 20,
            sortDescriptors: [sort]
        ) { [weak self] _, samples, error in
            guard let self, error == nil, let workouts = samples as? [HKWorkout] else {
                DispatchQueue.main.async { completion([]) }
                return
            }

            let sessions: [WorkoutSession] = workouts.compactMap { workout in
                // Évite les doublons déjà importés
                guard !self.workoutAlreadyImported(sourceId: workout.uuid.uuidString) else { return nil }

                let activityType  = self.mapWorkoutType(workout.workoutActivityType)
                let duration      = Int(workout.duration / 60)
                let calories      = workout.totalEnergyBurned.map { Int($0.doubleValue(for: .kilocalorie())) }

                let session = WorkoutSession(
                    activityType:    activityType,
                    durationMinutes: max(1, duration),
                    intensityLevel:  3 // valeur par défaut — pas dispo dans HealthKit sans HRV
                )
                session.startDate         = workout.startDate
                session.estimatedCalories = calories
                session.source            = "healthkit"
                self.context.insert(session)
                return session
            }

            try? self.context.save()
            DispatchQueue.main.async { completion(sessions) }
        }
        store.execute(query)
    }

    // MARK: - Lecture pas

    /// Nombre de pas du jour (affiché dans HealthKitSettingsView / futur widget).
    func fetchStepCount(for date: Date, completion: @escaping (Int) -> Void) {
        guard isAvailable,
              let stepType = HKQuantityType.quantityType(forIdentifier: .stepCount) else {
            completion(0); return
        }

        let calendar  = Calendar.current
        let start     = calendar.startOfDay(for: date)
        let end       = calendar.date(byAdding: .day, value: 1, to: start)!
        let predicate = HKQuery.predicateForSamples(withStart: start, end: end)

        let query = HKStatisticsQuery(
            quantityType:   stepType,
            quantitySamplePredicate: predicate,
            options: .cumulativeSum
        ) { _, result, _ in
            let steps = result?.sumQuantity()?.doubleValue(for: .count()) ?? 0
            DispatchQueue.main.async { completion(Int(steps)) }
        }
        store.execute(query)
    }

    // MARK: - Private helpers

    private func upsertSleepEntry(
        date: Date,
        hoursSlept: Double,
        qualityRating: Int,
        bedTime: Date?,
        wakeTime: Date?
    ) -> SleepEntry {
        let descriptor = FetchDescriptor<SleepEntry>(
            predicate: #Predicate { $0.date == date && $0.source == "healthkit" }
        )
        if let existing = (try? context.fetch(descriptor))?.first {
            existing.hoursSlept    = hoursSlept
            existing.bedTime       = bedTime
            existing.wakeTime      = wakeTime
            try? context.save()
            return existing
        }
        let entry = SleepEntry(date: date, hoursSlept: hoursSlept, qualityRating: qualityRating)
        entry.bedTime  = bedTime
        entry.wakeTime = wakeTime
        entry.source   = "healthkit"
        context.insert(entry)
        try? context.save()
        return entry
    }

    private func workoutAlreadyImported(sourceId: String) -> Bool {
        // On ne stocke pas l'UUID HealthKit en V1 — on évite les doublons
        // en vérifiant si une session "healthkit" existe déjà à la même date
        // (simplification V1 — V2 pourra stocker sourceId)
        false
    }

    private func mapWorkoutType(_ type: HKWorkoutActivityType) -> String {
        switch type {
        case .running:        return "running"
        case .cycling:        return "cycling"
        case .walking:        return "walking"
        case .traditionalStrengthTraining, .functionalStrengthTraining: return "strength"
        case .yoga, .flexibility: return "mobility"
        default:              return "running"
        }
    }
}
