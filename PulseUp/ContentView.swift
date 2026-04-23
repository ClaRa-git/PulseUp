import SwiftUI

struct ContentView: View {

    var body: some View {
        TabView {

            // Dashboard (placeholder)
            Text("Dashboard")
                .tabItem {
                    Label("Dashboard", systemImage: "chart.bar")
                }

            // Habits
            Text("Habits")
                .tabItem {
                    Label("Habits", systemImage: "checkmark.circle")
                }

            // Workouts
            Text("Workouts")
                .tabItem {
                    Label("Workouts", systemImage: "figure.run")
                }

            // Sleep
            Text("Sleep")
                .tabItem {
                    Label("Sleep", systemImage: "bed.double")
                }

            // Settings
            Text("Settings")
                .tabItem {
                    Label("Settings", systemImage: "gear")
                }
        }
    }
}
