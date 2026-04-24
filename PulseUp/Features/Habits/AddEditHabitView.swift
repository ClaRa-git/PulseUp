
import SwiftUI
import SwiftData

struct AddEditHabitView: View {
    @Environment(\.dismiss) private var dismiss
    let viewModel: HabitsViewModel
    var habitToEdit: Habit? = nil
    
    // Champs du formulaire
    @State private var name: String = ""
    @State private var selectedIcon: String = "checkmark.circle"
    @State private var selectedColorHex: String = "#4F8EF7"
    @State private var frequency: String = "daily"
    @State private var targetDays: [Int] = [1,2,3,4,5,6,7]
    @State private var hasReminder: Bool = false
    @State private var reminderTime: Date = Calendar.current.date(
        bySettingHour: 8, minute: 0, second: 0, of: Date()) ?? Date()
    
    private var isEditing: Bool { habitToEdit != nil }
    private var isFormValid: Bool { !name.trimmingCharacters(in: .whitespaces).isEmpty }
    
    // MARK: - Icônes disponibles
    private let availableIcons = [
        "checkmark.circle", "drop.fill", "book.fill", "brain.head.profile",
        "figure.walk", "moon.fill", "heart.fill", "flame.fill",
        "fork.knife", "dumbbell.fill", "bicycle", "leaf.fill",
        "music.note", "pencil", "cup.and.saucer.fill", "pills.fill"
    ]
    
    // MARK: - Couleurs disponibles
    private let availableColors = [
        "#4F8EF7", "#FF6B6B", "#4ECDC4", "#A78BFA",
        "#F59E0B", "#34D399", "#F97316", "#EC4899",
        "#6B7280", "#14B8A6", "#8B5CF6", "#EF4444"
    ]
    
    private let weekdays = ["Dim", "Lun", "Mar", "Mer", "Jeu", "Ven", "Sam"]
    
    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: Spacing.lg) {
                    
                    // Prévisualisation
                    previewCard
                    
                    // Nom
                    nameSection
                    
                    // Icône
                    iconSection
                    
                    // Couleur
                    colorSection
                    
                    // Fréquence
                    frequencySection
                    
                    // Rappel
                    reminderSection
                    
                    // Bouton sauvegarder
                    PrimaryButton(
                        label: isEditing ? "Enregistrer" : "Créer l'habitude",
                        icon: "checkmark",
                        color: Color(hex: selectedColorHex)
                    ) {
                        save()
                    }
                    .disabled(!isFormValid)
                    .opacity(isFormValid ? 1 : 0.5)
                    .padding(.top, Spacing.sm)
                }
                .padding(.bottom, Spacing.xl)
            }
            .background(Color.appBg)
            .navigationTitle(isEditing ? "Modifier l'habitude" : "Nouvelle habitude")
#if os(iOS)
            .navigationBarTitleDisplayMode(.inline)
