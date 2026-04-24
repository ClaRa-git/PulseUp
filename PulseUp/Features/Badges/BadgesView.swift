import SwiftUI
import SwiftData

// MARK: - Badge Unlock Toast
struct BadgeUnlockToast: View {
    let definition: BadgeDefinition
    @State private var appeared = false

    var body: some View {
        HStack(spacing: Spacing.md) {
            // Icône
            ZStack {
                Circle()
                    .fill(definition.color.opacity(0.2))
                    .frame(width: 48, height: 48)
                Image(systemName: definition.icon)
                    .font(.system(size: 22, weight: .semibold))
                    .foregroundStyle(definition.color)
            }

            VStack(alignment: .leading, spacing: 2) {
                Text("🏅 Badge débloqué !")
                    .font(.labelMd)
                    .foregroundStyle(.secondary)
                Text(definition.title)
                    .font(.titleSm)
                    .foregroundStyle(.primary)
                Text(definition.description)
                    .font(.labelSm)
                    .foregroundStyle(.secondary)
                    .lineLimit(1)
            }
            Spacer()
        }
        .padding(Spacing.md)
        .background(.ultraThinMaterial,
                    in: RoundedRectangle(cornerRadius: Radius.lg))
        .overlay(
            RoundedRectangle(cornerRadius: Radius.lg)
                .stroke(definition.color.opacity(0.3), lineWidth: 1.5)
        )
        .shadow(color: .black.opacity(0.12), radius: 12, x: 0, y: 4)
        .scaleEffect(appeared ? 1.0 : 0.8)
        .opacity(appeared ? 1.0 : 0)
        .onAppear {

            }
        }
    }


// MARK: - BadgesView
struct BadgesView: View {
    @Environment(\.modelContext) private var modelContext

    @Query private var unlockedBadges: [Badge]

    @State private var toastBadge: BadgeDefinition? = nil
    @State private var toastTimer: Timer? = nil

    private let columns = Array(
        repeating: GridItem(.flexible(), spacing: Spacing.md),
        count: 3
    )

    private var unlockedIdentifiers: Set<String> {
        Set(unlockedBadges.map { $0.identifier })
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: Spacing.lg) {
                    statsHeader

                    ForEach(BadgeDefinition.BadgeCategory.allCases, id: \.rawValue) { cat in
                        let badges = BadgeDefinition.all.filter { $0.category == cat }
                        badgeSection(category: cat, badges: badges)
                    }
                }
                .padding(.bottom, Spacing.xl)
            }
            .background(Color.appBg)
            .navigationTitle("Badges")
            .navigationBarTitleDisplayMode(.large)
          
            // MARK: Toast overlay
            .overlay(alignment: .top) {
                if let badge = toastBadge {
                    BadgeUnlockToast(definition: badge)
                        .padding(.horizontal, Spacing.md)
                        .padding(.top, Spacing.md)
                        .transition(
                            .move(edge: .top).combined(with: .opacity)
                        )
                        .zIndex(999)
                }
            }
            .animation(.spring(duration: 0.4), value: toastBadge?.identifier)
        }
    }

    // MARK: - Évaluation avec toast

    private func showNextToast(badges: [BadgeDefinition], index: Int) {
        guard index < badges.count else { return }

        withAnimation {
            toastBadge = badges[index]
        }

        toastTimer?.invalidate()
        toastTimer = Timer.scheduledTimer(withTimeInterval: 2.5, repeats: false) { _ in
            withAnimation {
                toastBadge = nil
            }
            // Badge suivant après 0.5s de pause
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
                showNextToast(badges: badges, index: index + 1)
            }
        }
    }

    // MARK: - Stats header
    private var statsHeader: some View {
        HStack(spacing: Spacing.sm) {
            statMini(
                value: "\(unlockedBadges.count)",
                label: "Débloqués",
                icon: "trophy.fill",
                color: .productivityColor
            )
            statMini(
                value: "\(BadgeDefinition.all.count - unlockedBadges.count)",
                label: "Restants",
                icon: "lock.fill",
                color: .secondary
            )
            statMini(
                value: "\(Int(Double(unlockedBadges.count) / Double(BadgeDefinition.all.count) * 100))%",
                label: "Complété",
                icon: "chart.bar.fill",
                color: .brand
            )
        }
        .padding(.horizontal, Spacing.md)
        .padding(.top, Spacing.sm)
    }

    private func statMini(value: String, label: String,
                          icon: String, color: Color) -> some View {
        VStack(spacing: Spacing.xs) {
            Image(systemName: icon)
                .font(.system(size: 18))
                .foregroundStyle(color)
            Text(value)
                .font(.titleMd)
            Text(label)
                .font(.labelSm)
                .foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity)
        .padding(Spacing.md)
        .background(Color.cardBg, in: RoundedRectangle(cornerRadius: Radius.lg))
    }

    // MARK: - Section catégorie
    private func badgeSection(category: BadgeDefinition.BadgeCategory,
                              badges: [BadgeDefinition]) -> some View {
        let unlocked = badges.filter { unlockedIdentifiers.contains($0.identifier) }

        return VStack(spacing: Spacing.sm) {
            SectionHeader(
                title: category.rawValue,
                subtitle: "\(unlocked.count)/\(badges.count)"
            )

            LazyVGrid(columns: columns, spacing: Spacing.md) {
                ForEach(badges, id: \.identifier) { badge in
                    BadgeCell(
                        definition: badge,
                        isUnlocked: unlockedIdentifiers.contains(badge.identifier),
                        unlockedAt: unlockedBadges.first {
                            $0.identifier == badge.identifier
                        }?.unlockedAt
                    )
                }
            }
            .padding(.horizontal, Spacing.md)
        }
    }
}

