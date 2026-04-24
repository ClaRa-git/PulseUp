import SwiftUI
import SwiftData

struct AddTaskView: View {
    @Environment(\.dismiss) private var dismiss
    let viewModel: TasksViewModel
    var taskToEdit: TaskEntry? = nil

    @State private var title: String = ""
    @State private var priority: Int = 2
    @FocusState private var isFocused: Bool

    private var isEditing: Bool { taskToEdit != nil }
    private var isValid: Bool {
        !title.trimmingCharacters(in: .whitespaces).isEmpty
    }

    private let priorities: [(value: Int, label: String,
                              icon: String, color: Color)] = [
        (1, "Basse",   "arrow.down.circle", .secondary),
        (2, "Moyenne", "minus.circle",      .productivityColor),
        (3, "Haute",   "arrow.up.circle",   .scoreLow)
    ]

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: Spacing.lg) {

                    // Champ titre
                    titleSection

                    // Priorité
                    prioritySection

                    // Bouton
                    PrimaryButton(
                        label: isEditing ? "Enregistrer" : "Ajouter",
                        icon: "checkmark",
                        color: .productivityColor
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
            .navigationTitle(isEditing ? "Modifier" : "Nouvelle tâche")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button("Annuler") { dismiss() }
                        .foregroundStyle(.secondary)
                }
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Ajouter") { save() }
                        .font(.titleSm)
                        .foregroundStyle(isValid ? Color.productivityColor : .secondary)
                        .disabled(!isValid)
                }
            }
            .onAppear {
                prefill()
                isFocused = true
            }
        }
    }

    // MARK: - Titre
    private var titleSection: some View {
        VStack(alignment: .leading, spacing: Spacing.xs) {
            SectionHeader(title: "Tâche")

            TextField("Décris ton objectif…", text: $title, axis: .vertical)
                .font(.bodyMd)
                .lineLimit(3, reservesSpace: true)
                .focused($isFocused)
                .padding(Spacing.md)
                .background(Color.cardBg,
                            in: RoundedRectangle(cornerRadius: Radius.md))
                .overlay(
                    RoundedRectangle(cornerRadius: Radius.md)
                        .stroke(
                            isFocused
                                ? Color.productivityColor.opacity(0.5)
                                : Color.clear,
                            lineWidth: 1.5
                        )
                )
                .padding(.horizontal, Spacing.md)
                .submitLabel(.done)
                .onSubmit { if isValid { save() } }
        }
    }

    // MARK: - Priorité
    private var prioritySection: some View {
        VStack(alignment: .leading, spacing: Spacing.xs) {
            SectionHeader(title: "Priorité")

            HStack(spacing: Spacing.sm) {
                ForEach(priorities, id: \.value) { item in
                    Button {
                        withAnimation(.spring(duration: 0.2)) {
                            priority = item.value
                        }
                    } label: {
                        HStack(spacing: Spacing.xs) {
                            Image(systemName: item.icon)
                                .font(.system(size: 14))
                            Text(item.label)
                                .font(.labelMd)
                        }
                        .foregroundStyle(
                            priority == item.value ? item.color : .secondary
                        )
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, Spacing.sm)
                        .background(
                            priority == item.value
                                ? item.color.opacity(0.12)
                                : Color.cardBg,
                            in: RoundedRectangle(cornerRadius: Radius.md)
                        )
                        .overlay(
                            RoundedRectangle(cornerRadius: Radius.md)
                                .stroke(
                                    priority == item.value
                                        ? item.color
                                        : Color.clear,
                                    lineWidth: 1.5
                                )
                        )
                    }
                    .buttonStyle(.plain)
                }
            }
            .padding(.horizontal, Spacing.md)
        }
    }

    // MARK: - Save
    private func save() {
        guard isValid else { return }
        let text = title.trimmingCharacters(in: .whitespaces)

        if let task = taskToEdit {
            viewModel.updateTask(task, title: text, priority: priority)
        } else {
            viewModel.addTask(title: text, priority: priority)
        }
        dismiss()
    }

    private func prefill() {
        guard let task = taskToEdit else { return }
        title    = task.title
        priority = task.priority
    }
}

struct AddTaskView_Previews: PreviewProvider {
    static var previews: some View {
        AddTaskView(
            viewModel: TasksViewModel(
                taskService: TaskService(
                    context: try! ModelContainer(
                        for: TaskEntry.self
                    ).mainContext
                )
            )
        )
    }
}
