
import SwiftUI

struct ProgressBarView: View {
    let label: String
    let value: Int      // 0 à 100
    let color: Color
    var icon: String? = nil
    var height: CGFloat = 8

    private var progress: Double { Double(value) / 100.0 }

    var body: some View {
        VStack(alignment: .leading, spacing: Spacing.xs) {
            HStack {
                if let icon {
                    Image(systemName: icon)
                        .font(.labelMd)
                        .foregroundStyle(color)
                }
                Text(label)
                    .font(.bodySm)
                    .foregroundStyle(.secondary)

                Spacer()

                Text("\(value)")
                    .font(.titleSm)
                    .foregroundStyle(.primary)
            }

            GeometryReader { geo in
                ZStack(alignment: .leading) {
                    RoundedRectangle(cornerRadius: Radius.full)
                        .fill(color.opacity(0.15))
                        .frame(height: height)

                    RoundedRectangle(cornerRadius: Radius.full)
                        .fill(color)
                        .frame(width: geo.size.width * min(max(progress, 0), 1), height: height)
                        .animation(.spring(duration: 0.7, bounce: 0.1), value: progress)
                }
            }
            .frame(height: height)
        }
    }
}

#Preview {
    VStack(spacing: Spacing.lg) {
        ProgressBarView(label: "Habitudes", value: 70, color: .habitColor, icon: "checkmark.circle.fill")
        ProgressBarView(label: "Sport", value: 85, color: .workoutColor, icon: "figure.run")
        ProgressBarView(label: "Sommeil", value: 60, color: .sleepColor, icon: "moon.fill")
        ProgressBarView(label: "Productivité", value: 40, color: .productivityColor, icon: "brain")
        ProgressBarView(label: "Énergie", value: 80, color: .energyColor, icon: "bolt.fill")
    }
    .padding()
}