// MARK: - Cellule badge
struct BadgeCell: View {
    let definition: BadgeDefinition
    let isUnlocked: Bool
    let unlockedAt: Date?

    @State private var showDetail = false

    var body: some View {
        Button {
            showDetail = true
        } label: {
            VStack(spacing: Spacing.xs) {
                ZStack {
                    Circle()
                        .fill(isUnlocked
                              ? definition.color.opacity(0.15)
                              : Color.secondary.opacity(0.08))
                        .frame(width: 64, height: 64)

                    Image(systemName: isUnlocked ? definition.icon : "lock.fill")
                        .font(.system(size: 26, weight: .semibold))
                        .foregroundStyle(
                            isUnlocked
                                ? definition.color
                                : .secondary.opacity(0.3)
                        )
                }
                .overlay(alignment: .topTrailing) {
                    if isUnlocked {
                        Circle()
                            .fill(Color.scoreHigh)
                            .frame(width: 14, height: 14)
                            .overlay(
                                Image(systemName: "checkmark")
                                    .font(.system(size: 8, weight: .bold))
                                    .foregroundStyle(.white)
                            )
                            .offset(x: 4, y: -4)
                    }
                }

                Text(definition.title)
                    .font(.labelSm)
                    .foregroundStyle(isUnlocked ? .primary : .secondary)
                    .multilineTextAlignment(.center)
                    .lineLimit(2)
            }
            .frame(maxWidth: .infinity)
            .padding(Spacing.sm)
            .background(
                isUnlocked
                    ? definition.color.opacity(0.06)
                    : Color.cardBg,
                in: RoundedRectangle(cornerRadius: Radius.lg)
            )
            .overlay(
                RoundedRectangle(cornerRadius: Radius.lg)
                    .stroke(
                        isUnlocked
                            ? definition.color.opacity(0.3)
                            : Color.clear,
                        lineWidth: 1
                    )
            )
        }
        .buttonStyle(.plain)
        .sheet(isPresented: $showDetail) {
            BadgeDetailSheet(
                definition: definition,
                isUnlocked: isUnlocked,
                unlockedAt: unlockedAt
            )
        }
    }
}

// MARK: - Sheet détail
struct BadgeDetailSheet: View {
    @Environment(\.dismiss) private var dismiss
    let definition: BadgeDefinition
    let isUnlocked: Bool
    let unlockedAt: Date?

    var body: some View {
        VStack(spacing: Spacing.xl) {
            Spacer()

            ZStack {
                Circle()
                    .fill(isUnlocked
                          ? definition.color.opacity(0.15)
                          : Color.secondary.opacity(0.08))
                    .frame(width: 120, height: 120)

                Image(systemName: isUnlocked ? definition.icon : "lock.fill")
                    .font(.system(size: 52, weight: .semibold))
                    .foregroundStyle(
                        isUnlocked
                            ? definition.color
                            : .secondary.opacity(0.3)
                    )
            }

            VStack(spacing: Spacing.sm) {
                Text(definition.title)
                    .font(.displayMedium)
                    .foregroundStyle(isUnlocked ? .primary : .secondary)

                Text(definition.description)
                    .font(.bodyMd)
                    .foregroundStyle(.secondary)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, Spacing.xl)

                if let date = unlockedAt {
                    Text("Débloqué le \(date.formatted(date: .abbreviated, time: .omitted))")
                        .font(.labelMd)
                        .foregroundStyle(definition.color)
                        .padding(.top, Spacing.xs)
                } else {
                    Text("Non débloqué")
                        .font(.labelMd)
                        .foregroundStyle(.secondary)
                }
            }

            Spacer()

            Button("Fermer") { dismiss() }
                .font(.bodyMd)
                .foregroundStyle(.secondary)
                .padding(.bottom, Spacing.lg)
        }
        .frame(maxWidth: .infinity)
        .background(Color.appBg)
        .presentationDetents([.medium])
    }
}

struct BadgesView_Previews: PreviewProvider {
    static var previews: some View {
        BadgesView()
            .modelContainer(for: Badge.self, inMemory: true)
    }
}
