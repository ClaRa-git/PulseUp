import SwiftUI
import SwiftData

struct RootView: View {

    @Environment(\.modelContext) private var context
    @State private var appEnvironment: AppEnvironment?

    var body: some View {
        Group {
            if let env = appEnvironment {
                ContentView()
                    .environment(env)
            } else {
                ProgressView()
            }
        }
        .onAppear {
            if appEnvironment == nil {
                appEnvironment = AppEnvironment(modelContext: context)
            }
        }
    }
}
