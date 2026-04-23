import Foundation
import SwiftData

@Observable
final class AppEnvironment {

    let modelContext: ModelContext

    // Services
    // let habitService: HabitService
    // let scoreService: ScoreService

    init(modelContext: ModelContext) {
        self.modelContext = modelContext

        // Init services
        // self.habitService = HabitService(context: modelContext)
    }
}
