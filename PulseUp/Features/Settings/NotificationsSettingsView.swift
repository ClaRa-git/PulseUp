
import SwiftUI
import UserNotifications

struct NotificationsSettingsView: View {
    @Environment(AppEnvironment.self) private var appEnv

    @State private var authStatus: UNAuthorizationStatus = .notDetermined
    @State private var workoutReminderEnabled: Bool = false
    @State private var workoutReminderTime: Date = Calendar.current.date(
        bySettingHour: 9, minute: 0, second: 0, of: Date()) ?? Date()
    @State private var workoutDays: Set<Int> = [2, 3, 4, 5, 6]
    @State private var inactivityEnabled: Bool = false
    @State private var inactivityHour: Int = 20
    @State private var isSaving: Bool = false

    private let weekdays = [
        (1, "Dim"), (2, "Lun"), (3, "Mar"), (4, "Mer"),
        (5, "Jeu"), (6, "Ven"), (7, "Sam")
    ]

    var body: some View {
        List {

            // Statut permission
            Section {
                permissionStatusRow
            }

            if authStatus == .authorized {

                // Rappel sport
                Section("Rappel sportif") {
                    Toggle("Activer", isOn: $workoutReminderEnabled.animation())
                        .tint(Color.workoutColor)

                    if workoutReminderEnabled {
                        DatePicker("Heure", selection: $workoutReminderTime,
                                   displayedComponents: .hourAndMinute)

                        VStack(alignment: .leading, spacing: Spacing.sm) {
                            Text("Jours")
                                .font(.bodyMd)
                                .foregroundStyle(.secondary)

                            HStack(spacing: Spacing.xs) {
                                ForEach(weekdays, id: \.0) { day, label in
                                    let isSelected = workoutDays.contains(day)
                                    Button {
                                        if isSelected {
                                            workoutDays.remove(day)
                                        } else {
                                            workoutDays.insert(day)
                                        }
                                    } label: {
                                        Text(label)
                                            .font(.labelSm)
                                            .foregroundStyle(isSelected ? .white : .secondary)
                                            .frame(maxWidth: .infinity)
                                            .padding(.vertical, Spacing.xs)
                                            .background(
                                                isSelected ? Color.workoutColor : Color.cardBg,
                                                in: RoundedRectangle(cornerRadius: Radius.sm)
                                            )
                                    }
                                    .buttonStyle(.plain)
                                }
                            }
                        }
                        .padding(.vertical, Spacing.xs)
                    }
                }

                // Alerte inactivité
                Section("Rappel quotidien") {
                    Toggle("Rappel si pas de saisie", isOn: $inactivityEnabled.animation())
                        .tint(Color.brand)

                    if inactivityEnabled {
                        Picker("Heure", selection: $inactivityHour) {
                            ForEach(17...22, id: \.self) { h in
                                Text("\(h)h00").tag(h)
                            }
                        }
                    }
                }

                // Bouton sauvegarder
                Section {
                    PrimaryButton(
                        label: "Enregistrer",
                        icon: "checkmark",
                        isLoading: isSaving
                    ) {
                        saveSettings()
                    }
                    .listRowInsets(EdgeInsets())
                    .listRowBackground(Color.clear)
                }
            }
        }
        .navigationTitle("Notifications")
        .navigationBarTitleDisplayMode(.inline)
        .onAppear { checkStatus() }
    }

    // MARK: - Statut permission
    private var permissionStatusRow: some View {
        HStack(spacing: Spacing.md) {
            Image(systemName: statusIcon)
                .font(.system(size: 14, weight: .semibold))
                .foregroundStyle(.white)
                .frame(width: 30, height: 30)
                .background(statusColor, in: RoundedRectangle(cornerRadius: 7))

            VStack(alignment: .leading, spacing: 2) {
                Text(statusLabel)
                    .font(.bodyMd)
                Text(statusDescription)
                    .font(.bodySm)
                    .foregroundStyle(.secondary)
            }

            Spacer()

            if authStatus == .notDetermined {
                Button("Autoriser") {
                    appEnv.notificationService.requestAuthorization { _ in
                        checkStatus()
                    }
                }
                .font(.labelMd)
                .foregroundStyle(Color.brand)
            } else if authStatus == .denied {
                Button("Réglages") {
                    if let url = URL(string: UIApplication.openSettingsURLString) {
                        UIApplication.shared.open(url)
                    }
                }
                .font(.labelMd)
                .foregroundStyle(Color.brand)
            }
        }
    }

    // MARK: - Actions
    private func checkStatus() {
        appEnv.notificationService.checkAuthorizationStatus { status in
            authStatus = status
        }
    }

    private func saveSettings() {
        isSaving = true

        if workoutReminderEnabled && !workoutDays.isEmpty {
            appEnv.notificationService.scheduleWorkoutReminder(
                time: workoutReminderTime,
                weekdays: Array(workoutDays)
            )
        } else {
            appEnv.notificationService.removeAllWorkoutReminders()
        }

        if inactivityEnabled {
            appEnv.notificationService.scheduleInactivityAlert(hour: inactivityHour)
        } else {
            appEnv.notificationService.removeInactivityAlerts()
        }

        DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
            isSaving = false
        }
    }

    // MARK: - Helpers status
    private var statusIcon: String {
        switch authStatus {
        case .authorized: return "checkmark"
        case .denied:     return "xmark"
        default:          return "questionmark"
        }
    }

    private var statusColor: Color {
        switch authStatus {
        case .authorized: return .scoreHigh
        case .denied:     return .scoreLow
        default:          return .scoreMedium
        }
    }

    private var statusLabel: String {
        switch authStatus {
        case .authorized: return "Notifications activées"
        case .denied:     return "Notifications refusées"
        default:          return "Permission non demandée"
        }
    }

    private var statusDescription: String {
        switch authStatus {
        case .authorized: return "PulseUp peut envoyer des rappels"
        case .denied:     return "Autorise dans les Réglages iOS"
        default:          return "Appuie sur Autoriser"
        }
    }
}

#Preview {
    NavigationStack {
        NotificationsSettingsView()
    }
}
