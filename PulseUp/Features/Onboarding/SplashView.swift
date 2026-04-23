
import SwiftUI

struct SplashView: View {
    var onFinish: () -> Void

    @State private var scale: CGFloat = 0.7
    @State private var opacity: Double = 0
    @State private var pulseScale: CGFloat = 1.0

    var body: some View {
        ZStack {
            Color.appBg.ignoresSafeArea()

            VStack(spacing: Spacing.lg) {
                Spacer()

                // Logo animé
                ZStack {
                    // Halo pulsant
                    Circle()
                        .fill(Color.brand.opacity(0.12))
                        .frame(width: 120, height: 120)
                        .scaleEffect(pulseScale)
                        .animation(
                            .easeInOut(duration: 1.4).repeatForever(autoreverses: true),
                            value: pulseScale
                        )

                    // Icône centrale
                    Image(systemName: "bolt.heart.fill")
                        .font(.system(size: 52, weight: .bold))
                        .foregroundStyle(
                            LinearGradient(
                                colors: [Color.brand, Color.habitColor],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )
                        .frame(width: 96, height: 96)
                        .background(Color.cardBg, in: Circle())
                }

                // Nom de l'app
                VStack(spacing: Spacing.xs) {
                    Text("PulseUp")
                        .font(.displayMedium)
                        .foregroundStyle(.primary)

                    Text("Ta performance au quotidien")
                        .font(.bodySm)
                        .foregroundStyle(.secondary)
                }

                Spacer()

                // Indicateur de chargement discret
                ProgressView()
                    .tint(Color.brand)
                    .padding(.bottom, Spacing.xxl)
            }
        }
        .scaleEffect(scale)
        .opacity(opacity)
        .onAppear {
            // Apparition
            withAnimation(.spring(duration: 0.6, bounce: 0.3)) {
                scale = 1.0
                opacity = 1.0
            }
            // Pulse
            pulseScale = 1.15

            // Redirection après 2 secondes
            DispatchQueue.main.asyncAfter(deadline: .now() + 2.0) {
                withAnimation(.easeOut(duration: 0.3)) {
                    opacity = 0
                }
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
                    onFinish()
                }
            }
        }
    }
}

#Preview {
    SplashView(onFinish: {})
}
