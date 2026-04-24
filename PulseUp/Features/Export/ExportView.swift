import SwiftUI
import SwiftData

struct ExportView: View {
    @Environment(\.modelContext) private var modelContext
    @Query private var profiles: [UserProfile]

    @State private var isExportingCSV  = false
    @State private var isExportingPDF  = false
    @State private var csvURL: URL?    = nil
    @State private var pdfURL: URL?    = nil
    @State private var showShareCSV    = false
    @State private var showSharePDF    = false
    @State private var errorMessage: String? = nil

    private var exportService: ExportService {
        ExportService(context: modelContext)
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: Spacing.lg) {

                    // Header
                    exportHeader

                    // Export CSV
                    csvSection

                    // Export PDF
                    pdfSection

                    // Info
                    infoSection
                }
                .padding(.bottom, Spacing.xl)
            }
            .background(Color.appBg)
            .navigationTitle("Exporter")
            .navigationBarTitleDisplayMode(.large)
            .alert("Erreur", isPresented: .init(
                get: { errorMessage != nil },
                set: { if !$0 { errorMessage = nil } }
            )) {
                Button("OK") { errorMessage = nil }
            } message: {
                Text(errorMessage ?? "")
            }
            .sheet(isPresented: $showShareCSV) {
                if let url = csvURL {
                    ShareSheet(items: [url])
                }
            }
            .sheet(isPresented: $showSharePDF) {
                if let url = pdfURL {
                    ShareSheet(items: [url])
                }
            }
        }
    }

    // MARK: - Header
    private var exportHeader: some View {
        VStack(spacing: Spacing.sm) {
            Image(systemName: "square.and.arrow.up.circle.fill")
                .font(.system(size: 56))
                .foregroundStyle(Color.brand)

            Text("Exporte tes données")
                .font(.titleLg)

            Text("Partage ta progression\nou analyse tes données.")
                .font(.bodySm)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity)
        .padding(.top, Spacing.lg)
    }

    // MARK: - CSV
    private var csvSection: some View {
        VStack(alignment: .leading, spacing: Spacing.xs) {
            SectionHeader(
                title: "Export CSV",
                subtitle: "Compatible Excel, Numbers"
            )

            VStack(spacing: Spacing.md) {
                HStack(spacing: Spacing.md) {
                    Image(systemName: "tablecells.fill")
                        .font(.system(size: 22))
                        .foregroundStyle(Color.scoreHigh)
                        .frame(width: 48, height: 48)
                        .background(Color.scoreHigh.opacity(0.12),
                                    in: RoundedRectangle(cornerRadius: Radius.md))

                    VStack(alignment: .leading, spacing: 2) {
                        Text("Scores quotidiens")
                            .font(.titleSm)
                        Text("Date, score global, scores par catégorie")
                            .font(.labelMd)
                            .foregroundStyle(.secondary)
                    }
                    Spacer()
                }

                PrimaryButton(
                    label: "Exporter en CSV",
                    icon: "arrow.down.doc.fill",
                    isLoading: isExportingCSV,
                    color: .scoreHigh
                ) {
                    exportCSV()
                }
            }
            .padding(Spacing.md)
            .background(Color.cardBg, in: RoundedRectangle(cornerRadius: Radius.lg))
            .padding(.horizontal, Spacing.md)
        }
    }

    // MARK: - PDF
    private var pdfSection: some View {
        VStack(alignment: .leading, spacing: Spacing.xs) {
            SectionHeader(
                title: "Export PDF",
                subtitle: "Rapport visuel complet"
            )

            VStack(spacing: Spacing.md) {
                HStack(spacing: Spacing.md) {
                    Image(systemName: "doc.richtext.fill")
                        .font(.system(size: 22))
                        .foregroundStyle(Color.scoreLow)
                        .frame(width: 48, height: 48)
                        .background(Color.scoreLow.opacity(0.12),
                                    in: RoundedRectangle(cornerRadius: Radius.md))

                    VStack(alignment: .leading, spacing: 2) {
                        Text("Rapport de performance")
                            .font(.titleSm)
                        Text("Graphiques + scores des 30 derniers jours")
                            .font(.labelMd)
                            .foregroundStyle(.secondary)
                    }
                    Spacer()
                }

                PrimaryButton(
                    label: "Exporter en PDF",
                    icon: "arrow.down.doc.fill",
                    isLoading: isExportingPDF,
                    color: .scoreLow
                ) {
                    exportPDF()
                }
            }
            .padding(Spacing.md)
            .background(Color.cardBg, in: RoundedRectangle(cornerRadius: Radius.lg))
            .padding(.horizontal, Spacing.md)
        }
    }

    // MARK: - Info
    private var infoSection: some View {
        HStack(spacing: Spacing.sm) {
            Image(systemName: "info.circle.fill")
                .foregroundStyle(Color.brand)
            Text("Tes données ne quittent jamais ton iPhone. L'export crée un fichier local que tu partages toi-même.")
                .font(.labelMd)
                .foregroundStyle(.secondary)
        }
        .padding(Spacing.md)
        .background(Color.brand.opacity(0.06),
                    in: RoundedRectangle(cornerRadius: Radius.lg))
        .padding(.horizontal, Spacing.md)
    }

    // MARK: - Actions
    private func exportCSV() {
        isExportingCSV = true
        Task {
            do {
                let url = try exportService.csvFileURL()
                await MainActor.run {
                    csvURL = url
                    isExportingCSV = false
                    showShareCSV = true
                }
            } catch {
                await MainActor.run {
                    isExportingCSV = false
                    errorMessage = "Impossible de générer le CSV."
                }
            }
        }
    }

    private func exportPDF() {
        isExportingPDF = true
        Task {
            do {
                let url = try await exportService.pdfFileURL(profile: profiles.first)
                await MainActor.run {
                    pdfURL = url
                    isExportingPDF = false
                    showSharePDF = true
                }
            } catch {
                await MainActor.run {
                    isExportingPDF = false
                    errorMessage = "Impossible de générer le PDF."
                }
            }
        }
    }
}

// MARK: - ShareSheet
struct ShareSheet: UIViewControllerRepresentable {
    let items: [Any]

    func makeUIViewController(context: Context) -> UIActivityViewController {
        UIActivityViewController(activityItems: items, applicationActivities: nil)
    }

    func updateUIViewController(_ uvc: UIActivityViewController, context: Context) {}
}

#Preview {
    ExportView()
        .modelContainer(for: [DailyScore.self, UserProfile.self], inMemory: true)
}
