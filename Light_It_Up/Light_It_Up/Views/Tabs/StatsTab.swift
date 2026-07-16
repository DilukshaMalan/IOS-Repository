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
                
                // High Scores with Bar Graph
                Section("High Scores") {
                    let maxScore = statsVM.highScores.values.max() ?? 1
                    
                    ForEach(GameMode.allCases, id: \.self) { mode in
                        VStack(alignment: .leading, spacing: 8) {
                            HStack {
                                Label(mode.rawValue, systemImage: mode.iconName)
                                Spacer()
                                Text("\(statsVM.highScores[mode] ?? 0)")
                                    .foregroundColor(.secondary)
                                    .bold()
                            }
                            
                            GeometryReader { geometry in
                                let score = statsVM.highScores[mode] ?? 0
                                let barWidth = maxScore > 0
                                    ? geometry.size.width * CGFloat(score) / CGFloat(maxScore)
                                    : 0
                                
                                ZStack(alignment: .leading) {
                                    RoundedRectangle(cornerRadius: 5)
                                        .fill(Color.gray.opacity(0.2))
                                        .frame(height: 8)
                                    
                                    RoundedRectangle(cornerRadius: 5)
                                        .fill(Color.blue)
                                        .frame(width: barWidth, height: 8)
                                }
                            }
                            .frame(height: 8)
                        }
                        .padding(.vertical, 5)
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
                                    Label(
                                        session.gameMode.rawValue,
                                        systemImage: session.gameMode.iconName
                                    )
                                    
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
