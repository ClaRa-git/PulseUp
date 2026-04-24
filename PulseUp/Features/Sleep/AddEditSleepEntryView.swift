import SwiftUI
import SwiftData

struct AddEditSleepEntryView: View {
    @Environment(\.dismiss) private var dismiss
    var viewModel: SleepEnergyViewModel

    @State private var hoursSlept: Double = 7.5
    @State private var qualityRating: Int = 3
    @State private var hasBedTime: Bool = false
    @State private var bedTime: Date = Calendar.current.date(
        bySettingHour: 23, minute: 0, second: 0, of: Date()) ?? Date()
    @State private var hasWakeTime: Bool = false
    @State private var wakeTime: Date = Calendar.current.date(
        bySettingHour: 7, minute: 0, second: 0, of: Date()) ?? Date()

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: Spacing.lg) {

                    // Preview carte
                    previewCard

                    // Durée
                    durationSection

                    // Qualité
                    qualitySection

                    // Horaires
                    scheduleSection

                    PrimaryButton(
                        label: "Enregistrer",
                        icon: "checkmark",
                        color: .sleepColor
                    ) {
                        save()
                    }
                }
                .padding(.bottom, Spacing.xl)
            }
            .background(Color.appBg)
            .navigationTitle("Sommeil")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button("Annuler") { dismiss() }
                        .foregroundStyle(.secondary)
                }
            }
            .onAppear { prefill() }
        }
    }

    // MARK: - Preview
    private var previewCard: some View {
        HStack(spacing: Spacing.lg) {
            Image(systemName: "moon.fill")
                .font(.system(size: 28))
                .foregroundStyle(Color.sleepColor)
                .frame(width: 52, height: 52)
                .background(Color.sleepColor.opacity(0.12),
                            in: RoundedRectangle(cornerRadius: Radius.md))

            VStack(alignment: .leading, spacing: 2) {
                Text(String(format: "%.1f heures", hoursSlept))
                    .font(.titleLg)
                Text(qualityLabel(qualityRating))
                    .font(.bodySm)
                    .foregroundStyle(.secondary)
            }
            Spacer()
        }
        .padding(Spacing.md)
        .background(Color.cardBg, in: RoundedRectangle(cornerRadius: Radius.lg))
        .padding(.horizontal, Spacing.md)
    }

    // MARK: - Durée
    private var durationSection: some View {
        VStack(alignment: .leading, spacing: Spacing.xs) {
            SectionHeader(
                title: "Durée",
                subtitle: String(format: "%.1f heures", hoursSlept)
            )
            VStack(spacing: Spacing.sm) {
                Slider(value: $hoursSlept, in: 0...12, step: 0.5)
                    .tint(Color.sleepColor)
                HStack {
                    Text("0h")
                    Spacer()
                    Text("6h")
                    Spacer()
                    Text("12h")
                }
                .font(.labelSm)
                .foregroundStyle(.secondary)
            }
            .padding(Spacing.md)
            .background(Color.cardBg, in: RoundedRectangle(cornerRadius: Radius.lg))
            .padding(.horizontal, Spacing.md)
        }
    }

    // MARK: - Qualité
    private var qualitySection: some View {
        VStack(alignment: .leading, spacing: Spacing.xs) {
            SectionHeader(title: "Qualité")
            VStack(spacing: Spacing.sm) {
                StarRatingView(rating: $qualityRating, color: .sleepColor, size: 36)
                Text(qualityLabel(qualityRating))
                    .font(.bodySm)
                    .foregroundStyle(.secondary)
            }
            .frame(maxWidth: .infinity)
            .padding(Spacing.md)
            .background(Color.cardBg, in: RoundedRectangle(cornerRadius: Radius.lg))
            .padding(.horizontal, Spacing.md)
        }
    }

    // MARK: - Horaires
    private var scheduleSection: some View {
        VStack(alignment: .leading, spacing: Spacing.xs) {
            SectionHeader(title: "Horaires (optionnel)")

            VStack(spacing: 0) {
                Toggle("Heure de coucher", isOn: $hasBedTime.animation())
                    .font(.bodyMd)
                    .tint(Color.sleepColor)
                    .padding(Spacing.md)

                if hasBedTime {
                    Divider()
                    DatePicker("Coucher", selection: $bedTime,
                               displayedComponents: .hourAndMinute)
                        .padding(Spacing.md)
                        .transition(.opacity)
                }

                Divider()

                Toggle("Heure de réveil", isOn: $hasWakeTime.animation())
                    .font(.bodyMd)
                    .tint(Color.sleepColor)
                    .padding(Spacing.md)

                if hasWakeTime {
                    Divider()
                    DatePicker("Réveil", selection: $wakeTime,
                               displayedComponents: .hourAndMinute)
                        .padding(Spacing.md)
                        .transition(.opacity)
                }
            }
            .background(Color.cardBg, in: RoundedRectangle(cornerRadius: Radius.lg))
            .padding(.horizontal, Spacing.md)
        }
    }

    // MARK: - Save
    private func save() {
        viewModel.saveSleepEntry(
            hoursSlept: hoursSlept,
            qualityRating: qualityRating,
            bedTime: hasBedTime ? bedTime : nil,
            wakeTime: hasWakeTime ? wakeTime : nil
        )
        dismiss()
    }

    private func prefill() {
        guard let entry = viewModel.sleepEntry else { return }
        hoursSlept    = entry.hoursSlept
        qualityRating = entry.qualityRating
        if let bed  = entry.bedTime  { hasBedTime  = true; bedTime  = bed }
        if let wake = entry.wakeTime { hasWakeTime = true; wakeTime = wake }
    }

    private func qualityLabel(_ rating: Int) -> String {
        switch rating {
        case 5:  return "Excellent"
        case 4:  return "Bon"
        case 3:  return "Correct"
        case 2:  return "Mauvais"
        default: return "Très mauvais"
        }
    }
}
// MARK: - AddEditEnergyView
struct AddEditEnergyView: View {
    @Environment(\.dismiss) private var dismiss
    var viewModel: SleepEnergyViewModel