#endif
            .toolbar {
#if os(iOS)
                ToolbarItem(placement: .topBarLeading) {
                    Button("Annuler") { dismiss() }
                        .foregroundStyle(.secondary)
                }
#else
                ToolbarItem {
                    Button("Annuler") { dismiss() }
                        .foregroundStyle(.secondary)
                }
#endif
            }
            .onAppear { prefillIfEditing() }
        }
    }
    
    // MARK: - Preview Card
    private var previewCard: some View {
        HStack(spacing: Spacing.md) {
            Image(systemName: selectedIcon)
                .font(.system(size: 22, weight: .semibold))
                .foregroundStyle(Color(hex: selectedColorHex))
                .frame(width: 48, height: 48)
                .background(Color(hex: selectedColorHex).opacity(0.15),
                            in: RoundedRectangle(cornerRadius: Radius.md))
            
            VStack(alignment: .leading, spacing: 2) {
                Text(name.isEmpty ? "Nom de l'habitude" : name)
                    .font(.titleMd)
                    .foregroundStyle(name.isEmpty ? .secondary : .primary)
                Text(frequencyLabel)
                    .font(.labelMd)
                    .foregroundStyle(.secondary)
            }
            
            Spacer()
        }
        .padding(Spacing.md)
        .background(Color.cardBg, in: RoundedRectangle(cornerRadius: Radius.lg))
        .padding(.horizontal, Spacing.md)
    }
    
    // MARK: - Nom
    private var nameSection: some View {
        VStack(alignment: .leading, spacing: Spacing.xs) {
            SectionHeader(title: "Nom")
            TextField("Ex: Boire 2L d'eau", text: $name)
                .font(.bodyMd)
                .padding(Spacing.md)
                .background(Color.cardBg, in: RoundedRectangle(cornerRadius: Radius.md))
                .padding(.horizontal, Spacing.md)
        }
    }
    
    // MARK: - Icône
    private var iconSection: some View {
        VStack(alignment: .leading, spacing: Spacing.xs) {
            SectionHeader(title: "Icône")
            LazyVGrid(columns: Array(repeating: GridItem(.flexible()), count: 8), spacing: Spacing.sm) {
                ForEach(availableIcons, id: \.self) { icon in
                    Button {
                        selectedIcon = icon
                    } label: {
                        Image(systemName: icon)
                            .font(.system(size: 20))
                            .foregroundStyle(selectedIcon == icon ? Color(hex: selectedColorHex) : .secondary)
                            .frame(width: 38, height: 38)
                            .background(
                                selectedIcon == icon
                                ? Color(hex: selectedColorHex).opacity(0.15)
                                : Color.cardBg,
                                in: RoundedRectangle(cornerRadius: Radius.sm)
                            )
                            .overlay(
                                RoundedRectangle(cornerRadius: Radius.sm)
                                    .stroke(selectedIcon == icon ? Color(hex: selectedColorHex) : .clear, lineWidth: 2)
                            )
                    }
                }
            }
            .padding(.horizontal, Spacing.md)
        }
    }
    
    // MARK: - Couleur
    private var colorSection: some View {
        VStack(alignment: .leading, spacing: Spacing.xs) {
            SectionHeader(title: "Couleur")
            LazyVGrid(columns: Array(repeating: GridItem(.flexible()), count: 6), spacing: Spacing.sm) {
                ForEach(availableColors, id: \.self) { hex in
                    Button {
                        selectedColorHex = hex
                    } label: {
                        Circle()
                            .fill(Color(hex: hex))
                            .frame(width: 38, height: 38)
                            .overlay(
                                Circle()
                                    .stroke(.white, lineWidth: selectedColorHex == hex ? 3 : 0)
                                    .padding(3)
                            )
                            .overlay(
                                Circle()
                                    .stroke(Color(hex: hex), lineWidth: selectedColorHex == hex ? 2 : 0)
                            )
                    }
                }
            }
            .padding(.horizontal, Spacing.md)
        }
    }
    
    // MARK: - Fréquence
    private var frequencySection: some View {
        VStack(alignment: .leading, spacing: Spacing.sm) {
            SectionHeader(title: "Fréquence")
            
            VStack(spacing: Spacing.xs) {
                frequencyOption(label: "Tous les jours", value: "daily")
                frequencyOption(label: "Jours de semaine (lun-ven)", value: "weekdays")
                frequencyOption(label: "Week-end", value: "weekends")
                frequencyOption(label: "Personnalisé", value: "custom")
            }
            .padding(Spacing.sm)
            .background(Color.cardBg, in: RoundedRectangle(cornerRadius: Radius.lg))
            .padding(.horizontal, Spacing.md)
            
            // Sélecteur jours personnalisé
            if frequency == "custom" {
                HStack(spacing: Spacing.xs) {
                    ForEach(1...7, id: \.self) { day in
                        let label = weekdays[day - 1]
                        let isSelected = targetDays.contains(day)
                        Button {
                            if isSelected {
                                targetDays.removeAll { $0 == day }
                            } else {
                                targetDays.append(day)
                            }
                        } label: {
                            Text(label)
                                .font(.labelSm)
                                .foregroundStyle(isSelected ? .white : .secondary)
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, Spacing.xs)
                                .background(
                                    isSelected ? Color(hex: selectedColorHex) : Color.cardBg,
                                    in: RoundedRectangle(cornerRadius: Radius.sm)
                                )
                        }
                    }
                }
                .padding(.horizontal, Spacing.md)
                .transition(.opacity.combined(with: .move(edge: .top)))
                .animation(.spring(duration: 0.3), value: frequency)
            }
        }
    }
    
    private func frequencyOption(label: String, value: String) -> some View {
        Button {
            frequency = value
            applyFrequencyPreset(value)
        } label: {
            HStack {
                Text(label)
                    .font(.bodyMd)
                    .foregroundStyle(.primary)
                Spacer()
                if frequency == value {
                    Image(systemName: "checkmark")
                        .font(.titleSm)
                        .foregroundStyle(Color(hex: selectedColorHex))
                }
            }
            .padding(Spacing.sm)
        }
    }
    
    // MARK: - Rappel
    private var reminderSection: some View {
        VStack(alignment: .leading, spacing: Spacing.xs) {
            SectionHeader(title: "Rappel")
            
            VStack(spacing: Spacing.xs) {
                Toggle("Activer un rappel", isOn: $hasReminder.animation())
                    .font(.bodyMd)
                    .tint(Color(hex: selectedColorHex))
                    .padding(Spacing.md)
                
                if hasReminder {
                    Divider()
                    DatePicker("Heure du rappel", selection: $reminderTime, displayedComponents: .hourAndMinute)
                        .font(.bodyMd)
                        .padding(Spacing.md)
                        .transition(.opacity.combined(with: .move(edge: .top)))
                }
            }
            .background(Color.cardBg, in: RoundedRectangle(cornerRadius: Radius.lg))
            .padding(.horizontal, Spacing.md)
        }
    }
    
    // MARK: - Actions
    private func save() {
        let reminder = hasReminder ? reminderTime : nil
        let trimmedName = name.trimmingCharacters(in: .whitespaces)
        
        if let habit = habitToEdit {
            viewModel.updateHabit(
                habit,
                name: trimmedName,
                icon: selectedIcon,
                colorHex: selectedColorHex,
                frequency: frequency,
                targetDays: targetDays,
                reminderTime: reminder
            )
        } else {
            viewModel.addHabit(
                name: trimmedName,
                icon: selectedIcon,
                colorHex: selectedColorHex,
                frequency: frequency,
                targetDays: targetDays,
                reminderTime: reminder
            )
        }
        dismiss()
    }
    
    private func prefillIfEditing() {
        guard let habit = habitToEdit else { return }
        name = habit.name
        selectedIcon = habit.icon
        selectedColorHex = habit.colorHex
        frequency = habit.frequency
        targetDays = habit.targetDays
        if let reminder = habit.reminderTime {
            hasReminder = true
            reminderTime = reminder
        }
    }
    
    private func applyFrequencyPreset(_ value: String) {
        switch value {
        case "daily":    targetDays = [1,2,3,4,5,6,7]
        case "weekdays": targetDays = [2,3,4,5,6]
        case "weekends": targetDays = [1,7]
        default: break
        }
    }
    
    private var frequencyLabel: String {
        switch frequency {
        case "daily":    return "Tous les jours"
        case "weekdays": return "Lun – Ven"
        case "weekends": return "Week-end"
        case "custom":   return "\(targetDays.count) jours par semaine"
        default:         return ""
        }
    }
}

#Preview {
    AddEditHabitView(viewModel: HabitsViewModel(modelContext: try! ModelContainer(for: Habit.self, HabitLog.self).mainContext))
}
