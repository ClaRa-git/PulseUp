import SwiftUI

struct WorkoutsView: View {
    var viewModel: WorkoutViewModel
    @State private var showAddWorkout = false
    @State private var sessionToEdit: WorkoutSession? = nil

    private let activities: [(id: String, label: String, icon: String)] = [
        ("running",  "Course",      "figure.run"),
        ("strength", "Musculation", "dumbbell.fill"),
        ("cycling",  "Vélo",        "bicycle"),
        ("walking",  "Marche",      "figure.walk"),
        ("mobility", "Mobilité",    "figure.flexibility"),
        ("hiit",     "HIIT",        "flame.fill"),
        ("yoga",     "Yoga",        "figure.mind.and.body"),
        ("other",    "Autre",       "sportscourt.fill")
    ]

    private func activityIcon(_ type: String) -> String {
        activities.first { $0.id == type }?.icon ?? "figure.run"
    }

    private func activityLabel(_ type: String) -> String {
        activities.first { $0.id == type }?.label ?? type
    }

    private func intensityEmoji(_ level: Int) -> String {
        switch level {
        case 1: return "🚶"
        case 2: return "🏃"
        case 3: return "💪"
        case 4: return "🔥"
        default: return "⚡️"
        }
    }

    private func formatDuration(_ minutes: Int) -> String {
        if minutes < 60 { return "\(minutes) min" }
        let h = minutes / 60
        let m = minutes % 60
        return m == 0 ? "\(h)h" : "\(h)h\(m)"
    }

    var body: some View {
        NavigationStack {
            Group {
                if viewModel.isLoading {
                    ProgressView("Chargement…")
                        .frame(maxWidth: .infinity, maxHeight: .infinity)
                } else if viewModel.sessions.isEmpty {
                    emptyStateView
                } else {
                    sessionListView
                }
            }
            .navigationTitle("Sport")
            .navigationBarTitleDisplayMode(.large)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        showAddWorkout = true
                    } label: {
                        Image(systemName: "plus.circle.fill")
                            .font(.titleMd)
                            .foregroundStyle(Color.workoutColor)
                    }
                }
            }
            .sheet(isPresented: $showAddWorkout, onDismiss: {
                viewModel.loadSessions()
            }) {
                AddEditWorkoutView(viewModel: viewModel)
            }
            .sheet(item: $sessionToEdit, onDismiss: {
                viewModel.loadSessions()
            }) { session in
                AddEditWorkoutView(viewModel: viewModel, sessionToEdit: session)
            }
            .onAppear {
                viewModel.loadSessions()
            }
        }
    }

    // MARK: - Liste
    private var sessionListView: some View {
        ScrollView {
            VStack(spacing: Spacing.lg) {

                // Stats rapides
                statsHeader

                // Séances du jour
                if !viewModel.todaySessions.isEmpty {
                    sessionSection(title: "Aujourd'hui",
                                   sessions: viewModel.todaySessions)
                }

                // Historique
                let past = viewModel.sessions.filter {
                    !Calendar.current.isDateInToday($0.startDate)
                }
                if !past.isEmpty {
                    sessionSection(title: "Historique", sessions: past)
                }
            }
            .padding(.bottom, Spacing.xl)
        }
        .background(Color.appBg)
    }

    // MARK: - Stats
    private var statsHeader: some View {
        HStack(spacing: Spacing.sm) {
            statMini(
                value: "\(viewModel.todaySessions.count)",
                label: "Aujourd'hui",
                icon: "figure.run",
                color: .workoutColor
            )
            statMini(
                value: formatDuration(
                    viewModel.todaySessions.reduce(0) { $0 + $1.durationMinutes }
                ),
                label: "Durée totale",
                icon: "clock.fill",
                color: .brand
            )
            statMini(
                value: "\(viewModel.sessions.filter { isThisWeek($0.startDate) }.count)",
                label: "Cette semaine",
                icon: "calendar",
                color: .productivityColor
            )
        }
        .padding(.horizontal, Spacing.md)
        .padding(.top, Spacing.sm)
    }

    private func statMini(value: String, label: String,
                          icon: String, color: Color) -> some View {
        VStack(spacing: Spacing.xs) {
            Image(systemName: icon)
                .font(.system(size: 18))
                .foregroundStyle(color)
            Text(value)
                .font(.titleMd)
                .foregroundStyle(.primary)
            Text(label)
                .font(.labelSm)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity)
        .padding(Spacing.md)
        .background(Color.cardBg, in: RoundedRectangle(cornerRadius: Radius.lg))
    }

    // MARK: - Section
    private func sessionSection(title: String,
                                sessions: [WorkoutSession]) -> some View {
        VStack(spacing: Spacing.sm) {
            SectionHeader(title: title)

            VStack(spacing: 0) {
                ForEach(sessions) { session in
                    workoutRow(session)
                    if session.id != sessions.last?.id {
                        Divider().padding(.leading, 60)
                    }
                }
            }
            .background(Color.cardBg, in: RoundedRectangle(cornerRadius: Radius.lg))
            .padding(.horizontal, Spacing.md)
        }
    }

    // MARK: - Ligne séance
    private func workoutRow(_ session: WorkoutSession) -> some View {
        HStack(spacing: Spacing.md) {
            Image(systemName: activityIcon(session.activityType))
                .font(.system(size: 18, weight: .semibold))
                .foregroundStyle(Color.workoutColor)
                .frame(width: 42, height: 42)
                .background(Color.workoutColor.opacity(0.12),
                            in: RoundedRectangle(cornerRadius: Radius.sm))

            VStack(alignment: .leading, spacing: 2) {
                Text(activityLabel(session.activityType))
                    .font(.bodyMd)
                HStack(spacing: Spacing.xs) {
                    Label(formatDuration(session.durationMinutes),
                          systemImage: "clock")
                        .font(.labelMd)
                        .foregroundStyle(.secondary)
                    Text("·")
                        .foregroundStyle(.secondary)
                    Text("\(intensityEmoji(session.intensityLevel)) Intensité \(session.intensityLevel)/5")
                        .font(.labelMd)
                        .foregroundStyle(.secondary)
                }
            }

            Spacer()

            VStack(alignment: .trailing, spacing: 2) {
                Text(session.startDate.formatted(date: .abbreviated, time: .omitted))
                    .font(.labelSm)
                    .foregroundStyle(.secondary)
                if let cal = session.estimatedCalories {
                    Text("\(cal) kcal")
                        .font(.labelSm)
                        .foregroundStyle(.orange)
                }
            }
        }
        .padding(Spacing.md)
        .contentShape(Rectangle())
        .contextMenu {
            Button { sessionToEdit = session } label: {
                Label("Modifier", systemImage: "pencil")
            }
            Button(role: .destructive) {
                viewModel.deleteSession(session)
            } label: {
                Label("Supprimer", systemImage: "trash")
            }
        }
    }

    // MARK: - Empty state
    private var emptyStateView: some View {
        VStack(spacing: Spacing.lg) {
            Image(systemName: "figure.run.circle")
                .font(.system(size: 64))
                .foregroundStyle(Color.workoutColor.opacity(0.5))
            Text("Aucune séance")
                .font(.titleLg)
            Text("Enregistre ta première séance\npour suivre ta progression.")
                .font(.bodySm)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
            PrimaryButton(
                label: "Ajouter une séance",
                icon: "plus",
                color: .workoutColor
            ) {
                showAddWorkout = true
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Color.appBg)
    }

    private func isThisWeek(_ date: Date) -> Bool {
        Calendar.current.isDate(date, equalTo: Date(), toGranularity: .weekOfYear)
    }
}
