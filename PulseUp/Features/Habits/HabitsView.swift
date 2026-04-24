import SwiftUI
import SwiftData

struct HabitsView: View {
    @Environment(\.modelContext) private var modelContext
    @State private var viewModel: HabitsViewModel?

    private var vm: HabitsViewModel {
        viewModel ?? HabitsViewModel(modelContext: modelContext)
    }

    var body: some View {
        NavigationStack {
            Group {
                if vm.isLoading {
                    ProgressView("Chargement…")
                        .frame(maxWidth: .infinity, maxHeight: .infinity)
                } else if vm.habitsForToday.isEmpty {
                    emptyStateView
                } else {
                    habitListView
                }
            }
            .navigationTitle("Habitudes")
            .navigationBarTitleDisplayMode(.large)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        vm.showAddHabit = true
                    } label: {
                        Image(systemName: "plus.circle.fill")
                            .font(.titleMd)
                            .foregroundStyle(Color.brand)
                    }
                }
            }
            .sheet(isPresented: Binding(
                get: { vm.showAddHabit },
                set: { vm.showAddHabit = $0 }
            )) {
                AddEditHabitView(viewModel: vm)
            }
            .sheet(item: Binding(
                get: { vm.habitToEdit },
                set: { vm.habitToEdit = $0 }
            )) { habit in
                AddEditHabitView(viewModel: vm, habitToEdit: habit)
            }
            .onAppear {
                if viewModel == nil {
                    let newVM = HabitsViewModel(modelContext: modelContext)
                    viewModel = newVM
                    newVM.loadHabits()
                }
            }
        }
    }

    // MARK: - Liste
    private var habitListView: some View {
        ScrollView {
            VStack(spacing: Spacing.lg) {
                progressHeader
                if !vm.pendingToday.isEmpty {
                    habitSection(title: "À faire", habits: vm.pendingToday)
                }
                if !vm.completedToday.isEmpty {
                    habitSection(title: "Complétées ✓", habits: vm.completedToday, isCompleted: true)
                }
            }
            .padding(.bottom, Spacing.xl)
        }
        .background(Color.appBg)
    }

    // MARK: - Progression
    private var progressHeader: some View {
        VStack(spacing: Spacing.sm) {
            HStack {
                VStack(alignment: .leading, spacing: Spacing.xxs) {
                    Text("\(vm.completedToday.count) sur \(vm.habitsForToday.count)")
                        .font(.titleLg)
                        .foregroundStyle(.primary)
                    Text("habitudes complétées")
                        .font(.bodySm)
                        .foregroundStyle(.secondary)
                }
                Spacer()
                Text("\(Int(vm.completionRate * 100))%")
                    .font(.displayMedium)
                    .foregroundStyle(Color.scoreColor(for: Int(vm.completionRate * 100)))
            }

            GeometryReader { geo in
                ZStack(alignment: .leading) {
                    RoundedRectangle(cornerRadius: Radius.full)
                        .fill(Color.habitColor.opacity(0.15))
                        .frame(height: 8)
                    RoundedRectangle(cornerRadius: Radius.full)
                        .fill(Color.habitColor)
                        .frame(width: geo.size.width * vm.completionRate, height: 8)
                        .animation(.spring(duration: 0.6), value: vm.completionRate)
                }
            }
            .frame(height: 8)
        }
        .padding(Spacing.md)
        .background(Color.cardBg, in: RoundedRectangle(cornerRadius: Radius.lg))
        .padding(.horizontal, Spacing.md)
        .padding(.top, Spacing.sm)
    }

    // MARK: - Section
    private func habitSection(title: String, habits: [Habit],
                              isCompleted: Bool = false) -> some View {
        VStack(spacing: Spacing.sm) {
            SectionHeader(title: title)

            List {
                ForEach(habits) { habit in
                    HabitRow(habit: habit, isCompleted: isCompleted, viewModel: vm)
                        .listRowInsets(EdgeInsets())
                        .listRowBackground(Color.cardBg)
                        .swipeActions(edge: .trailing, allowsFullSwipe: true) {
                            Button(role: .destructive) {
                                vm.deleteHabit(habit)
                            } label: {
                                Label("Supprimer", systemImage: "trash")
                            }

                            Button {
                                vm.archiveHabit(habit)
                            } label: {
                                Label("Archiver", systemImage: "archivebox")
                            }
                            .tint(.orange)
                        }
                        .swipeActions(edge: .leading) {
                            Button {
                                vm.habitToEdit = habit
                            } label: {
                                Label("Modifier", systemImage: "pencil")
                            }
                            .tint(Color.brand)
                        }
                }
            }
            .listStyle(.plain)
            .scrollDisabled(true)
            .frame(height: CGFloat(habits.count) * 74)
            .background(Color.cardBg, in: RoundedRectangle(cornerRadius: Radius.lg))
            .clipShape(RoundedRectangle(cornerRadius: Radius.lg))
            .padding(.horizontal, Spacing.md)
        }
    }
    // MARK: - Empty state
    private var emptyStateView: some View {
        VStack(spacing: Spacing.lg) {
            Image(systemName: "checkmark.circle.dashed")
                .font(.system(size: 64))
                .foregroundStyle(Color.habitColor.opacity(0.5))
            Text("Aucune habitude")
                .font(.titleLg)
                .foregroundStyle(.primary)
            Text("Crée ta première habitude\npour commencer à progresser.")
                .font(.bodySm)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
            PrimaryButton(label: "Créer une habitude", icon: "plus") {
                vm.showAddHabit = true
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Color.appBg)
    }
}

