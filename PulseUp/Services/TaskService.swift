import Foundation
import SwiftData

// MARK: - TaskService
/// Logique métier tâches de productivité.
/// Inclus ici car ScoreService en dépend dès le Sprint 4.
final class TaskService {

    private let context: ModelContext

    init(context: ModelContext) {
        self.context = context
    }

    // MARK: - CRUD

    @discardableResult
    func createTask(
        title: String,
        date: Date = .now,
        priority: Int = 2
    ) -> TaskEntry {
        let task = TaskEntry(date: date, title: title, priority: priority)
        context.insert(task)
        save()
        return task
    }

    func updateTask(_ task: TaskEntry, title: String? = nil, priority: Int? = nil) {
        if let title    { task.title    = title }
        if let priority { task.priority = priority }
        save()
    }

    func deleteTask(_ task: TaskEntry) {
        context.delete(task)
        save()
    }

    // MARK: - Complétion

    func completeTask(_ task: TaskEntry) {
        task.isCompleted  = true
        task.completedAt  = Date()
        save()
    }

    func uncompleteTask(_ task: TaskEntry) {
        task.isCompleted = false
        task.completedAt = nil
        save()
    }

    // MARK: - Fetch

    func fetchTasks(for date: Date) throws -> [TaskEntry] {
        let startOfDay = Calendar.current.startOfDay(for: date)
        let descriptor = FetchDescriptor<TaskEntry>(
            predicate: #Predicate { $0.date == startOfDay },
            sortBy: [SortDescriptor(\.priority, order: .reverse)]
        )
        return try context.fetch(descriptor)
    }

    func fetchAllTasks() throws -> [TaskEntry] {
        let descriptor = FetchDescriptor<TaskEntry>(
            sortBy: [SortDescriptor(\.date, order: .reverse)]
        )
        return try context.fetch(descriptor)
    }

    // MARK: - Score (utilisé par ScoreService)

    /// Score productivité (0-100). Neutre 50 si aucune tâche créée.
    func productivityScore(for date: Date) throws -> Int {
        let tasks = try fetchTasks(for: date)
        guard !tasks.isEmpty else { return 50 }
        let completed = tasks.filter(\.isCompleted).count
        return Int((Double(completed) / Double(tasks.count)) * 100)
    }

    // MARK: - Private

    private func save() {
        do {
            try context.save()
        } catch {
            print("[TaskService] Save error: \(error)")
        }
    }
}
