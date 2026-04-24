import SwiftUI
import SwiftData

@main
struct PulseUpApp: App {

    let container: ModelContainer
    let appEnvironment: AppEnvironment

    init() {
        do {
            let schema = Schema([
                UserProfile.self,
                Habit.self,
                HabitLog.self,
                WorkoutSession.self,
                SleepEntry.self,
                EnergyEntry.self,
                TaskEntry.self,
                DailyScore.self,
                Badge.self
            ])
            let config = ModelConfiguration(
                schema: schema,
                isStoredInMemoryOnly: false
            )
            container = try ModelContainer(
                for: schema,
                configurations: config
            )
            appEnvironment = AppEnvironment(
                modelContext: container.mainContext
            )
        } catch {
            fatalError("ModelContainer error: \(error)")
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
