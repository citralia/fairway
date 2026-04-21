import SwiftUI
import SwiftData

@main
struct FairwayApp: App {
    var sharedModelContainer: ModelContainer = {
        let schema = Schema([
            SwingSession.self,
            Swing.self,
            Drill.self,
            PracticePlan.self,
            Round.self,
            HoleScore.self,
            SavedLocation.self
        ])
        let modelConfiguration = ModelConfiguration(
            schema: schema,
            isStoredInMemoryOnly: false,
            allowsSave: true
        )

        do {
            return try ModelContainer(for: schema, configurations: [modelConfiguration])
        } catch {
            fatalError("Could not create ModelContainer: \(error)")
        }
    }()

    var body: some Scene {
        WindowGroup {
            ContentView()
        }
        .modelContainer(sharedModelContainer)
    }
}
