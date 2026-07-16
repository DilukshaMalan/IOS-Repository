import SwiftUI
import Combine

@MainActor
class TapFrenzyVM: ObservableObject {
    @Published var score = 0
    @Published var timeRemaining = 20
    @Published var isGameActive = false
    @Published var highScore = 0
    
    private var timer: Timer?
    private var cancellables = Set<AnyCancellable>()
    private let statsVM: StatsVM
    
    init(statsVM: StatsVM) {
        self.statsVM = statsVM
        self.highScore = UserDefaults.standard.integer(forKey: "TapFrenzyHighScore")
    }
    
    func startGame() {
        score = 0
        timeRemaining = 20
        isGameActive = true
        
        timer = Timer.scheduledTimer(withTimeInterval: 1.0, repeats: true) { [weak self] _ in
            guard let self = self else { return }
            self.timeRemaining -= 1
            if self.timeRemaining <= 0 {
                self.endGame()
            }
        }
    }
    
    func handleTap() {
        guard isGameActive else { return }
        score += 1
        
        let impact = UIImpactFeedbackGenerator(style: .light)
        impact.impactOccurred()
    }
    
    func endGame() {
        isGameActive = false
        timer?.invalidate()
        timer = nil
        
        let session = GameSession(
            gameMode: .tapFrenzy,
            score: score,
            duration: 20.0,
            date: Date()
        )
        statsVM.saveSession(session)
        
        if score > highScore {
            highScore = score
            saveHighScore()
        }
    }
    
    private func loadHighScore() {
        highScore = UserDefaults.standard.integer(forKey: "TapFrenzyHighScore")
    }
    
    private func saveHighScore() {
        UserDefaults.standard.set(highScore, forKey: "TapFrenzyHighScore")
    }
}
