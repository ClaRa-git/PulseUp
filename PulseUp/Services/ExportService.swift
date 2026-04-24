import SwiftUI
import SwiftData

// MARK: - ExportService V2
final class ExportService {

    private let context: ModelContext

    init(context: ModelContext) {
        self.context = context
    }

    // MARK: - Export CSV

    func generateCSV() throws -> String {
        var csv = "Date,Score Global,Habitudes,Sport,Sommeil,Productivité,Énergie\n"

        let descriptor = FetchDescriptor<DailyScore>(
            sortBy: [SortDescriptor(\.date, order: .reverse)]
        )
        let scores = try context.fetch(descriptor)

        let formatter = DateFormatter()
        formatter.dateFormat = "dd/MM/yyyy"

        for score in scores {
            csv += "\(formatter.string(from: score.date)),"
            csv += "\(score.globalScore),"
            csv += "\(score.habitScore),"
            csv += "\(score.workoutScore),"
            csv += "\(score.sleepScore),"
            csv += "\(score.productivityScore),"
            csv += "\(score.energyScore)\n"
        }

        return csv
    }

    func csvFileURL() throws -> URL {
        let csv    = try generateCSV()
        let tmpURL = FileManager.default.temporaryDirectory
            .appendingPathComponent("PulseUp_export_\(Date().timeIntervalSince1970).csv")
        try csv.write(to: tmpURL, atomically: true, encoding: .utf8)
        return tmpURL
    }

    // MARK: - Export PDF

    @MainActor
    func generatePDFData(profile: UserProfile?) throws -> Data {
        let renderer = ImageRenderer(content: PDFReportView(profile: profile,
                                                            context: context))
        renderer.scale = UIScreen.main.scale

        let format = UIGraphicsPDFRendererFormat()
        let pageSize = CGSize(width: 595, height: 842) // A4

        let pdfRenderer = UIGraphicsPDFRenderer(bounds: CGRect(origin: .zero, size: pageSize),
                                                format: format)
        return pdfRenderer.pdfData { ctx in
            ctx.beginPage()
            renderer.render { size, renderContent in
                renderContent(ctx.cgContext)
            }
        }
    }

    func pdfFileURL(profile: UserProfile?) async throws -> URL {
        let data = try await MainActor.run {
            try generatePDFData(profile: profile)
        }
        let tmpURL = FileManager.default.temporaryDirectory
            .appendingPathComponent("PulseUp_rapport_\(Date().timeIntervalSince1970).pdf")
        try data.write(to: tmpURL)
        return tmpURL
    }
}

// MARK: - Vue PDF (rendue en SwiftUI puis exportée)
private struct PDFReportView: View {
    let profile: UserProfile?
    let context: ModelContext

    private var scores: [DailyScore] {
        let descriptor = FetchDescriptor<DailyScore>(
            sortBy: [SortDescriptor(\.date, order: .reverse)]
        )
        return (try? context.fetch(descriptor))?.prefix(30).reversed() ?? []
    }

    private var recentScores: [DailyScore] { Array(scores.suffix(7)) }

    var body: some View {
        VStack(alignment: .leading, spacing: 24) {

            // Header
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    Text("PulseUp")
                        .font(.system(size: 28, weight: .bold, design: .rounded))
                        .foregroundStyle(Color.brand)
                    Text("Rapport de performance")
                        .font(.system(size: 16))
                        .foregroundStyle(.secondary)
                    if let pseudo = profile?.pseudo {
                        Text(pseudo)
                            .font(.system(size: 14))
                            .foregroundStyle(.secondary)
                    }
                }
                Spacer()
                Text(Date().formatted(date: .abbreviated, time: .omitted))
                    .font(.system(size: 13))
                    .foregroundStyle(.secondary)
            }
            .padding()
            .background(Color.brand.opacity(0.06))

            Divider()

            // Scores 7 derniers jours
            VStack(alignment: .leading, spacing: 12) {
                Text("Scores — 7 derniers jours")
                    .font(.system(size: 18, weight: .semibold))
                    .padding(.horizontal)

                ForEach(recentScores) { score in
                    HStack {
                        Text(score.date.formatted(date: .abbreviated, time: .omitted))
                            .font(.system(size: 13))
                            .frame(width: 100, alignment: .leading)

                        Rectangle()
                            .fill(Color.scoreColor(for: score.globalScore))
                            .frame(width: CGFloat(score.globalScore) * 2.5, height: 20)
                            .cornerRadius(4)

                        Text("\(score.globalScore)")
                            .font(.system(size: 13, weight: .semibold))
                    }
                    .padding(.horizontal)
                }
            }

            Spacer()

            // Footer
            Text("Généré par PulseUp v1.0 — \(Date().formatted())")
                .font(.system(size: 10))
                .foregroundStyle(.secondary)
                .padding()
        }
        .frame(width: 595)
        .background(Color.white)
    }
}
