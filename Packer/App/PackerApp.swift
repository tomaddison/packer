import SwiftUI
import SwiftData

@main
struct PackerApp: App {
    let sharedModelContainer: ModelContainer

    init() {
        AppAppearance.configure()

        let schema = Schema([
            Pack.self,
            Item.self,
        ])
        let configuration = ModelConfiguration(schema: schema, isStoredInMemoryOnly: false)
        do {
            sharedModelContainer = try ModelContainer(for: schema, configurations: [configuration])
        } catch {
            fatalError("Could not create ModelContainer: \(error)")
        }

        #if DEBUG
        // Reseed before WindowGroup mounts to avoid racing @Query reads.
        MainActor.assumeIsolated {
            SampleData.reseedIfRequested(sharedModelContainer.mainContext)
        }
        #endif
    }

    var body: some Scene {
        WindowGroup {
            RootView()
        }
        .modelContainer(sharedModelContainer)
    }
}
