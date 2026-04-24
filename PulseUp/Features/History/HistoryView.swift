
import SwiftUI
import SwiftData
import Charts

struct HistoryView: View {
    @Environment(\.modelContext) private var modelContext
    @Query(sort: \DailyScore.date, order: .reverse) private var scores: [DailyScore]
    @Query(sort: \WorkoutSession.startDate, order: .reverse) private var workouts: [WorkoutSession]
    @Query(sort: \SleepEntry.date, order: .reverse) private var sleepEntries: [SleepEntry]

    @State private var selectedPeriod: Period = .week

    enum Period: String, CaseIterable {
        case week  = "7j"
        case month = "30j"
        case all   = "Tout"
    }

    private var filteredScores: [DailyScore] {
        let cutoff = cutoffDate
        return scores.filter { $0.date >= cutoff }
    }

    private var cutoffDate: Date {
        let calendar = Calendar.current
        switch selectedPeriod {
        case .week:  return calendar.date(byAdding: .day, value: -7, to: Date()) ?? Date()
        case .month: return calendar.date(byAdding: .day, value: -30, to: Date()) ?? Date()
        case .all:   return Date.distantPast
        }
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: Spacing.lg) {

                    // Sélecteur période
                    periodPicker

                    // Score moyen
                    if !filteredScores.isEmpty {
                        averageScoreCard
                        scoreChartSection
                    }

                    // Résumé activités
                    workoutSummarySection

                    // Sommeil moyen
                    sleepSummarySection
                }
                .padding(.bottom, Spacing.xl)
            }
            .background(Color.appBg)
            .navigationTitle("Historique")
            .navigationBarTitleDisplayMode(.large)
        }
    }

    // MARK: - Sélecteur période
    private var periodPicker: some View {
        Picker("Période", selection: $selectedPeriod.animation()) {
            ForEach(Period.allCases, id: \.self) { period in
                Text(period.rawValue).tag(period)
            }
        }
        .pickerStyle(.segmented)
        .padding(.horizontal, Spacing.md)
        .padding(.top, Spacing.sm)
    }

    // MARK: - Score moyen
    private var averageScore: Int {
        guard !filteredScores.isEmpty else { return 0 }
        return filteredScores.reduce(0) { $0 + $1.globalScore } / filteredScores.count
    }

    private var averageScoreCard: some View {
        HStack(spacing: Spacing.lg) {
            ScoreRingView(score: averageScore, size: 90, lineWidth: 9)

            VStack(alignment: .leading, spacing: Spacing.xs) {
                Text("Score moyen")
                    .font(.titleMd)
                Text(scoreLabel(averageScore))
                    .font(.bodySm)
                    .foregroundStyle(Color.scoreColor(for: averageScore))
                Text("\(filteredScores.count) jour(s) enregistrés")
                    .font(.labelMd)
                    .foregroundStyle(.secondary)
            }
            Spacer()
        }
        .padding(Spacing.md)
        .background(Color.cardBg, in: RoundedRectangle(cornerRadius: Radius.lg))
        .padding(.horizontal, Spacing.md)
    }

    // MARK: - Graphique scores
    private var scoreChartSection: some View {
        VStack(spacing: Spacing.sm) {
            SectionHeader(title: "Évolution du score")

            Chart(filteredScores) { score in
                LineMark(
                    x: .value("Date", score.date, unit: .day),
                    y: .value("Score", score.globalScore)
                )
                .foregroundStyle(Color.brand)
                .lineStyle(StrokeStyle(lineWidth: 2.5))
                .interpolationMethod(.catmullRom)

                AreaMark(
                    x: .value("Date", score.date, unit: .day),
                    y: .value("Score", score.globalScore)
                )
                .foregroundStyle(
                    LinearGradient(
                        colors: [Color.brand.opacity(0.3), .clear],
                        startPoint: .top,
                        endPoint: .bottom
                    )
                )
                .interpolationMethod(.catmullRom)
            }
            .chartYScale(domain: 0...100)
            .chartXAxis {
                AxisMarks(values: .stride(by: .day, count: strideCount)) { _ in
                    AxisValueLabel(
                        format: .dateTime.day().month(.abbreviated),
                        centered: true
                    )
                    .font(.labelSm)
                }
            }
            .frame(height: 160)
            .padding(Spacing.md)
            .background(Color.cardBg, in: RoundedRectangle(cornerRadius: Radius.lg))
            .padding(.horizontal, Spacing.md)
        }
    }

    private var strideCount: Int {
        switch selectedPeriod {
        case .week:  return 1
        case .month: return 5
        case .all:   return 10
        }
    }

    // MARK: - Résumé workouts
    private var filteredWorkouts: [WorkoutSession] {
        workouts.filter { $0.startDate >= cutoffDate }
    }

    private var workoutSummarySection: some View {
        VStack(spacing: Spacing.sm) {
            SectionHeader(title: "Sport")

            HStack(spacing: Spacing.sm) {
                historyStat(
                    value: "\(filteredWorkouts.count)",
                    label: "Séances",
                    icon: "figure.run",
                    color: .workoutColor
                )
                historyStat(
                    value: formatDuration(
                        filteredWorkouts.reduce(0) { $0 + $1.durationMinutes }
                    ),
                    label: "Durée totale",
                    icon: "clock.fill",
                    color: .brand
                )
                historyStat(
                    value: filteredWorkouts.isEmpty ? "—" : "\(filteredWorkouts.reduce(0) { $0 + $1.intensityLevel } / filteredWorkouts.count)/5",
                    label: "Intensité moy.",
                    icon: "flame.fill",
                    color: .productivityColor
                )
            }
            .padding(.horizontal, Spacing.md)
        }
    }

    // MARK: - Résumé sommeil
    private var filteredSleep: [SleepEntry] {
        sleepEntries.filter { $0.date >= cutoffDate }
    }

    private var averageSleepHours: Double {
        guard !filteredSleep.isEmpty else { return 0 }
        return filteredSleep.reduce(0.0) { $0 + $1.hoursSlept } / Double(filteredSleep.count)
    }

    private var sleepSummarySection: some View {
        VStack(spacing: Spacing.sm) {
            SectionHeader(title: "Sommeil")

            HStack(spacing: Spacing.sm) {
                historyStat(
                    value: String(format: "%.1fh", averageSleepHours),
                    label: "Durée moy.",
                    icon: "moon.fill",
                    color: .sleepColor
                )
                historyStat(
                    value: filteredSleep.isEmpty ? "—" : "\(filteredSleep.reduce(0) { $0 + $1.qualityRating } / filteredSleep.count)/5",
                    label: "Qualité moy.",
                    icon: "star.fill",
                    color: .sleepColor
                )
                historyStat(
                    value: "\(filteredSleep.count)",
                    label: "Nuits saisies",
                    icon: "calendar",
                    color: .secondary
                )
            }
            .padding(.horizontal, Spacing.md)
        }
    }

    // MARK: - Composant stat
    private func historyStat(value: String, label: String,
                             icon: String, color: Color) -> some View {
        VStack(spacing: Spacing.xs) {
            Image(systemName: icon)
                .font(.system(size: 18))
                .foregroundStyle(color)
            Text(value)
                .font(.titleMd)
                .foregroundStyle(.primary)
                .lineLimit(1)
                .minimumScaleFactor(0.7)
            Text(label)
                .font(.labelSm)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity)
        .padding(Spacing.md)
        .background(Color.cardBg, in: RoundedRectangle(cornerRadius: Radius.lg))
    }

    // MARK: - Helpers
    private func formatDuration(_ minutes: Int) -> String {
        if minutes < 60 { return "\(minutes)m" }
        let h = minutes / 60
        let m = minutes % 60
        return m == 0 ? "\(h)h" : "\(h)h\(m)"
    }

    private func scoreLabel(_ score: Int) -> String {
        switch score {
        case 80...100: return "Excellent 🔥"
        case 60..<80:  return "Bon 💪"
        case 40..<60:  return "Correct 🙂"
        default:       return "À améliorer 📈"
        }
    }
}

#Preview {
    HistoryView()
        .modelContainer(for: [
            DailyScore.self, WorkoutSession.self, SleepEntry.self
        ], inMemory: true)
}
