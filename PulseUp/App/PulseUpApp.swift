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
                .task {
                    // Fetch du profil utilisateur puis setup notifications
                    let descriptor = FetchDescriptor<UserProfile>()
                    let profile = try? container.mainContext.fetch(descriptor).first
                    appEnvironment.setupOnLaunch(profile: profile)
                }
        }
        .modelContainer(container)
    }
}
