import SwiftUI

struct SleepEnergyView: View {
    var body: some View {
        NavigationStack {
            Text("Sommeil — En attente ViewModel Dev A")
                .foregroundStyle(.secondary)
                .navigationTitle("Sommeil & Énergie")
        }
    }
}

#Preview {
    SleepEnergyView()
}
