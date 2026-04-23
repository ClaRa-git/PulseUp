import SwiftUI
import SwiftData

struct ContentView: View {
    @Environment(\.modelContext) private var modelContext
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
    @ViewBuilder
    private var mainTabView: some View {
        let workoutService = WorkoutService(context: modelContext)
        let sleepService   = SleepService(context: modelContext)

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

            WorkoutsView(
                viewModel: WorkoutViewModel(workoutService: workoutService)
            )
            .tabItem {
                Label("Sport", systemImage: "figure.run")
            }
            .tag(Tab.workout)

            SleepEnergyView(
                viewModel: SleepEnergyViewModel(sleepService: sleepService)
            )
            .tabItem {
                Label("Sommeil", systemImage: "moon.fill")
            }
            .tag(Tab.sleep)

            Text("Réglages — Sprint 7")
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
