import SwiftUI

struct KPICard: View {
    let title: String
    let value: String
    let icon: String
    let color: Color
    var subtitle: String? = nil
    var progress: Double? = nil   // 0.0 → 1.0

    var body: some View {
        VStack(alignment: .leading, spacing: Spacing.sm) {

            // Header icône + titre
            HStack {
                Image(systemName: icon)
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundStyle(color)
                    .frame(width: 32, height: 32)
                    .background(color.opacity(0.12), in: RoundedRectangle(cornerRadius: Radius.sm))

                Spacer()

                if let subtitle {
                    Text(subtitle)
                        .font(.labelSm)
                        .foregroundStyle(.secondary)
                }
            }

            // Valeur principale
            Text(value)
                .font(.displayMedium)
                .foregroundStyle(.primary)
                .lineLimit(1)
                .minimumScaleFactor(0.7)

            Text(title)
                .font(.labelMd)
                .foregroundStyle(.secondary)

            // Barre de progression optionnelle
            if let progress {
                GeometryReader { geo in
                    ZStack(alignment: .leading) {
                        RoundedRectangle(cornerRadius: Radius.full)
                            .fill(color.opacity(0.15))
                            .frame(height: 4)

                        RoundedRectangle(cornerRadius: Radius.full)
                            .fill(color)
                            .frame(width: geo.size.width * min(max(progress, 0), 1), height: 4)
                            .animation(.spring(duration: 0.6), value: progress)
                    }
                }
                .frame(height: 4)
            }
        }
        .padding(Spacing.md)
        .background(Color.cardBg, in: RoundedRectangle(cornerRadius: Radius.lg))
    }
}

#Preview {
    LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: Spacing.md) {
        KPICard(title: "Habitudes", value: "4/6", icon: "checkmark.circle.fill",
                color: .habitColor, subtitle: "Aujourd'hui", progress: 0.66)
        KPICard(title: "Sport", value: "45 min", icon: "figure.run",
                color: .workoutColor, subtitle: "1 séance")
        KPICard(title: "Sommeil", value: "7.5h", icon: "moon.fill",
                color: .sleepColor, subtitle: "Qualité: 4/5", progress: 0.8)
        KPICard(title: "Énergie", value: "8/10", icon: "bolt.fill",
                color: .energyColor, progress: 0.8)
    }
    .padding()
}
