# PulseUp 📊

> **Suis ta performance quotidienne. Sport, habitudes, sommeil, productivité — tout en un.**

![iOS](https://img.shields.io/badge/iOS-17.4+-blue?logo=apple)
![Swift](https://img.shields.io/badge/Swift-5.9+-orange?logo=swift)
![SwiftUI](https://img.shields.io/badge/SwiftUI-5.0-blue)
![SwiftData](https://img.shields.io/badge/SwiftData-1.0-purple)
![Version](https://img.shields.io/badge/Version-1.0.0-green)
![Status](https://img.shields.io/badge/Status-En%20développement-yellow)

---

## Présentation

PulseUp est une application iOS native de suivi de performance personnelle. Elle combine le suivi sportif, la gestion des habitudes, le suivi du sommeil et la productivité dans une interface claire et moderne.

L'objectif est simple : aider l'utilisateur à **mesurer, comprendre et améliorer sa performance quotidienne** grâce à un score global, des graphiques de progression et des rappels intelligents.

---

## Fonctionnalités V1

| Fonctionnalité | Description |
|---|---|
| 🏆 Score quotidien | Score global 0-100 basé sur 5 catégories pondérées |
| ✅ Habitudes | Création, validation quotidienne, séries de régularité |
| 🏃 Sport | Enregistrement de séances avec type, durée, intensité |
| 🌙 Sommeil | Saisie manuelle ou import HealthKit, qualité + durée |
| ⚡️ Énergie | Niveau d'énergie quotidien 1-10 |
| 🧠 Productivité | Tâches du jour avec priorités |
| 📈 Historique | Graphiques d'évolution sur 7j / 30j / tout |
| 🔔 Notifications | Rappels habitudes, sport, alerte inactivité |
| ❤️ HealthKit | Import sommeil et workouts depuis Apple Santé |
| 👤 Profil | Profil local personnalisable |

---

## Stack technique

```
Langage       Swift 5.9+
UI            SwiftUI 5.0
Architecture  MVVM
Persistance   SwiftData
Graphiques    Swift Charts
Santé         HealthKit
Notifications UserNotifications
Min iOS       17.4
```

---

## Architecture

```
PulseUp/
│
├── App/
│   ├── PulseUpApp.swift          # Point d'entrée @main
│   ├── AppEnvironment.swift      # Injection de dépendances
│   └── RootView.swift
│
├── Core/
│   ├── Models/                   # Entités SwiftData
│   │   ├── UserProfile.swift
│   │   ├── Habit.swift
│   │   ├── HabitLog.swift
│   │   ├── WorkoutSession.swift
│   │   ├── SleepEntry.swift
│   │   ├── EnergyEntry.swift
│   │   ├── TaskEntry.swift
│   │   └── DailyScore.swift
│   │
│   ├── Enums/
│   │   ├── ActivityType.swift
│   │   ├── HabitFrequency.swift
│   │   ├── IntensityLevel.swift
│   │   └── ScoreCategory.swift
│   │
│   └── Extensions/
│       ├── Date+Helpers.swift
│       ├── Color+Hex.swift
│       └── Double+Rounded.swift
│
├── Services/
│   ├── HabitService.swift        # CRUD + streaks habitudes
│   ├── WorkoutService.swift      # CRUD séances sportives
│   ├── SleepService.swift        # CRUD sommeil + énergie
│   ├── TaskService.swift         # CRUD tâches
│   ├── ScoreService.swift        # Calcul score quotidien
│   ├── DashboardService.swift    # Agrégation dashboard
│   ├── HealthKitService.swift    # Lecture HealthKit
│   ├── NotificationService.swift # Scheduling notifications
│   └── ExportService.swift       # [V2] Export PDF/CSV
│
├── Features/
│   ├── Onboarding/               # Splash, Onboarding, Profil
│   ├── Dashboard/                # Score + résumé du jour
│   ├── Habits/                   # Liste + édition habitudes
│   ├── Workout/                  # Séances sportives
│   ├── Sleep/                    # Sommeil + énergie
│   ├── Productivity/             # Tâches du jour
│   ├── History/                  # Historique + graphiques
│   └── Settings/                 # Réglages, profil, permissions
│
├── UI/
│   ├── Components/               # Composants réutilisables
│   ├── Charts/                   # Graphiques Swift Charts
│   └── Styles/                   # Couleurs, typo, espacement
│
└── Tests/
    ├── PulseUpTests/             # Tests unitaires services
    └── PulseUpUITests/           # Tests UI
```

---

## Logique du score quotidien

Le score global est calculé à partir de 5 composantes pondérées :

| Composante | Poids | Calcul |
|---|---|---|
| Habitudes | 30% | `complétées / attendues × 100` |
| Sport | 25% | `0 si pas de séance / 60 + intensité × 10` |
| Sommeil | 20% | `(heures / 8 × 60) + (qualité / 5 × 40)` |
| Productivité | 15% | `tâches complétées / total × 100` |
| Énergie | 10% | `niveau × 10` |

```
Score = habitScore×0.30 + workoutScore×0.25 + sleepScore×0.20 
      + productivityScore×0.15 + energyScore×0.10
```

> Si une catégorie n'a pas de données → score neutre 50 (sauf Sport = 0)

---

## Prérequis

- **Xcode** 15.0 ou supérieur
- **iOS** 17.4 minimum
- **macOS** Sonoma ou supérieur (pour le développement)
- Compte Apple Developer (pour HealthKit sur device réel)

---

## Installation

```bash
# 1. Cloner le repository
git clone https://github.com/TON_USERNAME/PulseUp.git

# 2. Ouvrir le projet
cd PulseUp
open PulseUp.xcodeproj

# 3. Sélectionner la target iPhone dans Xcode

# 4. Cmd + R pour lancer
```

> ⚠️ HealthKit ne fonctionne pas sur simulateur — tester sur device réel uniquement.

---

## Configuration HealthKit

Dans `Signing & Capabilities`, la capability **HealthKit** doit être activée.

Les clés suivantes sont requises dans `Info.plist` :

```xml
<key>NSHealthShareUsageDescription</key>
<string>PulseUp lit tes données de sommeil et d'activité pour améliorer ton score quotidien.</string>
```

---

## Équipe & Répartition

| Développeur | Responsabilités |
|---|---|
| **Dev A** | Architecture, SwiftData models, Services (Habit, Workout, Sleep, Task, Score, Dashboard), HealthKitService, NotificationService, AppEnvironment, Tests unitaires |
| **Dev B (Loic)** | Navigation, Onboarding, toutes les Views SwiftUI, Composants UI, Swift Charts, Settings views, ProfileEditView |

---

## Workflow Git

```
main
└── develop (si utilisé)
    ├── feature/habits
    ├── feature/dashboard
    ├── feature/sleep-energy
    ├── feature/productivity
    ├── feature/settings
    └── fix/nom-du-bug
```

### Conventions de commits

```
feat:     nouvelle fonctionnalité
fix:      correction de bug
refactor: refactoring sans changement de comportement
chore:    maintenance, config, dépendances
test:     ajout ou modification de tests
docs:     documentation
```

---

## Roadmap

### V1 — Livré ✅
- [x] Profil utilisateur local
- [x] Gestion des habitudes + streaks
- [x] Enregistrement séances sportives
- [x] Suivi sommeil et énergie
- [x] Tâches de productivité
- [x] Dashboard avec score quotidien
- [x] Graphiques Swift Charts
- [x] Notifications locales
- [x] Intégration HealthKit (lecture)
- [x] Écrans Settings complets

### V2 — Planifié 🔜
- [ ] Export PDF / CSV
- [ ] Badges et récompenses
- [ ] Widget iPhone (WidgetKit)
- [ ] Synchronisation iCloud

### V3 — Futur 🔮
- [ ] Apple Watch companion
- [ ] Partage de progression
- [ ] IA pour recommandations personnalisées

---

## Tests

```bash
# Lancer les tests unitaires
Cmd + U dans Xcode
```

Couverture actuelle :

| Service | Tests |
|---|---|
| HabitService | ✅ Complet (streaks, completion, CRUD) |
| ScoreService | 🔜 Sprint 7 |
| SleepService | 🔜 Sprint 7 |

---

## Stockage des données

Les données sont stockées localement via **SwiftData** (SQLite).

```
Emplacement : ~/Library/Application Support/PulseUp/default.store
Backup      : ✅ iCloud Backup automatique
Chiffrement : ✅ Protection iOS par défaut
Hors ligne  : ✅ 100% fonctionnel sans connexion
```

---

## Licence

Ce projet est développé dans le cadre d'un projet de stage.  
© 2026 PulseUp — Tous droits réservés.

---

*Développé avec ❤️ en SwiftUI — PulseUp v1.0.0*
