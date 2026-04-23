
import SwiftUI
import SwiftData

struct ProfileSetupView: View {
    @Environment(\.modelContext) private var modelContext
    var onComplete: () -> Void

    @State private var pseudo: String = ""
    @State private var selectedCategories: Set<String> = ["habits", "workout", "sleep", "productivity"]
    @State private var isSaving = false
    @FocusState private var isTextFieldFocused: Bool

    private var isValid: Bool {
        !pseudo.trimmingCharacters(in: .whitespaces).isEmpty && !selectedCategories.isEmpty
    }

    private let categories: [(id: String, label: String, icon: String, color: Color)] = [
        ("habits",       "Habitudes",     "checkmark.circle.fill", .habitColor),
        ("workout",      "Sport",         "figure.run",            .workoutColor),
        ("sleep",        "Sommeil",       "moon.fill",             .sleepColor),
        ("productivity", "Productivité",  "brain",                 .productivityColor),
        ("energy",       "Énergie",       "bolt.fill",             .energyColor),
    ]

    var body: some View {
        ScrollView {
            VStack(spacing: Spacing.lg) {

                // Header
                header

                // Champ pseudo
                pseudoSection

                // Sélection catégories
                categoriesSection

                Spacer(minLength: Spacing.xl)

                // Bouton créer profil
                PrimaryButton(
                    label: "Créer mon profil",
                    icon: "arrow.right",
                    isLoading: isSaving
                ) {
                    saveProfile()
                }
                .scrollBounceBehavior(.always)
                .background(Color.appBg)
                .disabled(!isValid)
                .opacity(isValid ? 1 : 0.5)
                .animation(.easeInOut(duration: 0.2), value: isValid)

                Text("Tu pourras modifier ces paramètres dans les réglages.")
                    .font(.labelSm)
                    .foregroundStyle(.secondary)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, Spacing.xl)
                    .padding(.bottom, Spacing.xxl)
            }
            .padding(.vertical, Spacing.lg)
        }
        .background(Color.appBg)
        .onTapGesture { isTextFieldFocused = false }
    }

    // MARK: - Header
    private var header: some View {
        VStack(spacing: Spacing.md) {
            Image(systemName: "person.circle.fill")
                .font(.system(size: 56))
                .foregroundStyle(Color.brand)

            VStack(spacing: Spacing.xs) {
                Text("Crée ton profil")
                    .font(.displayMedium)
                    .foregroundStyle(.primary)

                Text("Personnalise PulseUp selon tes objectifs")
                    .font(.bodySm)
                    .foregroundStyle(.secondary)
            }
        }
        .padding(.top, Spacing.md)
    }

    // MARK: - Pseudo
    private var pseudoSection: some View {
        VStack(alignment: .leading, spacing: Spacing.xs) {
            SectionHeader(title: "Comment tu t'appelles ?")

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
                .focused($isTextFieldFocused)
                .submitLabel(.done)
                .onSubmit { isTextFieldFocused = false }
        }
    }

    // MARK: - Catégories
    private var categoriesSection: some View {
        VStack(alignment: .leading, spacing: Spacing.sm) {
            SectionHeader(
                title: "Que veux-tu suivre ?",
                subtitle: "Sélectionne au moins une catégorie"
            )

            VStack(spacing: Spacing.xs) {
                ForEach(categories, id: \.id) { category in
                    categoryToggleRow(category)
                }
            }
            .padding(Spacing.sm)
            .background(Color.cardBg, in: RoundedRectangle(cornerRadius: Radius.lg))
            .padding(.horizontal, Spacing.md)
        }
    }

    private func categoryToggleRow(
        _ category: (id: String, label: String, icon: String, color: Color)
    ) -> some View {
        let isSelected = selectedCategories.contains(category.id)

        return Button {
            withAnimation(.spring(duration: 0.25)) {
                if isSelected {
                    // Garder au moins 1 catégorie active
                    if selectedCategories.count > 1 {
                        selectedCategories.remove(category.id)
                    }
                } else {
                    selectedCategories.insert(category.id)
                }
            }
        } label: {
            HStack(spacing: Spacing.md) {
                // Icône
                Image(systemName: category.icon)
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundStyle(isSelected ? category.color : .secondary)
                    .frame(width: 36, height: 36)
                    .background(
                        isSelected ? category.color.opacity(0.12) : Color.secondary.opacity(0.08),
                        in: RoundedRectangle(cornerRadius: Radius.sm)
                    )

                Text(category.label)
                    .font(.bodyMd)
                    .foregroundStyle(isSelected ? .primary : .secondary)

                Spacer()

                // Checkbox
                Image(systemName: isSelected ? "checkmark.circle.fill" : "circle")
                    .font(.system(size: 22))
                    .foregroundStyle(isSelected ? category.color : Color.secondary.opacity(0.3))
                    .scaleEffect(isSelected ? 1.0 : 0.9)
                    .animation(.spring(duration: 0.2), value: isSelected)
            }
            .padding(Spacing.sm)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }

    // MARK: - Sauvegarde
    private func saveProfile() {
        guard isValid else { return }
        isSaving = true

        let profile = UserProfile(pseudo: pseudo.trimmingCharacters(in: .whitespaces))
        profile.activeCategories = Array(selectedCategories)
        modelContext.insert(profile)

        try? modelContext.save()

        DispatchQueue.main.asyncAfter(deadline: .now() + 0.4) {
            isSaving = false
            withAnimation(.spring(duration: 0.4)) {
                onComplete()
            }
        }
    }
}

#Preview {
    ProfileSetupView(onComplete: {})
        .modelContainer(for: UserProfile.self, inMemory: true)
}
