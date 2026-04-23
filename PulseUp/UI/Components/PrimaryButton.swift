
import SwiftUI

// MARK: - Style principal
struct PrimaryButton: View {
    let label: String
    var icon: String? = nil
    var isLoading: Bool = false
    var color: Color = .brand
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: Spacing.xs) {
                if isLoading {
                    ProgressView()
                        .tint(.white)
                        .scaleEffect(0.85)
                } else {
                    if let icon {
                        Image(systemName: icon)
                            .font(.titleSm)
                    }
                    Text(label)
                        .font(.titleSm)
                }
            }
            .foregroundStyle(.white)
            .frame(maxWidth: .infinity)
            .padding(.vertical, Spacing.sm)
            .background(color, in: RoundedRectangle(cornerRadius: Radius.md))
        }
        .disabled(isLoading)
        .padding(.horizontal, Spacing.md)
    }
}

// MARK: - Style secondaire (outline)
struct SecondaryButton: View {
    let label: String
    var icon: String? = nil
    var color: Color = .brand
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: Spacing.xs) {
                if let icon {
                    Image(systemName: icon)
                }
                Text(label)
            }
            .font(.titleSm)
            .foregroundStyle(color)
            .frame(maxWidth: .infinity)
            .padding(.vertical, Spacing.sm)
            .background {
                RoundedRectangle(cornerRadius: Radius.md)
                    .stroke(color, lineWidth: 1.5)
            }
        }
        .padding(.horizontal, Spacing.md)
    }
}

#Preview {
    VStack(spacing: Spacing.md) {
        PrimaryButton(label: "Commencer", icon: "play.fill") {}
        PrimaryButton(label: "Chargement", isLoading: true) {}
        SecondaryButton(label: "Annuler") {}
    }
    .padding()
}
