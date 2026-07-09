import SwiftUI

struct ResultView: View {
    let score: Int
    let gameMode: GameMode
    let isHighScore: Bool
    let onPlayAgain: () -> Void
    let onHome: () -> Void
    
    var body: some View {
        VStack(spacing: 25) {
            // Icon
            Image(systemName: isHighScore ? "star.circle.fill" : "gamecontroller.fill")
                .font(.system(size: 80))
                .foregroundColor(isHighScore ? .yellow : gameMode.color)
            
            // Title
            Text(isHighScore ? "New High Score! 🎉" : "Game Over")
                .font(.largeTitle)
                .bold()
            
            // Score
            VStack(spacing: 5) {
                Text("Your Score")
                    .font(.headline)
                    .foregroundColor(.secondary)
                Text("\(score)")
                    .font(.system(size: 60, weight: .bold))
                    .foregroundColor(gameMode.color)
            }
            
            // Game Mode
            Label(gameMode.rawValue, systemImage: gameMode.iconName)
                .font(.headline)
                .padding(.horizontal)
                .padding(.vertical, 8)
                .background(gameMode.color.opacity(0.2))
                .cornerRadius(12)
            
            // Buttons
            VStack(spacing: 12) {
                Button {
                    onPlayAgain()
                } label: {
                    Text("Play Again")
                        .font(.headline)
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(Color.blue)
                        .foregroundColor(.white)
                        .cornerRadius(12)
                }
                
                Button {
                    onHome()
                } label: {
                    Text("Back to Home")
                        .font(.headline)
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(Color(.secondarySystemBackground))
                        .foregroundColor(.primary)
                        .cornerRadius(12)
                }
            }
            .padding(.horizontal)
        }
        .padding()
        .background(
            RoundedRectangle(cornerRadius: 24)
                .fill(Color(.systemBackground))
                .shadow(color: .black.opacity(0.1), radius: 20)
        )
        .padding()
    }
}
