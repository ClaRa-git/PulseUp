import SwiftUI
import SwiftData

struct AddEditWorkoutView: View {
    @Environment(\.dismiss) private var dismiss
    var viewModel: WorkoutViewModel
    var sessionToEdit: WorkoutSession? = nil

    // Champs formulaire
    @State private var activityType: String = "running"
    @State private var durationHours: Int = 0
    @State private var durationMinutes: Int = 30
    @State private var selectedIntensity: Int = 3
    @State private var estimatedCalories: String = ""
    @State private var note: String = ""
    @State private var sessionDate: Date = Date()

    private var isEditing: Bool { sessionToEdit != nil }
    private var totalMinutes: Int { durationHours * 60 + durationMinutes }
    private var isValid: Bool { totalMinutes > 0 }

    // Activités disponibles (en attendant enum Dev A)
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

    // Intensités disponibles
    private let intensities: [(value: Int, label: String, emoji: String)] = [
        (1, "Léger",    "🚶"),
        (2, "Modéré",   "🏃"),
        (3, "Intense",  "💪"),
        (4, "Très dur", "🔥"),
        (5, "Maximum",  "⚡️")
    ]

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: Spacing.lg) {

                    // Type d'activité
                    activitySection

                    // Durée
                    durationSection

                    // Intensité
                    intensitySection

                    // Date
                    dateSection

                    // Optionnels
                    optionalSection

                    // Bouton
                    PrimaryButton(
                        label: isEditing ? "Enregistrer" : "Ajouter la séance",
                        icon: "checkmark",
                        color: .workoutColor
                    ) {
                        save()
                        dismiss()
                    }
                    .disabled(!isValid)
                    .opacity(isValid ? 1 : 0.5)
                    
                }
                .padding(.bottom, Spacing.xl)
            }
            .background(Color.appBg)
            .navigationTitle(isEditing ? "Modifier" : "Nouvelle séance")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button("Annuler") { dismiss() }
                        .foregroundStyle(.secondary)
                }
            }
            .onAppear { prefillIfEditing() }
        }
    }

    // MARK: - Type activité
    private var activitySection: some View {
        VStack(alignment: .leading, spacing: Spacing.xs) {
            SectionHeader(title: "Type d'activité")

            LazyVGrid(
                columns: Array(repeating: GridItem(.flexible()), count: 4),
                spacing: Spacing.sm
            ) {
                ForEach(activities, id: \.id) { activity in
                    Button {
                        withAnimation(.spring(duration: 0.2)) {
                            activityType = activity.id
                        }
                    } label: {
                        VStack(spacing: Spacing.xs) {
                            Image(systemName: activity.icon)
                                .font(.system(size: 20))
                                .foregroundStyle(
                                    activityType == activity.id
                                        ? Color.workoutColor
                                        : .secondary
                                )
                            Text(activity.label)
                                .font(.labelSm)
                                .foregroundStyle(
                                    activityType == activity.id
                                        ? .primary
                                        : .secondary
                                )
                                .lineLimit(1)
                                .minimumScaleFactor(0.7)
                        }
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, Spacing.sm)
                        .background(
                            activityType == activity.id
                                ? Color.workoutColor.opacity(0.12)
                                : Color.cardBg,
                            in: RoundedRectangle(cornerRadius: Radius.md)
                        )
                        .overlay(
                            RoundedRectangle(cornerRadius: Radius.md)
                                .stroke(
                                    activityType == activity.id
                                        ? Color.workoutColor
                                        : Color.clear,
                                    lineWidth: 1.5
                                )
                        )
                    }
                    .buttonStyle(.plain)
                }
            }
            .padding(.horizontal, Spacing.md)
        }
    }

    // MARK: - Durée
    private var durationSection: some View {
        VStack(alignment: .leading, spacing: Spacing.xs) {
            SectionHeader(
                title: "Durée",
                subtitle: totalMinutes > 0 ? formatDuration(totalMinutes) : "—"
            )

            HStack(spacing: Spacing.lg) {
                VStack(spacing: Spacing.xxs) {
                    Text("Heures")
                        .font(.labelMd)
                        .foregroundStyle(.secondary)
                    Picker("Heures", selection: $durationHours) {
                        ForEach(0..<6) { h in
                            Text("\(h)h").tag(h)
                        }
                    }
                    .pickerStyle(.wheel)
                    .frame(maxWidth: .infinity, maxHeight: 100)
                }

                Text(":")
                    .font(.titleLg)
                    .foregroundStyle(.secondary)

                VStack(spacing: Spacing.xxs) {
                    Text("Minutes")
                        .font(.labelMd)
                        .foregroundStyle(.secondary)
                    Picker("Minutes", selection: $durationMinutes) {
                        ForEach([0, 5, 10, 15, 20, 25, 30,
                                 35, 40, 45, 50, 55], id: \.self) { m in
                            Text("\(m) min").tag(m)
                        }
                    }
                    .pickerStyle(.wheel)
                    .frame(maxWidth: .infinity, maxHeight: 100)
                }
            }
            .padding(Spacing.md)
            .background(Color.cardBg, in: RoundedRectangle(cornerRadius: Radius.lg))
            .padding(.horizontal, Spacing.md)
        }
    }

    // MARK: - Intensité
    private var intensitySection: some View {
        VStack(alignment: .leading, spacing: Spacing.xs) {
            SectionHeader(title: "Intensité")

            HStack(spacing: Spacing.xs) {
                ForEach(intensities, id: \.value) { item in
                    Button {
                        withAnimation(.spring(duration: 0.2)) {
                            selectedIntensity = item.value
                        }
                    } label: {
                        VStack(spacing: 4) {
                            Text(item.emoji)
                                .font(.system(size: 20))
                            Text(item.label)
                                .font(.labelSm)
                                .foregroundStyle(
                                    selectedIntensity == item.value
                                        ? .primary : .secondary
                                )
                                .lineLimit(1)
                                .minimumScaleFactor(0.6)
                        }
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, Spacing.sm)
                        .background(
                            selectedIntensity == item.value
                                ? Color.workoutColor.opacity(0.12)
                                : Color.cardBg,
                            in: RoundedRectangle(cornerRadius: Radius.md)
                        )
                        .overlay(
                            RoundedRectangle(cornerRadius: Radius.md)
                                .stroke(
                                    selectedIntensity == item.value
                                        ? Color.workoutColor
                                        : Color.clear,
                                    lineWidth: 1.5
                                )
                        )
                    }
                    .buttonStyle(.plain)
                }
            }
            .padding(.horizontal, Spacing.md)
        }
    }

    // MARK: - Date
    private var dateSection: some View {
        VStack(alignment: .leading, spacing: Spacing.xs) {
            SectionHeader(title: "Date et heure")
            DatePicker(
                "Date",
                selection: $sessionDate,
                in: ...Date(),
                displayedComponents: [.date, .hourAndMinute]
            )
            .datePickerStyle(.compact)
            .padding(Spacing.md)
            .background(Color.cardBg, in: RoundedRectangle(cornerRadius: Radius.lg))
            .padding(.horizontal, Spacing.md)
        }
    }

    // MARK: - Optionnels
    private var optionalSection: some View {
        VStack(alignment: .leading, spacing: Spacing.xs) {
            SectionHeader(title: "Optionnel")

            VStack(spacing: 0) {
                HStack {
                    Image(systemName: "flame.fill")
                        .foregroundStyle(.orange)
                        .frame(width: 24)
                    TextField("Calories estimées", text: $estimatedCalories)
                        .keyboardType(.numberPad)
                        .font(.bodyMd)
                    Text("kcal")
                        .font(.bodySm)
                        .foregroundStyle(.secondary)
                }
                .padding(Spacing.md)

                Divider().padding(.leading, Spacing.xl)

                HStack(alignment: .top) {
                    Image(systemName: "note.text")
                        .foregroundStyle(.secondary)
                        .frame(width: 24)
                        .padding(.top, 2)
                    TextField("Ajouter une note…", text: $note, axis: .vertical)
                        .font(.bodyMd)
                        .lineLimit(3, reservesSpace: true)
                }
                .padding(Spacing.md)
            }
            .background(Color.cardBg, in: RoundedRectangle(cornerRadius: Radius.lg))
            .padding(.horizontal, Spacing.md)
        }
    }

    // MARK: - Save
    private func save() {
        let calories = Int(estimatedCalories)
        let noteText = note.trimmingCharacters(in: .whitespaces)

        if let session = sessionToEdit {
            viewModel.updateSession(
                session,
                activityType: activityType,
                durationMinutes: totalMinutes,
                intensityLevel: selectedIntensity,  // ← label corrigé
                note: noteText.isEmpty ? nil : noteText
            )
        } else {
            viewModel.addSession(
                activityType: activityType,
                durationMinutes: totalMinutes,
                intensityLevel: selectedIntensity,  // ← label corrigé
                startDate: sessionDate,
                estimatedCalories: calories,
                note: noteText.isEmpty ? nil : noteText
            )
        }
    }

    private func prefillIfEditing() {
        guard let s = sessionToEdit else { return }
        activityType      = s.activityType
        durationHours     = s.durationMinutes / 60
        durationMinutes   = s.durationMinutes % 60
        selectedIntensity = s.intensityLevel  // ← propriété du modèle
        estimatedCalories = s.estimatedCalories.map { "\($0)" } ?? ""
        note              = s.note ?? ""
        sessionDate       = s.startDate
    }

    private func formatDuration(_ minutes: Int) -> String {
        if minutes < 60 { return "\(minutes) min" }
        let h = minutes / 60
        let m = minutes % 60
        return m == 0 ? "\(h)h" : "\(h)h\(m)"
    }
}

#Preview {
    AddEditWorkoutView(
        viewModel: WorkoutViewModel(
            workoutService: WorkoutService(
                context: try! ModelContainer(
                    for: WorkoutSession.self
                ).mainContext
            )
        )
    )
}
