
import SwiftUI

struct SectionHeader: View {
    let title: String
    var subtitle: String? = nil
    var actionLabel: String? = nil
    var action: (() -> Void)? = nil

    var body: some View {
        HStack(alignment: .firstTextBaseline) {
            VStack(alignment: .leading, spacing: Spacing.xxs) {
                Text(title)
                    .font(.titleMd)
                    .foregroundStyle(.primary)

                if let subtitle {
                    Text(subtitle)
                        .font(.labelMd)
                        .foregroundStyle(.secondary)
                }
            }

            Spacer()

            if let actionLabel, let action {
                Button(action: action) {
                    Text(actionLabel)
                        .font(.labelMd)
                        .foregroundStyle(Color.brand)
                }
            }
        }
        .padding(.horizontal, Spacing.md)
    }
}

#Preview {
    VStack {
        SectionHeader(title: "Mes habitudes", subtitle: "3 sur 5 complétées", actionLabel: "Voir tout") {}
        SectionHeader(title: "Dashboard")
    }
}
