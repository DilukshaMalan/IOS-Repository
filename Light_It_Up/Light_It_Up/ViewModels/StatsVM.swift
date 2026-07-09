import SwiftUI
import Combine

@MainActor
class StatsVM: ObservableObject {
    @Published var totalGamesPlayed = 0
    @Published var highScores: [GameMode: Int] = [:]
    @Published var recentSessions: [GameSession] = []
    @Published var allSessions: [GameSession] = []
    
    private let storageKey = "GameSessions"
    
    init() {
        loadAllData()
    }
    
    func loadAllData() {
        // Load sessions from UserDefaults
        if let data = UserDefaults.standard.data(forKey: storageKey),
           let sessions = try? JSONDecoder().decode([GameSession].self, from: data) {
            allSessions = sessions
            recentSessions = Array(sessions.sorted { $0.date > $1.date }.prefix(10))
            totalGamesPlayed = sessions.count
            
            // Calculate high scores
            for mode in GameMode.allCases {
                let modeSessions = sessions.filter { $0.gameMode == mode }
                highScores[mode] = modeSessions.map { $0.score }.max() ?? 0
            }
        }
    }
    
    func saveSession(_ session: GameSession) {
        allSessions.append(session)
        recentSessions = Array(allSessions.sorted { $0.date > $1.date }.prefix(10))
        totalGamesPlayed = allSessions.count
        
        // Update high scores
        let modeSessions = allSessions.filter { $0.gameMode == session.gameMode }
        highScores[session.gameMode] = modeSessions.map { $0.score }.max() ?? 0
        
        // Save to UserDefaults
        if let data = try? JSONEncoder().encode(allSessions) {
            UserDefaults.standard.set(data, forKey: storageKey)
        }
        
        // Post notification for map tab to refresh
        NotificationCenter.default.post(name: Notification.Name("SessionsUpdated"), object: nil)
    }
    
    func getSessions(for mode: GameMode) -> [GameSession] {
        return allSessions.filter { $0.gameMode == mode }
    }
    
    func getAverageScore(for mode: GameMode) -> Double {
        let sessions = getSessions(for: mode)
        guard !sessions.isEmpty else { return 0 }
        return Double(sessions.map { $0.score }.reduce(0, +)) / Double(sessions.count)
    }
}
