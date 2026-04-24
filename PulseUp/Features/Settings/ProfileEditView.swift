import SwiftUI
import SwiftData

struct ProfileEditView: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var modelContext
    @Query private var profiles: [UserProfile]

    @State private var pseudo: String = ""
    @State private var selectedCategories: Set<String> = []
    @State private var notificationsEnabled: Bool = true
    @State private var dailyStartHour: Int = 7
    @State private var dailyEndHour: Int = 22
    @State private var isSaving: Bool = false

    private var profile: UserProfile? { profiles.first }

    private var isValid: Bool {
        !pseudo.trimmingCharacters(in: .whitespaces).isEmpty &&
        !selectedCategories.isEmpty
    }

    private let categories: [(id: String, label: String,
                              icon: String, color: Color)] = [
        ("habits",       "Habitudes",    "checkmark.circle.fill", .habitColor),
        ("workout",      "Sport",        "figure.run",            .workoutColor),
        ("sleep",        "Sommeil",      "moon.fill",             .sleepColor),
        ("productivity", "Productivité", "brain",                 .productivityColor),
        ("energy",       "Énergie",      "bolt.fill",             .energyColor)
    ]

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: Spacing.lg) {

                    // Avatar
                    avatarSection

                    // Pseudo
                    pseudoSection

                    // Catégories
                    categoriesSection

                    // Horaires journée
                    scheduleSection

                    // Notifications
                    notificationsSection

                    // Bouton sauvegarder
                    PrimaryButton(
                        label: "Enregistrer",
                        icon: "checkmark",
                        isLoading: isSaving
                    ) {
                        save()
                    }
                    .disabled(!isValid)
                    .opacity(isValid ? 1 : 0.5)
                    .padding(.top, Spacing.sm)
                }
                .padding(.bottom, Spacing.xl)
            }
            .background(Color.appBg)
            .navigationTitle("Mon profil")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button("Annuler") { dismiss() }
                        .foregroundStyle(.secondary)
                }
            }
            .onAppear { prefill() }
        }
    }

    // MARK: - Avatar
    private var avatarSection: some View {
        VStack(spacing: Spacing.sm) {
            ZStack {
                Circle()
                    .fill(Color.brand.opacity(0.12))
                    .frame(width: 90, height: 90)

                Text(pseudo.prefix(1).uppercased())
                    .font(.system(size: 36, weight: .bold, design: .rounded))
                    .foregroundStyle(Color.brand)
            }

            Text(pseudo.isEmpty ? "Ton pseudo" : pseudo)
                .font(.titleMd)
                .foregroundStyle(pseudo.isEmpty ? .secondary : .primary)
                .animation(.spring(duration: 0.2), value: pseudo)
        }
        .frame(maxWidth: .infinity)
        .padding(.top, Spacing.md)
    }

    // MARK: - Pseudo
    private var pseudoSection: some View {
        VStack(alignment: .leading, spacing: Spacing.xs) {
            SectionHeader(title: "Prénom ou pseudo")

            TextField("Ton prénom ou pseudo", text: $pseudo)
                .font(.bodyMd)
                .padding(Spacing.md)
                .background(Color.cardBg, in: RoundedRectangle(cornerRadius: Radius.md))
                .overlay(
                    RoundedRectangle(cornerRadius: Radius.md)
                        .stroke(
                            pseudo.isEmpty ? Color.clear : Color.brand.opacity(0.5),
                            lineWidth: 1.5
                        )
                )
                .padding(.horizontal, Spacing.md)
                .submitLabel(.done)
        }
    }

    // MARK: - Catégories
    private var categoriesSection: some View {
        VStack(alignment: .leading, spacing: Spacing.xs) {
            SectionHeader(
                title: "Catégories suivies",
                subtitle: "Au moins une requise"
            )

            VStack(spacing: 0) {
                ForEach(categories, id: \.id) { cat in
                    let isSelected = selectedCategories.contains(cat.id)

                    Button {
                        withAnimation(.spring(duration: 0.2)) {
                            if isSelected && selectedCategories.count > 1 {
                                selectedCategories.remove(cat.id)
                            } else if !isSelected {
                                selectedCategories.insert(cat.id)
                            }
                        }
                    } label: {
                        HStack(spacing: Spacing.md) {
                            Image(systemName: cat.icon)
                                .font(.system(size: 15, weight: .semibold))
                                .foregroundStyle(isSelected ? cat.color : .secondary)
                                .frame(width: 34, height: 34)
                                .background(
                                    isSelected
                                        ? cat.color.opacity(0.12)
                                        : Color.secondary.opacity(0.08),
                                    in: RoundedRectangle(cornerRadius: Radius.sm)
                                )

                            Text(cat.label)
                                .font(.bodyMd)
                                .foregroundStyle(isSelected ? .primary : .secondary)

                            Spacer()

                            Image(systemName: isSelected
                                  ? "checkmark.circle.fill"
                                  : "circle")
                                .font(.system(size: 22))
                                .foregroundStyle(
                                    isSelected ? cat.color : Color.secondary.opacity(0.3)
                                )
                        }
                        .padding(Spacing.sm)
                        .contentShape(Rectangle())
                    }
                    .buttonStyle(.plain)

                    if cat.id != categories.last?.id {
                        Divider().padding(.leading, 50)
                    }
                }
            }
            .background(Color.cardBg, in: RoundedRectangle(cornerRadius: Radius.lg))
            .padding(.horizontal, Spacing.md)
        }
    }

    // MARK: - Horaires journée
    private var scheduleSection: some View {
        VStack(alignment: .leading, spacing: Spacing.xs) {
            SectionHeader(
                title: "Horaires de la journée",
                subtitle: "Pour les rappels et le score"
            )

            VStack(spacing: 0) {
                HStack {
                    Image(systemName: "sunrise.fill")
                        .foregroundStyle(.orange)
                        .frame(width: 24)
                    Text("Début de journée")
                        .font(.bodyMd)
                    Spacer()
                    Picker("Début", selection: $dailyStartHour) {
                        ForEach(4..<13) { h in
                            Text("\(h)h00").tag(h)
                        }
                    }
                    .labelsHidden()
                }
                .padding(Spacing.md)

                Divider()

                HStack {
                    Image(systemName: "sunset.fill")
                        .foregroundStyle(.purple)
                        .frame(width: 24)
                    Text("Fin de journée")
                        .font(.bodyMd)
                    Spacer()
                    Picker("Fin", selection: $dailyEndHour) {
                        ForEach(18..<25) { h in
                            Text("\(h)h00").tag(h)
                        }
                    }
                    .labelsHidden()
                }
                .padding(Spacing.md)
            }
            .background(Color.cardBg, in: RoundedRectangle(cornerRadius: Radius.lg))
            .padding(.horizontal, Spacing.md)
        }
    }

    // MARK: - Notifications
    private var notificationsSection: some View {
        VStack(alignment: .leading, spacing: Spacing.xs) {
            SectionHeader(title: "Préférences")

            Toggle(isOn: $notificationsEnabled.animation()) {
                HStack(spacing: Spacing.md) {
                    Image(systemName: "bell.fill")
                        .font(.system(size: 14, weight: .semibold))
                        .foregroundStyle(.white)
                        .frame(width: 30, height: 30)
                        .background(Color.brand,
                                    in: RoundedRectangle(cornerRadius: 7))
                    Text("Notifications actives")
                        .font(.bodyMd)
                }
            }
            .tint(Color.brand)
            .padding(Spacing.md)
            .background(Color.cardBg, in: RoundedRectangle(cornerRadius: Radius.lg))
            .padding(.horizontal, Spacing.md)
        }
    }

    // MARK: - Save
    private func save() {
        guard let profile, isValid else { return }
        isSaving = true

        profile.pseudo                = pseudo.trimmingCharacters(in: .whitespaces)
        profile.activeCategories      = Array(selectedCategories)
        profile.notificationsEnabled  = notificationsEnabled
        profile.dailyStartHour        = dailyStartHour
        profile.dailyEndHour          = dailyEndHour

        try? modelContext.save()

        DispatchQueue.main.asyncAfter(deadline: .now() + 0.4) {
            isSaving = false
            dismiss()
        }
    }

    // MARK: - Prefill
    private func prefill() {
        guard let profile else { return }
        pseudo                = profile.pseudo
        selectedCategories    = Set(profile.activeCategories)
        notificationsEnabled  = profile.notificationsEnabled
        dailyStartHour        = profile.dailyStartHour
        dailyEndHour          = profile.dailyEndHour
    }
}

#Preview {
    ProfileEditView()
        .modelContainer(for: UserProfile.self, inMemory: true)
}
