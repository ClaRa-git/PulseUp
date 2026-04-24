
import SwiftUI
import SwiftData

struct SettingsView: View {
    @State private var showEditProfile = false
    @Environment(AppEnvironment.self) private var appEnv
    @Query private var profiles: [UserProfile]

    private var profile: UserProfile? { profiles.first }

    var body: some View {
        NavigationStack {
            List {

                // Profil
                Section {
                    Button {
                        showEditProfile = true
                    } label: {
                        HStack(spacing: Spacing.md) {
                            Image(systemName: "person.circle.fill")
                                .font(.system(size: 48))
                                .foregroundStyle(Color.brand)

                            VStack(alignment: .leading, spacing: 2) {
                                Text(profile?.pseudo ?? "Mon profil")
                                    .font(.titleMd)
                                    .foregroundStyle(.primary)
                                Text("Modifier mon profil")
                                    .font(.bodySm)
                                    .foregroundStyle(Color.brand)
                            }
                            Spacer()
                            Image(systemName: "chevron.right")
                                .font(.labelMd)
                                .foregroundStyle(.secondary)
                        }
                        .padding(.vertical, Spacing.xs)
                    }
                    .buttonStyle(.plain)
                }
                .sheet(isPresented: $showEditProfile) {
                    ProfileEditView()
                }

                // Suivi
                Section("Suivi") {
                    NavigationLink {
                        NotificationsSettingsView()
                    } label: {
                        settingsRow(
                            icon: "bell.fill",
                            color: .brand,
                            label: "Notifications"
                        )
                    }

                    NavigationLink {
                        HealthKitSettingsView()
                    } label: {
                        settingsRow(
                            icon: "heart.fill",
                            color: .habitColor,
                            label: "Apple HealthKit"
                        )
                    }
                    NavigationLink {
                        ExportView()
                    } label: {
                        settingsRow(
                            icon: "square.and.arrow.up.fill",
                            color: .scoreHigh,
                            label: "Exporter mes données"
                        )
                    }                }

                // Catégories actives
                if let profile {
                    Section("Catégories actives") {
                        ForEach(allCategories, id: \.id) { cat in
                            let isActive = profile.activeCategories.contains(cat.id)
                            HStack {
                                Image(systemName: cat.icon)
                                    .foregroundStyle(cat.color)
                                    .frame(width: 24)
                                Text(cat.label)
                                    .font(.bodyMd)
                                Spacer()
                                if isActive {
                                    Image(systemName: "checkmark")
                                        .foregroundStyle(cat.color)
                                        .font(.labelMd)
                                }
                            }
                        }
                    }
                }

                // Infos app
                Section("Application") {
                    HStack {
                        settingsRow(icon: "info.circle.fill", color: .secondary, label: "Version")
                        Spacer()
                        Text("1.0.0")
                            .font(.bodySm)
                            .foregroundStyle(.secondary)
                    }
                    settingsRow(
                        icon: "star.fill",
                        color: .productivityColor,
                        label: "Noter l'app"
                    )
                }
            }
            .navigationTitle("Réglages")
            .navigationBarTitleDisplayMode(.large)
        }
    }

    // MARK: - Row helper
    private func settingsRow(icon: String, color: Color, label: String) -> some View {
        HStack(spacing: Spacing.md) {
            Image(systemName: icon)
                .font(.system(size: 14, weight: .semibold))
                .foregroundStyle(.white)
                .frame(width: 30, height: 30)
                .background(color, in: RoundedRectangle(cornerRadius: 7))
            Text(label)
                .font(.bodyMd)
                .foregroundStyle(.primary)
        }
    }

    // MARK: - Catégories
    private let allCategories: [(id: String, label: String, icon: String, color: Color)] = [
        ("habits",       "Habitudes",    "checkmark.circle.fill", .habitColor),
        ("workout",      "Sport",        "figure.run",            .workoutColor),
        ("sleep",        "Sommeil",      "moon.fill",             .sleepColor),
        ("productivity", "Productivité", "brain",                 .productivityColor),
        ("energy",       "Énergie",      "bolt.fill",             .energyColor)
    ]
}

#Preview {
    SettingsView()
        .modelContainer(for: UserProfile.self, inMemory: true)
}
