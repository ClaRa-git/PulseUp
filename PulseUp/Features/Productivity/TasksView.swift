import SwiftUI
import SwiftData

struct TasksView: View {
    @Environment(\.modelContext) private var modelContext
    @State private var viewModel: TasksViewModel?
    @State private var showAddTask = false

    private var vm: TasksViewModel {
        viewModel ?? TasksViewModel(taskService: TaskService(context: modelContext))
    }

    var body: some View {
        NavigationStack {
            Group {
                if vm.isLoading {
                    ProgressView("Chargement…")
                        .frame(maxWidth: .infinity, maxHeight: .infinity)
                } else {
                    taskListView
                }
            }
            .navigationTitle("Aujourd'hui")
            .navigationBarTitleDisplayMode(.large)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        showAddTask = true
                    } label: {
                        Image(systemName: "plus.circle.fill")
                            .font(.titleMd)
                            .foregroundStyle(Color.productivityColor)
                    }
                }

                ToolbarItem(placement: .topBarLeading) {
                    DatePicker(
                        "",
                        selection: Binding(
                            get: { vm.selectedDate },
                            set: { vm.selectedDate = $0; vm.loadTasks() }
                        ),
                        displayedComponents: .date
                    )
                    .labelsHidden()
                }
            }
            .sheet(isPresented: $showAddTask) {
                AddTaskView(viewModel: vm)
            }
            .onAppear {
                if viewModel == nil {
                    let newVM = TasksViewModel(
                        taskService: TaskService(context: modelContext)
                    )
                    viewModel = newVM
                    newVM.loadTasks()
                }
            }
        }
    }

    // MARK: - Liste
    private var taskListView: some View {
        ScrollView {
            VStack(spacing: Spacing.lg) {

                // Progression du jour
                if vm.totalCount > 0 {
                    progressHeader
                }

                // Tâches
                if vm.sortedTasks.isEmpty {
                    emptyStateView
                } else {
                    taskSection
                }
            }
            .padding(.bottom, Spacing.xl)
        }
        .background(Color.appBg)
    }

    // MARK: - En-tête progression
    private var progressHeader: some View {
        VStack(spacing: Spacing.sm) {
            HStack {
                VStack(alignment: .leading, spacing: Spacing.xxs) {
                    Text("\(vm.completedCount) sur \(vm.totalCount)")
                        .font(.titleLg)
                    Text("tâches complétées")
                        .font(.bodySm)
                        .foregroundStyle(.secondary)
                }
                Spacer()
                Text("\(Int(Double(vm.completedCount) / Double(vm.totalCount) * 100))%")
                    .font(.displayMedium)
                    .foregroundStyle(Color.scoreColor(
                        for: Int(Double(vm.completedCount) / Double(vm.totalCount) * 100)
                    ))
            }

            GeometryReader { geo in
                ZStack(alignment: .leading) {
                    RoundedRectangle(cornerRadius: Radius.full)
                        .fill(Color.productivityColor.opacity(0.15))
                        .frame(height: 8)
                    RoundedRectangle(cornerRadius: Radius.full)
                        .fill(Color.productivityColor)
                        .frame(
                            width: geo.size.width * Double(vm.completedCount) / Double(vm.totalCount),
                            height: 8
                        )
                        .animation(.spring(duration: 0.6), value: vm.completedCount)
                }
            }
            .frame(height: 8)
        }
        .padding(Spacing.md)
        .background(Color.cardBg, in: RoundedRectangle(cornerRadius: Radius.lg))
        .padding(.horizontal, Spacing.md)
        .padding(.top, Spacing.sm)
    }

    // MARK: - Section tâches
    private var taskSection: some View {
        VStack(spacing: 0) {
            ForEach(vm.sortedTasks) { task in
                TaskRow(task: task, viewModel: vm)
                if task.id != vm.sortedTasks.last?.id {
                    Divider().padding(.leading, 56)
                }
            }
        }
        .background(Color.cardBg, in: RoundedRectangle(cornerRadius: Radius.lg))
        .padding(.horizontal, Spacing.md)
    }

    // MARK: - Empty state
    private var emptyStateView: some View {
        VStack(spacing: Spacing.lg) {
            Image(systemName: "checkmark.square.fill")
                .font(.system(size: 64))
                .foregroundStyle(Color.productivityColor.opacity(0.4))

            Text("Aucune tâche")
                .font(.titleLg)

            Text("Ajoute tes objectifs du jour\npour suivre ta productivité.")
                .font(.bodySm)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)

            PrimaryButton(
                label: "Ajouter une tâche",
                icon: "plus",
                color: .productivityColor
            ) {
                showAddTask = true
            }
        }
        .frame(maxWidth: .infinity)
        .padding(.top, Spacing.xxl)
    }
}

// MARK: - Ligne tâche
struct TaskRow: View {
    let task: TaskEntry
    let viewModel: TasksViewModel

    @State private var showEdit = false
    @State private var isAnimating = false

    private var priorityColor: Color {
        switch task.priority {
        case 3: return .scoreLow
        case 2: return .productivityColor
        default: return .secondary
        }
    }

    private var priorityLabel: String {
        switch task.priority {
        case 3: return "Haute"
        case 2: return "Moyenne"
        default: return "Basse"
        }
    }

    var body: some View {
        HStack(spacing: Spacing.md) {

            // Checkbox
            Button {
                withAnimation(.spring(duration: 0.3, bounce: 0.4)) {
                    isAnimating = true
                    viewModel.toggleCompletion(for: task)
                }
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
                    isAnimating = false
                }
            } label: {
                Image(systemName: task.isCompleted
                      ? "checkmark.circle.fill"
                      : "circle")
                    .font(.system(size: 26))
                    .foregroundStyle(
                        task.isCompleted
                            ? Color.productivityColor
                            : Color.secondary.opacity(0.4)
                    )
                    .scaleEffect(isAnimating ? 1.3 : 1.0)
            }

            // Contenu
            VStack(alignment: .leading, spacing: 2) {
                Text(task.title)
                    .font(.bodyMd)
                    .foregroundStyle(task.isCompleted ? .secondary : .primary)
                    .strikethrough(task.isCompleted, color: .secondary)
                    .lineLimit(2)

                // Badge priorité
                Text(priorityLabel)
                    .font(.labelSm)
                    .foregroundStyle(priorityColor)
                    .padding(.horizontal, Spacing.xs)
                    .padding(.vertical, 2)
                    .background(
                        priorityColor.opacity(0.12),
                        in: RoundedRectangle(cornerRadius: Radius.full)
                    )
            }

            Spacer()

            // Heure de complétion
            if let completedAt = task.completedAt {
                Text(completedAt.formatted(date: .omitted, time: .shortened))
                    .font(.labelSm)
                    .foregroundStyle(.secondary)
            }
        }
        .padding(Spacing.md)
        .contentShape(Rectangle())
        .sheet(isPresented: $showEdit) {
            AddTaskView(viewModel: viewModel, taskToEdit: task)
        }
        .contextMenu {
            Button {
                showEdit = true
            } label: {
                Label("Modifier", systemImage: "pencil")
            }
            Button(role: .destructive) {
                viewModel.deleteTask(task)
            } label: {
                Label("Supprimer", systemImage: "trash")
            }
        }
    }
}

#Preview {
    TasksView()
        .modelContainer(for: [TaskEntry.self], inMemory: true)
}
