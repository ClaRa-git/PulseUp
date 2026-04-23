//
//  PulseUpApp.swift
//  PulseUp
//
//  Created by Stagiaire on 23/04/2026.
//

import SwiftUI
import SwiftData

@main
struct PulseUpApp: App {

    var body: some Scene {
        WindowGroup {
            ContentView()
        }
        .modelContainer(for: [
            UserProfile.self,
            Habit.self,
            HabitLog.self,
            WorkoutSession.self,
            SleepEntry.self,
            EnergyEntry.self,
            TaskEntry.self,
            DailyScore.self
        ])
    }
}
