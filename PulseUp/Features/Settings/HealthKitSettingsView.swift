
import SwiftUI
import HealthKit

struct HealthKitSettingsView: View {
    @Environment(AppEnvironment.self) private var appEnv

    @State private var isAvailable: Bool = false
    @State private var sleepStatus: HKAuthorizationStatus = .notDetermined
    @State private var workoutStatus: HKAuthorizationStatus = .notDetermined
    @State private var isRequesting: Bool = false
    @State private var isImportingSleep: Bool = false
    @State private var isImportingWorkout: Bool = false
    @State private var importMessage: String? = nil

    var body: some View {
        List {

            // Disponibilité
            Section {
                HStack(spacing: Spacing.md) {
                    Image(systemName: "heart.fill")
                        .font(.system(size: 14, weight: .semibold))
                        .foregroundStyle(.white)
                        .frame(width: 30, height: 30)
                        .background(Color.habitColor, in: RoundedRectangle(cornerRadius: 7))

                    VStack(alignment: .leading, spacing: 2) {
                        Text(isAvailable ? "HealthKit disponible" : "HealthKit non disponible")
                            .font(.bodyMd)
                        Text(isAvailable
                             ? "iPhone compatible"
                             : "Simulateur ou iPad non supporté")
                            .font(.bodySm)
                            .foregroundStyle(.secondary)
                    }

                    Spacer()

                    Image(systemName: isAvailable ? "checkmark.circle.fill" : "xmark.circle.fill")
                        .foregroundStyle(isAvailable ? Color.scoreHigh : Color.scoreLow)
                }
            }

            if isAvailable {

                // Permissions
                Section("Autorisations") {
                    permissionRow(
                        label: "Sommeil",
                        icon: "moon.fill",
                        color: .sleepColor,
                        status: sleepStatus
                    )
                    permissionRow(
                        label: "Workouts",
                        icon: "figure.run",
                        color: .workoutColor,
                        status: workoutStatus
                    )

                    if sleepStatus == .notDetermined || workoutStatus == .notDetermined {
                        PrimaryButton(
                            label: "Demander les permissions",
                            icon: "lock.open.fill",
                            isLoading: isRequesting,
                            color: .brand
                        ) {
                            requestPermissions()
                        }
                        .listRowInsets(EdgeInsets())
                        .listRowBackground(Color.clear)
                        .padding(.vertical, Spacing.xs)
                    }
                }

                // Import manuel
                Section("Importer depuis HealthKit") {
                    Button {
                        importSleep()
                    } label: {
                        HStack {
                            Image(systemName: "moon.fill")
                                .foregroundStyle(Color.sleepColor)
                                .frame(width: 24)
                            Text("Importer le sommeil d'aujourd'hui")
                                .font(.bodyMd)
                                .foregroundStyle(.primary)
                            Spacer()
                            if isImportingSleep {
                                ProgressView()
                                    .scaleEffect(0.8)
                            }
                        }
                    }
                    .disabled(isImportingSleep || sleepStatus != .sharingAuthorized)

                    Button {
                        importWorkouts()
                    } label: {
                        HStack {
                            Image(systemName: "figure.run")
                                .foregroundStyle(Color.workoutColor)
                                .frame(width: 24)
                            Text("Importer les workouts d'aujourd'hui")
                                .font(.bodyMd)
                                .foregroundStyle(.primary)
                            Spacer()
                            if isImportingWorkout {
                                ProgressView()
                                    .scaleEffect(0.8)
                            }
                        }
                    }
                    .disabled(isImportingWorkout || workoutStatus != .sharingAuthorized)
                }

                // Message retour
                if let message = importMessage {
                    Section {
                        HStack {
                            Image(systemName: "info.circle.fill")
                                .foregroundStyle(Color.brand)
                            Text(message)
                                .font(.bodySm)
                                .foregroundStyle(.secondary)
                        }
                    }
                }

                // Info
                Section {
                    Text("PulseUp lit uniquement tes données HealthKit et ne les modifie pas.")
                        .font(.labelMd)
                        .foregroundStyle(.secondary)
                }
            }
        }
        .navigationTitle("Apple HealthKit")
        .navigationBarTitleDisplayMode(.inline)
        .onAppear { loadStatus() }
    }

    // MARK: - Ligne permission
    private func permissionRow(label: String, icon: String,
                               color: Color, status: HKAuthorizationStatus) -> some View {
        HStack(spacing: Spacing.md) {
            Image(systemName: icon)
                .foregroundStyle(color)
                .frame(width: 24)

            Text(label)
                .font(.bodyMd)

            Spacer()

            Text(statusLabel(status))
                .font(.labelMd)
                .foregroundStyle(statusColor(status))
                .padding(.horizontal, Spacing.xs)
                .padding(.vertical, 2)
                .background(
                    statusColor(status).opacity(0.12),
                    in: RoundedRectangle(cornerRadius: Radius.full)
                )
        }
    }

    // MARK: - Actions
    private func loadStatus() {
        isAvailable    = appEnv.healthKitService.isAvailable
        sleepStatus    = appEnv.healthKitService.sleepAuthStatus
        workoutStatus  = appEnv.healthKitService.workoutAuthStatus
    }

    private func requestPermissions() {
        isRequesting = true
        appEnv.healthKitService.requestAuthorization { _, _ in
            loadStatus()
            isRequesting = false
        }
    }

    private func importSleep() {
        isImportingSleep = true
        importMessage = nil
        appEnv.healthKitService.importSleep(for: Date()) { entry in
            isImportingSleep = false
            if let entry = entry {
                importMessage = "Sommeil importé : \(String(format: "%.1f", entry.hoursSlept))h"
            } else {
                importMessage = "Aucune donnée de sommeil trouvée pour aujourd'hui."
            }
        }
    }

    private func importWorkouts() {
        isImportingWorkout = true
        importMessage = nil
        appEnv.healthKitService.importWorkouts(for: Date()) { sessions in
            isImportingWorkout = false
            if sessions.isEmpty {
                importMessage = "Aucun workout trouvé pour aujourd'hui."
            } else {
                importMessage = "\(sessions.count) séance(s) importée(s) depuis HealthKit."
            }
        }
    }

    // MARK: - Helpers
    private func statusLabel(_ status: HKAuthorizationStatus) -> String {
        switch status {
        case .sharingAuthorized:  return "Autorisé"
        case .sharingDenied:      return "Refusé"
        default:                  return "Non demandé"
        }
    }

    private func statusColor(_ status: HKAuthorizationStatus) -> Color {
        switch status {
        case .sharingAuthorized: return .scoreHigh
        case .sharingDenied:     return .scoreLow
        default:                 return .scoreMedium
        }
    }
}

#Preview {
    NavigationStack {
        HealthKitSettingsView()
    }
}
