import Foundation
import SwiftData

// MARK: - ExportFormat
enum ExportFormat {
    case csv
    case pdf  // V2
}

// MARK: - ExportService
/// [V2] Export des données utilisateur en CSV ou PDF.
/// Skeleton Sprint 7 — seul le CSV de base est ébauché, PDF reporté en V2.
final class ExportService {

    private let context: ModelContext

    init(context: ModelContext) {
        self.context = context
    }

    // MARK: - CSV (ébauche V1)

    /// Génère un CSV des DailyScores sur une plage de dates.
    /// Retourne l'URL du fichier temporaire créé.
    func exportScoresCSV(from start: Date, to end: Date) throws -> URL {
        let startDay = Calendar.current.startOfDay(for: start)
        let endDay   = Calendar.current.startOfDay(for: end)

        let descriptor = FetchDescriptor<DailyScore>(
            predicate: #Predicate { $0.date >= startDay && $0.date <= endDay },
            sortBy: [SortDescriptor(\.date)]
        )
        let scores = try context.fetch(descriptor)

        var csv = "Date,Global,Habitudes,Sport,Sommeil,Productivité,Énergie\n"
        let formatter = DateFormatter()
        formatter.dateFormat = "yyyy-MM-dd"

        for score in scores {
            csv += "\(formatter.string(from: score.date)),"
            csv += "\(score.globalScore),"
            csv += "\(score.habitScore),"
            csv += "\(score.workoutScore),"
            csv += "\(score.sleepScore),"
            csv += "\(score.productivityScore),"
            csv += "\(score.energyScore)\n"
        }

        return try writeTemp(content: csv, filename: "pulseup_scores.csv")
    }

    /// Génère un CSV des habitudes et leurs logs sur une plage.
    func exportHabitsCSV(from start: Date, to end: Date) throws -> URL {
        let descriptor = FetchDescriptor<Habit>(
            predicate: #Predicate { !$0.isArchived }
        )
        let habits = try context.fetch(descriptor)

        var csv = "Habitude,Date,Complétée\n"
        let formatter = DateFormatter()
        formatter.dateFormat = "yyyy-MM-dd"

        let startDay = Calendar.current.startOfDay(for: start)
        let endDay   = Calendar.current.startOfDay(for: end)

        for habit in habits {
            let logs = habit.logs.filter { $0.date >= startDay && $0.date <= endDay }
            for log in logs.sorted(by: { $0.date < $1.date }) {
                csv += "\(habit.name),\(formatter.string(from: log.date)),oui\n"
            }
        }

        return try writeTemp(content: csv, filename: "pulseup_habits.csv")
    }

    // MARK: - PDF [V2]

    /// [V2] Export PDF avec mise en page complète.
    /// Non implémenté en V1 — lève une erreur explicite.
    func exportPDF(from start: Date, to end: Date) throws -> URL {
        throw ExportError.notImplemented("Export PDF disponible en V2")
    }

    // MARK: - Private

    private func writeTemp(content: String, filename: String) throws -> URL {
        let url = FileManager.default.temporaryDirectory.appendingPathComponent(filename)
        try content.write(to: url, atomically: true, encoding: .utf8)
        return url
    }
}

// MARK: - ExportError
enum ExportError: LocalizedError {
    case notImplemented(String)
    case writeFailed(Error)

    var errorDescription: String? {
        switch self {
        case .notImplemented(let msg): return msg
        case .writeFailed(let err):    return "Erreur d'écriture : \(err.localizedDescription)"
        }
    }
}
