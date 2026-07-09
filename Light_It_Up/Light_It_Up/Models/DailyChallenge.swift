import Foundation
import Combine

struct DailyChallenge: Identifiable, Codable {
    let id = UUID()
    let gameMode: GameMode
    let title: String
    let description: String
    let targetScore: Int
    let reward: String
    let date: Date
    var isCompleted: Bool = false
    
    // For displaying
    var formattedDate: String {
        let formatter = DateFormatter()
        formatter.dateStyle = .medium
        return formatter.string(from: date)
    }
    
    var progress: Double {
        // This would be calculated based on user's best score for that game
        return 0.0 // Placeholder
    }
    
    var isAvailable: Bool {
        Calendar.current.isDateInToday(date)
    }
}

// MARK: - Daily Challenge Manager
class DailyChallengeManager: ObservableObject {
    @Published var challenges: [DailyChallenge] = []
    @Published var todayChallenge: DailyChallenge?
    @Published var completedChallenges: [DailyChallenge] = []
    
    private let storageKey = "DailyChallenges"
    private let completedKey = "CompletedDailyChallenges"
    
    init() {
        loadChallenges()
        generateTodaysChallenge()
    }
    
    func generateTodaysChallenge() {
        // Check if we already have a challenge for today
        let today = Date()
        let calendar = Calendar.current
        
        if let existing = challenges.first(where: { calendar.isDate($0.date, inSameDayAs: today) }) {
            todayChallenge = existing
            return
        }
        
        // Generate new challenge for today
        let gameModes: [GameMode] = [.tapFrenzy, .lightItUp, .quizRush]
        let randomGame = gameModes.randomElement() ?? .tapFrenzy
        
        let challenge = DailyChallenge(
            gameMode: randomGame,
            title: "\(randomGame.rawValue) Challenge",
            description: "Score \(randomGame == .tapFrenzy ? 25 : randomGame == .lightItUp ? 30 : 50) points in \(randomGame.rawValue)",
            targetScore: randomGame == .tapFrenzy ? 25 : randomGame == .lightItUp ? 30 : 50,
            reward: "🎖️ 50 Bonus Points",
            date: today,
            isCompleted: false
        )
        
        todayChallenge = challenge
        challenges.append(challenge)
        saveChallenges()
    }
    
    func completeChallenge(_ challenge: DailyChallenge) {
        guard let index = challenges.firstIndex(where: { $0.id == challenge.id }) else { return }
        challenges[index].isCompleted = true
        
        if todayChallenge?.id == challenge.id {
            todayChallenge?.isCompleted = true
        }
        
        completedChallenges.append(challenge)
        saveChallenges()
        saveCompleted()
    }
    
    func getCompletedCount() -> Int {
        return completedChallenges.count
    }
    
    func isTodayChallengeCompleted() -> Bool {
        return todayChallenge?.isCompleted ?? false
    }
    
    private func loadChallenges() {
        if let data = UserDefaults.standard.data(forKey: storageKey),
           let saved = try? JSONDecoder().decode([DailyChallenge].self, from: data) {
            challenges = saved
        }
        
        if let data = UserDefaults.standard.data(forKey: completedKey),
           let saved = try? JSONDecoder().decode([DailyChallenge].self, from: data) {
            completedChallenges = saved
        }
    }
    
    private func saveChallenges() {
        if let data = try? JSONEncoder().encode(challenges) {
            UserDefaults.standard.set(data, forKey: storageKey)
        }
    }
    
    private func saveCompleted() {
        if let data = try? JSONEncoder().encode(completedChallenges) {
            UserDefaults.standard.set(data, forKey: completedKey)
        }
    }
}
