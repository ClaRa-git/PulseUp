
import SwiftUI

struct OnboardingView: View {
    var onComplete: () -> Void

    @State private var currentPage = 0
    @State private var showProfileSetup = false

    private let pages: [OnboardingPage] = [
        OnboardingPage(
            icon: "chart.bar.fill",
            iconColor: Color.brand,
            title: "Suis ta performance",
            description: "Un score quotidien global pour mesurer tes habitudes, ton sport, ton sommeil et ta productivité.",
            background: Color.brand.opacity(0.08)
        ),
        OnboardingPage(
            icon: "checkmark.circle.fill",
            iconColor: Color.habitColor,
            title: "Construis tes habitudes",
            description: "Crée des habitudes personnalisées, valide-les chaque jour et visualise tes séries de régularité.",
            background: Color.habitColor.opacity(0.08)
        ),
        OnboardingPage(
            icon: "bolt.heart.fill",
            iconColor: Color.energyColor,
            title: "Progresse chaque jour",
            description: "Des graphiques clairs, des rappels intelligents et une intégration Apple HealthKit pour aller plus loin.",
            background: Color.energyColor.opacity(0.08)
        )
    ]

    var body: some View {
        if showProfileSetup {
            ProfileSetupView(onComplete: onComplete)
                .transition(.move(edge: .trailing).combined(with: .opacity))
        } else {
            onboardingContent
                .transition(.opacity)
        }
    }

    private var onboardingContent: some View {
        ZStack {
            // Fond dynamique selon la page
            pages[currentPage].background
                .ignoresSafeArea()
                .animation(.easeInOut(duration: 0.4), value: currentPage)

            VStack(spacing: 0) {
                // Skip button
                HStack {
                    Spacer()
                    Button("Passer") {
                        withAnimation(.spring(duration: 0.4)) {
                            showProfileSetup = true
                        }
                    }
                    .font(.bodyMd)
                    .foregroundStyle(.secondary)
                    .padding()
                }

                // Pages
                TabView(selection: $currentPage) {
                    ForEach(pages.indices, id: \.self) { index in
                        OnboardingPageView(page: pages[index])
                            .tag(index)
                    }
                }
                TabView(selection: $currentPage) {
                    ForEach(pages.indices, id: \.self) { index in
                        OnboardingPageView(page: pages[index])
                            .tag(index)
                    }
                }
                #if os(iOS)
                .tabViewStyle(.page)
                #endif
                .animation(.spring(duration: 0.4), value: currentPage)

                // Indicateurs + boutons
                VStack(spacing: Spacing.lg) {
                    // Points de pagination
                    HStack(spacing: Spacing.xs) {
                        ForEach(pages.indices, id: \.self) { index in
                            Capsule()
                                .fill(index == currentPage ? Color.brand : Color.secondary.opacity(0.3))
                                .frame(width: index == currentPage ? 24 : 8, height: 8)
                                .animation(.spring(duration: 0.3), value: currentPage)
                        }
                    }

                    // Bouton navigation
                    if currentPage < pages.count - 1 {
                        PrimaryButton(label: "Suivant", icon: "arrow.right") {
                            withAnimation(.spring(duration: 0.3)) {
                                currentPage += 1
                            }
                        }
                    } else {
                        PrimaryButton(label: "Commencer", icon: "checkmark") {
                            withAnimation(.spring(duration: 0.4)) {
                                showProfileSetup = true
                            }
                        }
                    }
                }
                .padding(.bottom, Spacing.xxl)
            }
        }
    }
}

// MARK: - Modèle de page
struct OnboardingPage {
    let icon: String
    let iconColor: Color
    let title: String
    let description: String
    let background: Color
}

// MARK: - Vue d'une page
struct OnboardingPageView: View {
    let page: OnboardingPage
    @State private var appeared = false

    var body: some View {
        VStack(spacing: Spacing.xl) {
            Spacer()

            // Icône
            Image(systemName: page.icon)
                .font(.system(size: 72, weight: .bold))
                .foregroundStyle(
                    LinearGradient(
                        colors: [page.iconColor, page.iconColor.opacity(0.6)],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
                .scaleEffect(appeared ? 1.0 : 0.6)
                .opacity(appeared ? 1 : 0)
                .animation(.spring(duration: 0.5, bounce: 0.3).delay(0.1), value: appeared)

            // Texte
            VStack(spacing: Spacing.md) {
                Text(page.title)
                    .font(.displayMedium)
                    .foregroundStyle(.primary)
                    .multilineTextAlignment(.center)
                    .opacity(appeared ? 1 : 0)
                    .offset(y: appeared ? 0 : 20)
                    .animation(.spring(duration: 0.5).delay(0.2), value: appeared)

                Text(page.description)
                    .font(.bodyMd)
                    .foregroundStyle(.secondary)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, Spacing.xl)
                    .opacity(appeared ? 1 : 0)
                    .offset(y: appeared ? 0 : 20)
                    .animation(.spring(duration: 0.5).delay(0.3), value: appeared)
            }

            Spacer()
            Spacer()
        }
        .onAppear { appeared = true }
        .onDisappear { appeared = false }
    }
}

#Preview {
    OnboardingView(onComplete: {})
}
