import SwiftUI
import SwiftData

struct HabitDetailView: View {
    let habit: Habit
    let viewModel: HabitsViewModel

    @State private var showEditSheet = false
    @State private var streak: Int = 0
    @State private var totalCompletions: Int = 0
    @State private var completionRate30d: Double = 0
    @State private var last30Days: [(date: Date, completed: Bool)] = []
    @State private var recentLogs: [HabitLog] = []

    @Environment(\.modelContext) private var modelContext

    var body: some View {
        ScrollView {
            VStack(spacing: Spacing.lg) {
                headerCard
                statsRow
                calendarChart
                recentHistory
            }
            .padding(.bottom, Spacing.xl)
        }
        .background(Color.appBg)
        .navigationTitle(habit.name)
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Button {
                    showEditSheet = true
                } label: {
                    Image(systemName: "pencil")
                }
            }
        }
        .sheet(isPresented: $showEditSheet) {
            AddEditHabitView(viewModel: viewModel, habitToEdit: habit)
        }
        .onAppear {
            Task { @MainActor in
                loadData()
            }
        }
    }

    // MARK: - Chargement sans relations
    private func loadData() {
        let descriptor = FetchDescriptor<HabitLog>(
            sortBy: [SortDescriptor(\.completedAt, order: .reverse)]
        )
        let allLogs = (try? modelContext.fetch(descriptor)) ?? []

        let calendar = Calendar.current
        totalCompletions = allLogs.count

        // Streak
        streak = viewModel.currentStreak(for: habit)

        // 30 derniers jours
        last30Days = (0..<30).map { daysAgo in
            let date = calendar.date(byAdding: .day, value: -daysAgo, to: Date()) ?? Date()
            let dayStart = calendar.startOfDay(for: date)
            let completed = allLogs.contains {
                calendar.isDate($0.date, inSameDayAs: dayStart)
            }
            return (date: dayStart, completed: completed)
        }.reversed()

        // Taux 30j
        let completed30 = last30Days.filter { $0.completed }.count
        completionRate30d = Double(completed30) / 30.0

        // Logs récents
        recentLogs = Array(allLogs.prefix(10))
    }

    // MARK: - Header
    private var headerCard: some View {
        HStack(spacing: Spacing.md) {
            Image(systemName: habit.icon)
                .font(.system(size: 28, weight: .semibold))
                .foregroundStyle(Color(hex: habit.colorHex))
                .frame(width: 64, height: 64)
                .background(Color(hex: habit.colorHex).opacity(0.12),
                            in: RoundedRectangle(cornerRadius: Radius.lg))

            VStack(alignment: .leading, spacing: Spacing.xxs) {
                Text(habit.name)
                    .font(.titleLg)
                Text("Depuis le \(habit.createdAt.formatted(date: .abbreviated, time: .omitted))")
                    .font(.labelMd)
                    .foregroundStyle(.secondary)
            }
            Spacer()
        }
        .padding(Spacing.md)
        .background(Color.cardBg, in: RoundedRectangle(cornerRadius: Radius.lg))
        .padding(.horizontal, Spacing.md)
    }

    // MARK: - Stats
    private var statsRow: some View {
        HStack(spacing: Spacing.sm) {
            statCard(value: "\(streak)",
                     label: "Série actuelle",
                     icon: "flame.fill",
                     color: .orange)
            statCard(value: "\(totalCompletions)",
                     label: "Total",
                     icon: "checkmark.circle.fill",
                     color: Color(hex: habit.colorHex))
            statCard(value: "\(Int(completionRate30d * 100))%",
                     label: "30 jours",
                     icon: "calendar",
                     color: .brand)
        }
        .padding(.horizontal, Spacing.md)
    }

    private func statCard(value: String, label: String,
                          icon: String, color: Color) -> some View {
        VStack(spacing: Spacing.xs) {
            Image(systemName: icon)
                .foregroundStyle(color)
                .font(.titleMd)
            Text(value)
                .font(.titleLg)
            Text(label)
                .font(.labelSm)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity)
        .padding(Spacing.md)
        .background(Color.cardBg, in: RoundedRectangle(cornerRadius: Radius.lg))
    }

    // MARK: - Graphique 30j
    private var calendarChart: some View {
        VStack(alignment: .leading, spacing: Spacing.sm) {
            SectionHeader(title: "30 derniers jours")

            LazyVGrid(
                columns: Array(repeating: GridItem(.flexible(), spacing: 4), count: 10),
                spacing: 4
            ) {
                ForEach(last30Days, id: \.date) { day in
                    RoundedRectangle(cornerRadius: 4)
                        .fill(day.completed
                              ? Color(hex: habit.colorHex)
                              : Color(hex: habit.colorHex).opacity(0.12))
                        .frame(height: 28)
                }
            }
            .padding(Spacing.md)
            .background(Color.cardBg, in: RoundedRectangle(cornerRadius: Radius.lg))
            .padding(.horizontal, Spacing.md)
        }
    }

    // MARK: - Historique récent
    private var recentHistory: some View {
        VStack(spacing: Spacing.sm) {
            SectionHeader(title: "Historique récent")

            VStack(spacing: 0) {
                ForEach(recentLogs, id: \.id) { log in
                    HStack {
                        Image(systemName: "checkmark.circle.fill")
                            .foregroundStyle(Color(hex: habit.colorHex))
                        Text(log.completedAt.formatted(
                            date: .abbreviated, time: .shortened))
                            .font(.bodySm)
                            .foregroundStyle(.secondary)
                        Spacer()
                    }
                    .padding(Spacing.md)
                    Divider().padding(.leading, Spacing.xl)
                }
            }
            .background(Color.cardBg, in: RoundedRectangle(cornerRadius: Radius.lg))
            .padding(.horizontal, Spacing.md)
        }
    }
}
