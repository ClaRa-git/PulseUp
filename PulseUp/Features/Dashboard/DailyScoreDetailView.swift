
import SwiftUI

struct DailyScoreDetailView: View {
    let viewModel: DashboardViewModel

    private let categories: [(String, String, Color, KeyPath<DashboardViewModel, Int>)] = [
        ("Habitudes",     "checkmark.circle.fill", .habitColor,        \.habitScore),
        ("Sport",         "figure.run",            .workoutColor,       \.workoutScore),
        ("Sommeil",       "moon.fill",             .sleepColor,         \.sleepScore),
        ("Productivité",  "brain",                 .productivityColor,  \.productivityScore),
        ("Énergie",       "bolt.fill",             .energyColor,        \.energyScore),
    ]

    var body: some View {
        ScrollView {
            VStack(spacing: Spacing.lg) {

                // Anneau central large
                VStack(spacing: Spacing.sm) {
                    ScoreRingView(score: viewModel.globalScore, size: 200, lineWidth: 18)
                    Text(scoreLabel)
                        .font(.titleMd)
                        .foregroundStyle(Color.scoreColor(for: viewModel.globalScore))
                }
                .padding(.top, Spacing.md)

                // Détail par catégorie
                VStack(spacing: 0) {
                    ForEach(categories, id: \.0) { name, icon, color, keyPath in
                        categoryRow(
                            name: name,
                            icon: icon,
                            color: color,
                            score: viewModel[keyPath: keyPath]
                        )
                        Divider().padding(.leading, 56)
                    }
                }
                .background(Color.cardBg, in: RoundedRectangle(cornerRadius: Radius.lg))
                .padding(.horizontal, Spacing.md)

                // Légende pondération
                weightingLegend
            }
            .padding(.bottom, Spacing.xl)
        }
        .navigationTitle("Score du jour")
        #if os(iOS)
        .navigationBarTitleDisplayMode(.inline)
        #endif
        .background(Color.appBg)
    }

    // MARK: - Ligne catégorie
    private func categoryRow(name: String, icon: String, color: Color, score: Int) -> some View {
        HStack(spacing: Spacing.md) {
            Image(systemName: icon)
                .font(.system(size: 16, weight: .semibold))
                .foregroundStyle(color)
                .frame(width: 36, height: 36)
                .background(color.opacity(0.12), in: RoundedRectangle(cornerRadius: Radius.sm))

            VStack(alignment: .leading, spacing: 2) {
                Text(name)
                    .font(.bodyMd)
                    .foregroundStyle(.primary)

                GeometryReader { geo in
                    ZStack(alignment: .leading) {
                        RoundedRectangle(cornerRadius: Radius.full)
                            .fill(color.opacity(0.15))
                            .frame(height: 5)
                        RoundedRectangle(cornerRadius: Radius.full)
                            .fill(color)
                            .frame(width: geo.size.width * Double(score) / 100.0, height: 5)
                            .animation(.spring(duration: 0.7), value: score)
                    }
                }
                .frame(height: 5)
            }

            Text("\(score)")
                .font(.titleSm)
                .foregroundStyle(.primary)
                .frame(width: 36, alignment: .trailing)
        }
        .padding(Spacing.md)
    }

    // MARK: - Légende des pondérations
    private var weightingLegend: some View {
        VStack(alignment: .leading, spacing: Spacing.sm) {
            SectionHeader(title: "Pondération du score")

            VStack(spacing: Spacing.xs) {
                legendRow("Habitudes",     "30%", .habitColor)
                legendRow("Sport",         "25%", .workoutColor)
                legendRow("Sommeil",       "20%", .sleepColor)
                legendRow("Productivité",  "15%", .productivityColor)
                legendRow("Énergie",       "10%", .energyColor)
            }
            .padding(Spacing.md)
            .background(Color.cardBg, in: RoundedRectangle(cornerRadius: Radius.lg))
            .padding(.horizontal, Spacing.md)
        }
    }

    private func legendRow(_ label: String, _ weight: String, _ color: Color) -> some View {
        HStack {
            Circle()
                .fill(color)
                .frame(width: 8, height: 8)
            Text(label)
                .font(.bodySm)
                .foregroundStyle(.secondary)
            Spacer()
            Text(weight)
                .font(.titleSm)
                .foregroundStyle(.primary)
        }
    }

    private var scoreLabel: String {
        switch viewModel.globalScore {
        case 80...100: return "Excellente journée 🔥"
        case 60..<80:  return "Bonne journée 💪"
        case 40..<60:  return "Journée correcte 🙂"
        default:       return "À améliorer 📈"
        }
    }
}