// MARK: - HabitRow
struct HabitRow: View {
    let habit: Habit
    let isCompleted: Bool
    let viewModel: HabitsViewModel

    @State private var isAnimating = false
    @State private var streak: Int = 0

    var body: some View {
        HStack(spacing: Spacing.md) {

            Image(systemName: habit.icon)
                .font(.system(size: 18, weight: .semibold))
                .foregroundStyle(Color(hex: habit.colorHex))
                .frame(width: 42, height: 42)
                .background(Color(hex: habit.colorHex).opacity(0.12),
                            in: RoundedRectangle(cornerRadius: Radius.sm))

            VStack(alignment: .leading, spacing: 2) {
                Text(habit.name)
                    .font(.bodyMd)
                    .foregroundStyle(isCompleted ? .secondary : .primary)
                    .strikethrough(isCompleted, color: .secondary)

                if streak > 0 {
                    Label("\(streak) jour\(streak > 1 ? "s" : "")",
                          systemImage: "flame.fill")
                        .font(.labelSm)
                        .foregroundStyle(.orange)
                }
            }

            Spacer()

            Button {
                withAnimation(.spring(duration: 0.3, bounce: 0.4)) {
                    isAnimating = true
                    viewModel.toggleCompletion(for: habit)
                }
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
                    isAnimating = false
                }
            } label: {
                Image(systemName: isCompleted ? "checkmark.circle.fill" : "circle")
                    .font(.system(size: 26))
                    .foregroundStyle(
                        isCompleted
                            ? Color(hex: habit.colorHex)
                            : Color.secondary.opacity(0.4)
                    )
                    .scaleEffect(isAnimating ? 1.3 : 1.0)
            }
        }
        .padding(Spacing.md)
        .contentShape(Rectangle())
        .onAppear {
            Task { @MainActor in
                streak = viewModel.currentStreak(for: habit)
            }
        }
        .contextMenu {
            Button {
                viewModel.habitToEdit = habit
            } label: {
                Label("Modifier", systemImage: "pencil")
            }

            Button(role: .destructive) {
                viewModel.archiveHabit(habit)
            } label: {
                Label("Archiver", systemImage: "archivebox")
            }

            // ← AJOUTE CE BOUTON
            Button(role: .destructive) {
                viewModel.deleteHabit(habit)
            } label: {
                Label("Supprimer", systemImage: "trash")
            }
        }
    }
}

#Preview {
    HabitsView()
        .modelContainer(for: [Habit.self, HabitLog.self], inMemory: true)
}
