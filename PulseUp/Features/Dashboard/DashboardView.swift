
import SwiftUI
import SwiftData

struct DashboardView: View {
    @Environment(\.modelContext) private var modelContext
    @State private var viewModel: DashboardViewModel?

    private var vm: DashboardViewModel {
        if let viewModel { return viewModel }
        let vm = DashboardViewModel(modelContext: modelContext)
        return vm
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: Spacing.lg) {
                    // MARK: Score principal
                    scoreHeaderSection

                    // MARK: Progression hebdomadaire
                    weeklySection

                    // MARK: KPI Cards
                    kpiSection

                    // MARK: Détail par catégorie
                    categoryDetailSection
                }
                .padding(.bottom, Spacing.xl)
            }
            .background(Color.appBg)
            .navigationTitle("PulseUp")
            #if os(iOS)
            .navigationBarTitleDisplayMode(.large)
            #endif
            .toolbar {
                #if os(iOS)
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        Task { await vm.loadDashboard() }
                    } label: {
                        Image(systemName: "arrow.clockwise")
                            .font(.bodyMd)
                    }
                }
                #else
                ToolbarItem {
                    Button {
                        Task { await vm.loadDashboard() }
                    } label: {
                        Image(systemName: "arrow.clockwise")
                            .font(.bodyMd)
                    }
                }
                #endif
            }
            .task {
                if viewModel == nil {
                    let newVM = DashboardViewModel(modelContext: modelContext)
                    viewModel = newVM
                }
                await vm.loadDashboard()
            }
            .onAppear {
                Task {
                    await vm.loadDashboard()
                }
            }
            .refreshable {
                await vm.loadDashboard()
            }
        }
    }

    // MARK: - Score principal
    private var scoreHeaderSection: some View {
        VStack(spacing: Spacing.sm) {
            HStack {
                VStack(alignment: .leading, spacing: Spacing.xxs) {
                    Text(greetingText)
                        .font(.titleMd)
                        .foregroundStyle(.secondary)
                    Text("Score du jour")
                        .font(.titleLg)
                        .foregroundStyle(.primary)
                }
                Spacer()

                NavigationLink(destination: DailyScoreDetailView(viewModel: vm)) {
                    ScoreRingView(score: vm.globalScore, size: 100, lineWidth: 10)
                }
            }
            .padding(.horizontal, Spacing.md)
            .padding(.top, Spacing.sm)
        }
    }

    // MARK: - Section semaine
    private var weeklySection: some View {
        VStack(spacing: Spacing.sm) {
            SectionHeader(title: "Cette semaine", subtitle: "Scores quotidiens")
            WeeklyBarChart(data: vm.weeklyScores)
                .padding(.horizontal, Spacing.md)
        }
        .padding(.vertical, Spacing.sm)
        .background(Color.cardBg, in: RoundedRectangle(cornerRadius: Radius.lg))
        .padding(.horizontal, Spacing.md)
    }

    // MARK: - KPI 2x2
    private var kpiSection: some View {
        VStack(spacing: Spacing.sm) {
            SectionHeader(title: "Aujourd'hui")

            LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: Spacing.sm) {
                KPICard(
                    title: "Habitudes",
                    value: "\(vm.habitsCompletedToday)/\(vm.habitsTotalToday)",
                    icon: "checkmark.circle.fill",
                    color: .habitColor,
                    subtitle: vm.habitsTotalToday > 0 ? "complétées" : "aucune",
                    progress: vm.habitsTotalToday > 0
                        ? Double(vm.habitsCompletedToday) / Double(vm.habitsTotalToday)
                        : 0
                )

                KPICard(
                    title: "Sport",
                    value: vm.hasWorkoutToday ? "\(vm.workoutDurationToday) min" : "—",
                    icon: "figure.run",
                    color: .workoutColor,
                    subtitle: vm.hasWorkoutToday ? "1 séance" : "pas encore"
                )

                KPICard(
                    title: "Sommeil",
                    value: vm.sleepHoursToday > 0 ? String(format: "%.1fh", vm.sleepHoursToday) : "—",
                    icon: "moon.fill",
                    color: .sleepColor,
                    subtitle: vm.sleepQualityToday > 0 ? "Qualité \(vm.sleepQualityToday)/5" : "non saisi",
                    progress: vm.sleepHoursToday > 0 ? min(vm.sleepHoursToday / 8.0, 1.0) : 0
                )

                KPICard(
                    title: "Énergie",
                    value: vm.energyLevelToday > 0 ? "\(vm.energyLevelToday)/10" : "—",
                    icon: "bolt.fill",
                    color: .energyColor,
                    progress: vm.energyLevelToday > 0 ? Double(vm.energyLevelToday) / 10.0 : 0
                )
            }
            .padding(.horizontal, Spacing.md)
        }
    }

    // MARK: - Détail catégories
    private var categoryDetailSection: some View {
        VStack(spacing: Spacing.sm) {
            SectionHeader(title: "Détail par catégorie")

            VStack(spacing: Spacing.md) {
                ProgressBarView(label: "Habitudes", value: vm.habitScore,
                                color: .habitColor, icon: "checkmark.circle.fill")
                ProgressBarView(label: "Sport", value: vm.workoutScore,
                                color: .workoutColor, icon: "figure.run")
                ProgressBarView(label: "Sommeil", value: vm.sleepScore,
                                color: .sleepColor, icon: "moon.fill")
                ProgressBarView(label: "Productivité", value: vm.productivityScore,
                                color: .productivityColor, icon: "brain")
                ProgressBarView(label: "Énergie", value: vm.energyScore,
                                color: .energyColor, icon: "bolt.fill")
            }
            .padding(Spacing.md)
            .background(Color.cardBg, in: RoundedRectangle(cornerRadius: Radius.lg))
            .padding(.horizontal, Spacing.md)
        }
    }

    // MARK: - Salutation selon l'heure
    private var greetingText: String {
        let hour = Calendar.current.component(.hour, from: Date())
        switch hour {
        case 5..<12:  return "Bonjour 👋"
        case 12..<18: return "Bon après-midi 👋"
        case 18..<22: return "Bonsoir 👋"
        default:      return "Bonne nuit 🌙"
        }
    }
}

#Preview {
    DashboardView()
        .modelContainer(for: [Habit.self, WorkoutSession.self, SleepEntry.self,
                               EnergyEntry.self, TaskEntry.self, DailyScore.self],
                        inMemory: true)
}
