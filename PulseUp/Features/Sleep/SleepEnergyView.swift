import SwiftUI
import Charts

struct SleepEnergyView: View {
    var viewModel: SleepEnergyViewModel
    @State private var showAddSleep  = false
    @State private var showAddEnergy = false

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: Spacing.lg) {

                    // Sommeil du jour
                    sleepTodayCard

                    // Énergie du jour
                    energyTodayCard
                }
                .padding(.bottom, Spacing.xl)
            }
            .background(Color.appBg)
            .navigationTitle("Sommeil & Énergie")
            .navigationBarTitleDisplayMode(.large)
            .sheet(isPresented: $showAddSleep, onDismiss: {
                viewModel.loadEntries()
            }) {
                AddEditSleepEntryView(viewModel: viewModel)
            }
            .sheet(isPresented: $showAddEnergy, onDismiss: {
                viewModel.loadEntries()
            }) {
                AddEditEnergyView(viewModel: viewModel)
            }
            .onAppear {
                viewModel.loadEntries()
            }
        }
    }

    // MARK: - Carte sommeil
    private var sleepTodayCard: some View {
        VStack(spacing: Spacing.sm) {
            SectionHeader(
                title: "Sommeil",
                subtitle: "Nuit dernière",
                actionLabel: viewModel.sleepEntry == nil ? "Saisir" : "Modifier"
            ) {
                showAddSleep = true
            }

            if let sleep = viewModel.sleepEntry {
                HStack(spacing: Spacing.md) {
                    VStack(spacing: Spacing.xs) {
                        Text(String(format: "%.1fh", sleep.hoursSlept))
                            .font(.displayMedium)
                            .foregroundStyle(Color.sleepColor)
                        Text("Durée")
                            .font(.labelMd)
                            .foregroundStyle(.secondary)
                    }
                    .frame(maxWidth: .infinity)

                    Divider().frame(height: 50)

                    VStack(spacing: Spacing.xs) {
                        StarRatingReadOnly(rating: sleep.qualityRating,
                                          color: .sleepColor, size: 16)
                        Text(qualityLabel(sleep.qualityRating))
                            .font(.labelMd)
                            .foregroundStyle(.secondary)
                    }
                    .frame(maxWidth: .infinity)

                    Divider().frame(height: 50)

                    VStack(spacing: Spacing.xs) {
                        if let bed = sleep.bedTime, let wake = sleep.wakeTime {
                            Text(bed.formatted(date: .omitted, time: .shortened))
                                .font(.titleSm)
                            Text("→ \(wake.formatted(date: .omitted, time: .shortened))")
                                .font(.titleSm)
                                .foregroundStyle(.secondary)
                        } else {
                            Text("—")
                                .font(.titleLg)
                                .foregroundStyle(.secondary)
                            Text("Horaires")
                                .font(.labelMd)
                                .foregroundStyle(.secondary)
                        }
                    }
                    .frame(maxWidth: .infinity)
                }
                .padding(Spacing.md)
                .background(Color.cardBg, in: RoundedRectangle(cornerRadius: Radius.lg))
                .padding(.horizontal, Spacing.md)

            } else {
                emptyCard(
                    icon: "moon.fill",
                    color: .sleepColor,
                    message: "Renseigne ton sommeil de la nuit"
                ) { showAddSleep = true }
            }
        }
    }

    // MARK: - Carte énergie
    private var energyTodayCard: some View {
        VStack(spacing: Spacing.sm) {
            SectionHeader(
                title: "Énergie",
                subtitle: "Aujourd'hui",
                actionLabel: viewModel.energyEntry == nil ? "Saisir" : "Modifier"
            ) {
                showAddEnergy = true
            }

            if let energy = viewModel.energyEntry {
                HStack(spacing: Spacing.md) {
                    Text(energyEmoji(energy.level))
                        .font(.system(size: 44))

                    VStack(alignment: .leading, spacing: Spacing.xs) {
                        HStack(alignment: .firstTextBaseline, spacing: 4) {
                            Text("\(energy.level)")
                                .font(.displayMedium)
                                .foregroundStyle(Color.energyColor)
                            Text("/ 10")
                                .font(.titleMd)
                                .foregroundStyle(.secondary)
                        }
                        if let note = energy.note, !note.isEmpty {
                            Text(note)
                                .font(.bodySm)
                                .foregroundStyle(.secondary)
                                .lineLimit(2)
                        }
                    }
                    Spacer()

                    // Bouton supprimer
                    Button {
                        viewModel.deleteEnergyEntry()
                    } label: {
                        Image(systemName: "trash")
                            .font(.labelMd)
                            .foregroundStyle(.secondary)
                    }
                }
                .padding(Spacing.md)
                .background(Color.cardBg, in: RoundedRectangle(cornerRadius: Radius.lg))
                .padding(.horizontal, Spacing.md)

            } else {
                emptyCard(
                    icon: "bolt.fill",
                    color: .energyColor,
                    message: "Comment tu te sens aujourd'hui ?"
                ) { showAddEnergy = true }
            }
        }
    }

    // MARK: - Empty card
    private func emptyCard(icon: String, color: Color,
                           message: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            HStack(spacing: Spacing.md) {
                Image(systemName: icon)
                    .font(.system(size: 20))
                    .foregroundStyle(color)
                    .frame(width: 40, height: 40)
                    .background(color.opacity(0.12),
                                in: RoundedRectangle(cornerRadius: Radius.sm))
                Text(message)
                    .font(.bodySm)
                    .foregroundStyle(.secondary)
                Spacer()
                Image(systemName: "plus.circle.fill")
                    .foregroundStyle(color)
            }
            .padding(Spacing.md)
            .background(Color.cardBg, in: RoundedRectangle(cornerRadius: Radius.lg))
        }
        .buttonStyle(.plain)
        .padding(.horizontal, Spacing.md)
    }

    // MARK: - Helpers
    private func qualityLabel(_ rating: Int) -> String {
        switch rating {
        case 5: return "Excellent"
        case 4: return "Bon"
        case 3: return "Correct"
        case 2: return "Mauvais"
        default: return "Très mauvais"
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