    @State private var level: Int = 5
    @State private var note: String = ""

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: Spacing.lg) {

                    // Preview
                    HStack {
                        Text(energyEmoji(level))
                            .font(.system(size: 52))
                        VStack(alignment: .leading) {
                            Text("\(level) / 10")
                                .font(.displayMedium)
                                .foregroundStyle(Color.energyColor)
                        }
                        Spacer()
                    }
                    .padding(Spacing.md)
                    .background(Color.cardBg, in: RoundedRectangle(cornerRadius: Radius.lg))
                    .padding(.horizontal, Spacing.md)

                    // Slider
                    VStack(alignment: .leading, spacing: Spacing.xs) {
                        SectionHeader(title: "Niveau d'énergie")
                        EnergySliderView(level: $level)
                            .padding(Spacing.md)
                            .background(Color.cardBg,
                                        in: RoundedRectangle(cornerRadius: Radius.lg))
                            .padding(.horizontal, Spacing.md)
                    }

                    // Note
                    VStack(alignment: .leading, spacing: Spacing.xs) {
                        SectionHeader(title: "Note (optionnel)")
                        TextField("Comment tu te sens ?", text: $note, axis: .vertical)
                            .font(.bodyMd)
                            .lineLimit(3, reservesSpace: true)
                            .padding(Spacing.md)
                            .background(Color.cardBg,
                                        in: RoundedRectangle(cornerRadius: Radius.lg))
                            .padding(.horizontal, Spacing.md)
                    }

                    PrimaryButton(
                        label: "Enregistrer",
                        icon: "checkmark",
                        color: .energyColor
                    ) {
                        viewModel.saveEnergyEntry(
                            level: level,
                            note: note.trimmingCharacters(in: .whitespaces).isEmpty
                                  ? nil : note
                        )
                        dismiss()
                   
                    }
                }
                .padding(.bottom, Spacing.xl)
            }
            .background(Color.appBg)
            .navigationTitle("Énergie du jour")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button("Annuler") { dismiss() }
                        .foregroundStyle(.secondary)
                }
            }
            .onAppear {
                if let existing = viewModel.energyEntry {
                    level = existing.level
                    note  = existing.note ?? ""
                }
            }
        }
    }

    private func energyEmoji(_ level: Int) -> String {
        switch level {
        case 1...2: return "😴"
        case 3...4: return "😪"
        case 5...6: return "🙂"
        case 7...8: return "😄"
        default:    return "🚀"
        }
    }
}

#Preview {
    AddEditSleepEntryView(
        viewModel: SleepEnergyViewModel(
            sleepService: SleepService(
                context: try! ModelContainer(
                    for: SleepEntry.self, EnergyEntry.self
                ).mainContext
            )
        )
    )
}
