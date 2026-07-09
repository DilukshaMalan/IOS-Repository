import SwiftUI

@main
struct PlayHubApp: App {
    @StateObject private var statsVM = StatsVM()
    
    var body: some Scene {
        WindowGroup {
            ContentView()
                .environmentObject(statsVM)
        }
    }
}
