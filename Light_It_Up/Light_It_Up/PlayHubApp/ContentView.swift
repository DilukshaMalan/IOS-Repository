import SwiftUI

struct ContentView: View {
    @State private var selectedTab = 0
    @EnvironmentObject var statsVM: StatsVM
    
    var body: some View {
        TabView(selection: $selectedTab) {
            HomeTab()
                .tabItem {
                    Label("Home", systemImage: "house.fill")
                }
                .tag(0)
            
            StatsTab()
                .environmentObject(statsVM)
                .tabItem {
                    Label("Stats", systemImage: "chart.bar.fill")
                }
                .tag(1)
            
            MapTab()
                .tabItem {
                    Label("Map", systemImage: "map.fill")
                }
                .tag(2)
            
            SettingsTab()
                .tabItem {
                    Label("Settings", systemImage: "gear")
                }
                .tag(3)
        }
    }
}
