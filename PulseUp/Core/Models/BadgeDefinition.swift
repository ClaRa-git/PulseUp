import SwiftUI

// MARK: - Définition statique des badges
struct BadgeDefinition {
    let identifier: String
    let title: String
    let description: String
    let icon: String
    let color: Color
    let category: BadgeCategory

    enum BadgeCategory: String, CaseIterable {
        case habits      = "Habitudes"
        case workout     = "Sport"
        case sleep       = "Sommeil"
        case consistency = "Régularité"
        case score       = "Score"
    }
}

// MARK: - Catalogue complet des badges V2
extension BadgeDefinition {

    static let all: [BadgeDefinition] = [

        // MARK: Habitudes
        BadgeDefinition(
            identifier: "first_habit_complete",
            title: "Premier pas",
            description: "Valide ta première habitude",
            icon: "checkmark.circle.fill",
            color: .habitColor,
            category: .habits
        ),
        BadgeDefinition(
            identifier: "habit_streak_3",
            title: "3 jours d'affilée",
            description: "Complète une habitude 3 jours consécutifs",
            icon: "flame.fill",
            color: .habitColor,
            category: .habits
        ),
        BadgeDefinition(
            identifier: "habit_streak_7",
            title: "Une semaine",
            description: "Complète une habitude 7 jours consécutifs",
            icon: "flame.fill",
            color: .orange,
            category: .habits
        ),
        BadgeDefinition(
            identifier: "habit_streak_30",
            title: "Un mois de fer",
            description: "Complète une habitude 30 jours consécutifs",
            icon: "flame.fill",
            color: .scoreLow,
            category: .habits
        ),
        BadgeDefinition(
            identifier: "all_habits_day",
            title: "Journée parfaite",
            description: "Complète toutes tes habitudes en une journée",
            icon: "star.fill",
            color: .productivityColor,
            category: .habits
        ),

        // MARK: Sport
        BadgeDefinition(
            identifier: "first_workout",
            title: "En tenue",
            description: "Enregistre ta première séance sportive",
            icon: "figure.run",
            color: .workoutColor,
            category: .workout
        ),
        BadgeDefinition(
            identifier: "workout_5_total",
            title: "5 séances",
            description: "Atteins 5 séances sportives au total",
            icon: "dumbbell.fill",
            color: .workoutColor,
            category: .workout
        ),
        BadgeDefinition(
            identifier: "workout_20_total",
            title: "20 séances",
            description: "Atteins 20 séances sportives au total",
            icon: "trophy.fill",
            color: .productivityColor,
            category: .workout
        ),
        BadgeDefinition(
            identifier: "workout_intensity_5",
            title: "Maximum",
            description: "Enregistre une séance d'intensité maximale",
            icon: "bolt.fill",
            color: .scoreLow,
            category: .workout
        ),

        // MARK: Sommeil
        BadgeDefinition(
            identifier: "first_sleep",
            title: "Bonne nuit",
            description: "Enregistre ton premier sommeil",
            icon: "moon.fill",
            color: .sleepColor,
            category: .sleep
        ),
        BadgeDefinition(
            identifier: "sleep_8h",
            title: "8 heures",
            description: "Dors 8 heures ou plus",
            icon: "moon.stars.fill",
            color: .sleepColor,
            category: .sleep
        ),
        BadgeDefinition(
            identifier: "sleep_quality_5",
            title: "Sommeil parfait",
            description: "Obtiens une qualité de sommeil maximale",
            icon: "star.fill",
            color: .sleepColor,
            category: .sleep
        ),

        // MARK: Score
        BadgeDefinition(
            identifier: "score_50_first",
            title: "Sur la bonne voie",
            description: "Atteins un score de 50 pour la première fois",
            icon: "chart.bar.fill",
            color: .scoreMedium,
            category: .score
        ),
        BadgeDefinition(
            identifier: "score_75_first",
            title: "Performant",
            description: "Atteins un score de 75 pour la première fois",
            icon: "chart.bar.fill",
            color: .scoreHigh,
            category: .score
        ),
        BadgeDefinition(
            identifier: "score_100_first",
            title: "Perfection",
            description: "Atteins le score parfait de 100",
            icon: "crown.fill",
            color: .productivityColor,
            category: .score
        ),

        // MARK: Régularité
        BadgeDefinition(
            identifier: "consistency_7_days",
            title: "7 jours actif",
            description: "Saisis des données 7 jours consécutifs",
            icon: "calendar.badge.checkmark",
            color: .brand,
            category: .consistency
        ),
        BadgeDefinition(
            identifier: "consistency_30_days",
            title: "30 jours actif",
            description: "Saisis des données 30 jours consécutifs",
            icon: "calendar.badge.checkmark",
            color: .brand,
            category: .consistency
        )
    ]

    static func definition(for identifier: String) -> BadgeDefinition? {
        all.first { $0.identifier == identifier }
    }
}
