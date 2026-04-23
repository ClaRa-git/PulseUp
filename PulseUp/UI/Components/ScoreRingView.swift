
import SwiftUI

struct ScoreRingView: View {
    let score: Int               // 0 à 100
    var size: CGFloat = 160
    var lineWidth: CGFloat = 14
    var showLabel: Bool = true

    private var progress: Double { Double(score) / 100.0 }
    private var color: Color { Color.scoreColor(for: score) }

    var body: some View {
        ZStack {
            // Fond de l'anneau
            Circle()
                .stroke(color.opacity(0.15), lineWidth: lineWidth)

            // Anneau de progression
            Circle()
                .trim(from: 0, to: progress)
                .stroke(
                    color,
                    style: StrokeStyle(lineWidth: lineWidth, lineCap: .round)
                )
                .rotationEffect(.degrees(-90))
                .animation(.spring(duration: 0.8, bounce: 0.2), value: progress)

            // Contenu central
            if showLabel {
                VStack(spacing: 2) {
                    Text("\(score)")
                        .font(.system(size: size * 0.28, weight: .bold, design: .rounded))
                        .foregroundStyle(.primary)
                        .contentTransition(.numericText())
                        .animation(.spring(duration: 0.5), value: score)

                    Text("/ 100")
                        .font(.system(size: size * 0.1, weight: .medium))
                        .foregroundStyle(.secondary)
                }
            }
        }
        .frame(width: size, height: size)
    }
}

#Preview {
    HStack(spacing: Spacing.xl) {
        ScoreRingView(score: 82)
        ScoreRingView(score: 54, size: 100, lineWidth: 10)
        ScoreRingView(score: 23, size: 80, lineWidth: 8)
    }
    .padding()
}
