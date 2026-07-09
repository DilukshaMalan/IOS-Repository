import SwiftUI

struct ScoreBadge: View {
    let score: Int
    let isHighScore: Bool
    let gameMode: GameMode?
    
    init(score: Int, isHighScore: Bool = false, gameMode: GameMode? = nil) {
        self.score = score
        self.isHighScore = isHighScore
        self.gameMode = gameMode
    }
    
    var body: some View {
        HStack(spacing: 6) {
            if isHighScore {
                Image(systemName: "star.fill")
                    .foregroundColor(.yellow)
                    .font(.caption)
            }
            
            Text("\(score)")
                .font(.headline)
                .foregroundColor(.primary)
            
            if let mode = gameMode {
                Image(systemName: mode.iconName)
                    .font(.caption)
                    .foregroundColor(mode.color)
            }
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 6)
        .background(
            Capsule()
                .fill(isHighScore ? Color.yellow.opacity(0.2) : Color.gray.opacity(0.15))
        )
        .overlay(
            Capsule()
                .stroke(isHighScore ? Color.yellow.opacity(0.5) : Color.clear, lineWidth: 1)
        )
    }
}
