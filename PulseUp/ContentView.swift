import SwiftUI
import SwiftData

struct ContentView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(AppEnvironment.self) private var appEnv
    @Query private var profiles: [UserProfile]

    @State private var showSplash = true
    @State private var showOnboarding = false
    @State private var selectedTab: Tab = .dashboard
    @State private var toastBadge: BadgeDefinition? = nil
    @State private var toastTimer: Timer? = nil

    enum Tab {
        case dashboard, habits, workout, sleep, tasks, history, badges, settings
    }

    var body: some View {
        Group {
            if showSplash {
                SplashView {
                    showOnboarding = profiles.isEmpty
                    showSplash = false
                    appEnv.setupOnLaunch(profile: profiles.first)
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
                .tabItem { Label("Dashboard", systemImage: "chart.bar.fill") }
                .tag(Tab.dashboard)

            HabitsView()
                .tabItem { Label("Habitudes", systemImage: "checkmark.circle.fill") }
                .tag(Tab.habits)

            WorkoutsView(viewModel: WorkoutViewModel(workoutService: workoutService))
                .tabItem { Label("Sport", systemImage: "figure.run") }
                .tag(Tab.workout)

            SleepEnergyView(viewModel: SleepEnergyViewModel(sleepService: sleepService))
                .tabItem { Label("Sommeil", systemImage: "moon.fill") }
                .tag(Tab.sleep)

            TasksView()
                .tabItem { Label("Tâches", systemImage: "checklist") }
                .tag(Tab.tasks)

            HistoryView()
                .tabItem { Label("Historique", systemImage: "chart.line.uptrend.xyaxis") }
                .tag(Tab.history)

            BadgesView()
                .tabItem { Label("Badges", systemImage: "trophy.fill") }
                .tag(Tab.badges)

            SettingsView()
                .tabItem { Label("Réglages", systemImage: "gearshape.fill") }
                .tag(Tab.settings)
        }
        .tint(Color.brand)
        // Toast badges
        .overlay(alignment: .top) {
            if let badge = toastBadge {
                BadgeUnlockToast(definition: badge)
                    .padding(.horizontal, Spacing.md)
                    .padding(.top, Spacing.sm)
                    .transition(.move(edge: .top).combined(with: .opacity))
                    .zIndex(999)
                    .onTapGesture {
                        withAnimation { toastBadge = nil }
                    }
            }
        }
        .animation(.spring(duration: 0.4), value: toastBadge?.identifier)
        // Évaluation badges au changement d'onglet
        .onChange(of: selectedTab) { _, newTab in
            if newTab == .badges {
                Task { @MainActor in
                    evaluateAndShowBadges()
                }
            }
        }
    }

    // MARK: - Badges
    @MainActor
    private func evaluateAndShowBadges() {
        let newBadges = appEnv.badgeService.evaluateAndUnlock()
        guard !newBadges.isEmpty else { return }
        showNextToast(badges: newBadges, index: 0)
    }

    @MainActor
    private func showNextToast(badges: [BadgeDefinition], index: Int) {
        guard index < badges.count else { return }
        withAnimation { toastBadge = badges[index] }

        toastTimer?.invalidate()
        toastTimer = Timer.scheduledTimer(
            withTimeInterval: 2.5,
            repeats: false
        ) { _ in
            DispatchQueue.main.async {
                withAnimation { self.toastBadge = nil }
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
                    self.showNextToast(badges: badges, index: index + 1)
                }
            }
        }
    }
}

#Preview {
    ContentView()
        .modelContainer(for: [
            UserProfile.self,
            Habit.self, HabitLog.self,
            WorkoutSession.self,
            SleepEntry.self, EnergyEntry.self,
            TaskEntry.self, DailyScore.self,
            Badge.self
        ], inMemory: true)
}
