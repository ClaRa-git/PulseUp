import SwiftUI

struct EnergySliderView: View {
    @Binding var level: Int     // 1 à 10

    private let emojis = ["😴", "😪", "😕", "😐", "🙂", "😊", "😄", "⚡️", "🔥", "🚀"]

    private var emoji: String {
        emojis[min(max(level - 1, 0), 9)]
    }

    private var color: Color {
        switch level {
        case 1...3:
            return .scoreLow
        case 4...6:
            return .scoreMedium
        default:
            return .scoreHigh
        }
    }

    var body: some View {
        VStack(spacing: Spacing.md) {
            HStack {
                Text(emoji)
                    .font(.system(size: 36))
                    .animation(.spring(duration: 0.2), value: level)

                Spacer()

                Text("\(level)")
                    .font(.displayMedium)
                    .foregroundStyle(color)
                    .animation(.spring(duration: 0.2), value: level)

                Text("/ 10")
                    .font(.titleMd)
                    .foregroundStyle(.secondary)
            }

            Slider(
                value: Binding(
                    get: { Double(level) },
                    set: { level = Int($0.rounded()) }
                ),
                in: 1...10,
                step: 1
            )
            .tint(color)
            .animation(.spring(duration: 0.2), value: level)

            HStack {
                Text("Épuisé")
                    .font(.labelSm)
                    .foregroundStyle(.secondary)

                Spacer()

                Text("Au top")
                    .font(.labelSm)
                    .foregroundStyle(.secondary)
            }
        }
    }
}

private struct EnergySliderPreviewWrapper: View {
    @State private var level = 7

    var body: some View {
        EnergySliderView(level: $level)
            .padding()
    }
}

#Preview {
    PreviewWrapper()
}

private struct PreviewWrapper: View {
    @State private var level = 7
    var body: some View {
        EnergySliderView(level: $level)
            .padding()
    }
}
