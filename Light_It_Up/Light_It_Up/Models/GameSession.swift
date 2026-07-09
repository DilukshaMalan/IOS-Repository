import Foundation

struct GameSession: Identifiable, Codable {
    let id = UUID()
    let gameMode: GameMode
    let score: Int
    let duration: TimeInterval
    let date: Date
    var isHighScore: Bool = false
    
    // For displaying in lists
    var formattedDate: String {
        let formatter = DateFormatter()
        formatter.dateStyle = .short
        formatter.timeStyle = .short
        return formatter.string(from: date)
    }
}
