import SwiftUI

struct StatsTab: View {
    @EnvironmentObject var statsVM: StatsVM
    
    var body: some View {
        NavigationView {
            List {
                // Summary Section
                Section("Summary") {
                    HStack {
                        Label("Total Games", systemImage: "gamecontroller.fill")
                        Spacer()
                        Text("\(statsVM.totalGamesPlayed)")
                            .foregroundColor(.secondary)
                    }
                }
                
                // High Scores
                Section("High Scores") {
                    ForEach(GameMode.allCases, id: \.self) { mode in
                        HStack {
                            Label(mode.rawValue, systemImage: mode.iconName)
                            Spacer()
                            Text("\(statsVM.highScores[mode] ?? 0)")
                                .foregroundColor(.secondary)
                                .bold()
                        }
                    }
                }
                
                // Recent Sessions
                Section("Recent Games") {
                    if statsVM.recentSessions.isEmpty {
                        Text("No games played yet")
                            .foregroundColor(.secondary)
                            .italic()
                    } else {
                        ForEach(statsVM.recentSessions) { session in
                            VStack(alignment: .leading) {
                                HStack {
                                    Label(session.gameMode.rawValue, systemImage: session.gameMode.iconName)
                                    Spacer()
                                    Text("\(session.score)")
                                        .bold()
                                }
                                Text(session.formattedDate)
                                    .font(.caption)
                                    .foregroundColor(.secondary)
                            }
                        }
                    }
                }
            }
            .navigationTitle("Stats")
            .onAppear {
                statsVM.loadAllData()
            }
        }
    }
}
