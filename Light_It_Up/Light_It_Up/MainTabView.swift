//
//  MainTabView.swift
//  TapFrenzy
//
//  Root view — tab bar with Home, Stats, Map, Settings.
//  Notification bell appears ONLY on the Home tab, correctly positioned.
//

import SwiftUI

struct MainTabView: View {

    @State private var selectedTab: Int = 0
    @State private var showDailyChallenge: Bool = false

    var body: some View {
        TabView(selection: $selectedTab) {

            // ── Home ─────────────────────────────────────────────────
            NavigationStack {
                HomeView(showDailyChallenge: $showDailyChallenge)
            }
            .tabItem {
                Label("Home", systemImage: selectedTab == 0 ? "house.fill" : "house")
            }
            .tag(0)

            // ── Stats ─────────────────────────────────────────────────
            NavigationStack {
                StatsView()
            }
            .tabItem {
                Label("Stats", systemImage: selectedTab == 1 ? "chart.bar.fill" : "chart.bar")
            }
            .tag(1)

            // ── Map ───────────────────────────────────────────────────
            NavigationStack {
                MapSessionView()
            }
            .tabItem {
                Label("Map", systemImage: selectedTab == 2 ? "map.fill" : "map")
            }
            .tag(2)

            // ── Settings ──────────────────────────────────────────────
            NavigationStack {
                SettingsView()
            }
            .tabItem {
                Label("Settings", systemImage: selectedTab == 3 ? "gearshape.fill" : "gearshape")
            }
            .tag(3)
        }
        .tint(.cyan)
        .onAppear { styleTabBar() }
        .sheet(isPresented: $showDailyChallenge) {
            NavigationStack {
                DailyChallengeView()
            }
            .presentationDetents([.medium, .large])
            .presentationDragIndicator(.visible)
        }
        .preferredColorScheme(.dark)
    }

    // MARK: - Style tab bar for dark theme
    func styleTabBar() {
        let appearance = UITabBarAppearance()
        appearance.configureWithOpaqueBackground()
        appearance.backgroundColor = UIColor(red: 0.05, green: 0.04, blue: 0.14, alpha: 0.95)

        appearance.stackedLayoutAppearance.normal.iconColor = UIColor.white.withAlphaComponent(0.35)
        appearance.stackedLayoutAppearance.normal.titleTextAttributes = [
            .foregroundColor: UIColor.white.withAlphaComponent(0.35)
        ]
        appearance.stackedLayoutAppearance.selected.iconColor = UIColor.cyan
        appearance.stackedLayoutAppearance.selected.titleTextAttributes = [
            .foregroundColor: UIColor.cyan
        ]
        UITabBar.appearance().standardAppearance   = appearance
        UITabBar.appearance().scrollEdgeAppearance = appearance
    }
}

#Preview {
    MainTabView()
}
