import SwiftUI
import SwiftData

@main
struct PulseUpApp: App {

    let container: ModelContainer
    let appEnvironment: AppEnvironment

    init() {
        do {
            container = try ModelContainer(for:
                UserProfile.self,
                Habit.self,
                HabitLog.self,
                WorkoutSession.self,
                SleepEntry.self,
                EnergyEntry.self,
                TaskEntry.self,
                DailyScore.self
            )
            appEnvironment = AppEnvironment(
                modelContext: container.mainContext
            )
        } catch {
            fatalError("Impossible de créer le ModelContainer: \(error)")
        }
    }

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environment(appEnvironment)
        }
        .modelContainer(container)
    }
}
