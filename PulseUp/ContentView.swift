import SwiftUI
import SwiftData

struct ContentView: View {
    @Query private var profiles: [UserProfile]

    @State private var showSplash = true
    @State private var showOnboarding = false
    @State private var selectedTab: Tab = .dashboard

    enum Tab {
        case dashboard, habits, workout, sleep, settings
    }

    var body: some View {
        Group {
            if showSplash {
                SplashView {
                    // Après le splash : onboarding si pas de profil, sinon app
                    showOnboarding = profiles.isEmpty
                    showSplash = false
                }
            } else if showOnboarding {
                OnboardingView {
                    withAnimation(.spring(duration: 0.4)) {
                        showOnboarding = false
                    }
                }
                .transition(.move(edge: .trailing).combined(with: .opacity))
            } else {
                mainTabView
                    .transition(.opacity)
            }
        }
        .animation(.easeInOut(duration: 0.3), value: showSplash)
        .animation(.easeInOut(duration: 0.3), value: showOnboarding)
    }

    // MARK: - Tab principale
    private var mainTabView: some View {
        TabView(selection: $selectedTab) {

            DashboardView()
                .tabItem {
                    Label("Dashboard", systemImage: "chart.bar.fill")
                }
                .tag(Tab.dashboard)

            HabitsView()
                .tabItem {
                    Label("Habitudes", systemImage: "checkmark.circle.fill")
                }
                .tag(Tab.habits)

            // Placeholder — Sprint 3
            Text("Sport")
                .tabItem {
                    Label("Sport", systemImage: "figure.run")
                }
                .tag(Tab.workout)

            // Placeholder — Sprint 3
            Text("Sommeil")
                .tabItem {
                    Label("Sommeil", systemImage: "moon.fill")
                }
                .tag(Tab.sleep)

            // Placeholder — Sprint 7
            Text("Réglages")
                .tabItem {
                    Label("Réglages", systemImage: "gearshape.fill")
                }
                .tag(Tab.settings)
        }
        .tint(Color.brand)
    }
}

#Preview {
    ContentView()
        .modelContainer(for: [
            UserProfile.self,
            Habit.self, HabitLog.self,
            WorkoutSession.self,
            SleepEntry.self, EnergyEntry.self,
            TaskEntry.self, DailyScore.self
        ], inMemory: true)
}
