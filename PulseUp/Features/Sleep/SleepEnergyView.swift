import SwiftUI

struct SleepEnergyView: View {
    var viewModel: SleepEnergyViewModel

    var body: some View {
        NavigationStack {
            Text("Sommeil — En cours de développement")
                .foregroundStyle(.secondary)
                .navigationTitle("Sommeil & Énergie")
        }
    }
}
