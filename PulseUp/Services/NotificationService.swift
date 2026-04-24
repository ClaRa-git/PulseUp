import Foundation
import UserNotifications

// MARK: - NotificationService
/// Scheduling des rappels locaux pour habitudes et séances.
/// Règle : toujours vérifier avant de demander, toujours proposer un fallback si refusé.
final class NotificationService {

    private let center = UNUserNotificationCenter.current()

    // MARK: - Catégories d'identifiants
    // Préfixes utilisés pour grouper et supprimer par catégorie
    private enum Prefix {
        static let habit   = "habit_reminder_"
        static let workout = "workout_reminder_"
        static let inactivity = "inactivity_alert_"
    }

    // MARK: - Permissions

    /// Demande la permission d'envoyer des notifications.
    func requestAuthorization(completion: @escaping (Bool) -> Void) {
        center.requestAuthorization(options: [.alert, .sound, .badge]) { granted, _ in
            DispatchQueue.main.async { completion(granted) }
        }
    }

    /// Statut actuel des permissions (pour NotificationsSettingsView).
    func checkAuthorizationStatus(completion: @escaping (UNAuthorizationStatus) -> Void) {
        center.getNotificationSettings { settings in
            DispatchQueue.main.async { completion(settings.authorizationStatus) }
        }
    }

    // MARK: - Rappels habitudes

    /// Programme un rappel quotidien pour une habitude.
    /// - Parameters:
    ///   - habitId: UUID de l'habitude (clé de déduplication)
    ///   - name: nom affiché dans la notification
    ///   - time: heure du rappel
    ///   - targetDays: jours de la semaine (1=dim … 7=sam, convention Calendar)
    func scheduleHabitReminder(
        habitId: UUID,
        name: String,
        time: Date,
        targetDays: [Int]
    ) {
        // Supprime les anciennes notifications de cette habitude d'abord
        removeHabitReminders(for: habitId)

        let components = Calendar.current.dateComponents([.hour, .minute], from: time)

        for weekday in targetDays {
            let id = "\(Prefix.habit)\(habitId.uuidString)_\(weekday)"

            var trigger = DateComponents()
            trigger.hour    = components.hour
            trigger.minute  = components.minute
            trigger.weekday = weekday

            let content        = UNMutableNotificationContent()
            content.title      = "💪 \(name)"
            content.body       = "C'est l'heure de valider ton habitude !"
            content.sound      = .default
            content.badge      = 1

            let request = UNNotificationRequest(
                identifier: id,
                content:    content,
                trigger:    UNCalendarNotificationTrigger(dateMatching: trigger, repeats: true)
            )
            center.add(request)
        }
    }

    /// Supprime tous les rappels d'une habitude.
    func removeHabitReminders(for habitId: UUID) {
        center.getPendingNotificationRequests { [weak self] requests in
            let prefix = "\(Prefix.habit)\(habitId.uuidString)"
            let ids    = requests
                .filter { $0.identifier.hasPrefix(prefix) }
                .map    { $0.identifier }
            self?.center.removePendingNotificationRequests(withIdentifiers: ids)
        }
    }

    // MARK: - Rappels sport

    /// Programme un rappel récurrent pour les séances sportives.
    /// - Parameters:
    ///   - time: heure du rappel
    ///   - weekdays: jours de la semaine concernés
    func scheduleWorkoutReminder(time: Date, weekdays: [Int]) {
        removeAllWorkoutReminders()

        let components = Calendar.current.dateComponents([.hour, .minute], from: time)

        for weekday in weekdays {
            let id = "\(Prefix.workout)\(weekday)"

            var trigger = DateComponents()
            trigger.hour    = components.hour
            trigger.minute  = components.minute
            trigger.weekday = weekday

            let content   = UNMutableNotificationContent()
            content.title = "🏃 Séance du jour"
            content.body  = "N'oublie pas d'enregistrer ta séance sportive !"
            content.sound = .default

            let request = UNNotificationRequest(
                identifier: id,
                content:    content,
                trigger:    UNCalendarNotificationTrigger(dateMatching: trigger, repeats: true)
            )
            center.add(request)
        }
    }

    func removeAllWorkoutReminders() {
        center.getPendingNotificationRequests { [weak self] requests in
            let ids = requests
                .filter { $0.identifier.hasPrefix(Prefix.workout) }
                .map    { $0.identifier }
            self?.center.removePendingNotificationRequests(withIdentifiers: ids)
        }
    }

    // MARK: - Alerte inactivité

    /// Programme une alerte si aucune donnée n'a été saisie à une heure donnée.
    /// À appeler depuis AppEnvironment au lancement si notificationsEnabled.
    func scheduleInactivityAlert(hour: Int, minute: Int = 0) {
        removeInactivityAlerts()

        var trigger      = DateComponents()
        trigger.hour     = hour
        trigger.minute   = minute

        let content      = UNMutableNotificationContent()
        content.title    = "📊 PulseUp"
        content.body     = "Tu n'as pas encore enregistré tes données aujourd'hui !"
        content.sound    = .default

        let request = UNNotificationRequest(
            identifier: Prefix.inactivity,
            content:    content,
            trigger:    UNCalendarNotificationTrigger(dateMatching: trigger, repeats: true)
        )
        center.add(request)
    }

    func removeInactivityAlerts() {
        center.removePendingNotificationRequests(withIdentifiers: [Prefix.inactivity])
    }

    // MARK: - Gestion globale

    /// Supprime TOUTES les notifications PulseUp (désactivation globale).
    func removeAllPulseUpNotifications() {
        center.getPendingNotificationRequests { [weak self] requests in
            let ids = requests
                .filter {
                    $0.identifier.hasPrefix(Prefix.habit)
                    || $0.identifier.hasPrefix(Prefix.workout)
                    || $0.identifier.hasPrefix(Prefix.inactivity)
                }
                .map { $0.identifier }
            self?.center.removePendingNotificationRequests(withIdentifiers: ids)
        }
    }

    /// Replanifie toutes les notifications habitudes depuis la liste persistée.
    /// À appeler au lancement de l'app si notificationsEnabled = true.
    func rescheduleAllHabitReminders(from habits: [Habit]) {
        for habit in habits {
            guard let reminderTime = habit.reminderTime, !habit.isArchived else { continue }
            scheduleHabitReminder(
                habitId:    habit.id,
                name:       habit.name,
                time:       reminderTime,
                targetDays: habit.targetDays
            )
        }
    }
}
