import Foundation
import SwiftData

// MARK: - TaskViewModel
@Observable
final class TasksViewModel {

    var tasks:        [TaskEntry] = []
    var isLoading:    Bool        = false
    var errorMessage: String?     = nil
    var selectedDate: Date        = .now

    // Tri par priorité décroissante, tâches complètes en bas
    var sortedTasks: [TaskEntry] {
        tasks.sorted {
            if $0.isCompleted != $1.isCompleted { return !$0.isCompleted }
            return $0.priority > $1.priority
        }
    }

    var completedCount: Int { tasks.filter(\.isCompleted).count }
    var totalCount:     Int { tasks.count }

    private let taskService: TaskService

    init(taskService: TaskService) {
        self.taskService = taskService
    }

    // MARK: - Intents

    func loadTasks() {
        isLoading = true
        do {
            tasks = try taskService.fetchTasks(for: selectedDate)
        } catch {
            errorMessage = "Impossible de charger les tâches."
        }
        isLoading = false
    }

    func addTask(title: String, priority: Int = 2) {
        taskService.createTask(title: title, date: selectedDate, priority: priority)
        loadTasks()
    }

    func toggleCompletion(for task: TaskEntry) {
        if task.isCompleted {
            taskService.uncompleteTask(task)
        } else {
            taskService.completeTask(task)
        }
        loadTasks()
    }

    func updateTask(_ task: TaskEntry, title: String, priority: Int) {
        taskService.updateTask(task, title: title, priority: priority)
        loadTasks()
    }

    func deleteTask(_ task: TaskEntry) {
        taskService.deleteTask(task)
        loadTasks()
    }
}
