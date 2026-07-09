import SwiftUI
import Combine

@MainActor
class LightItUpVM: ObservableObject {
    @Published var gridSize = 5
    @Published var lights: [[Bool]] = []
    @Published var score = 0
    @Published var moves = 0
    @Published var isGameActive = false
    @Published var highScore = 0
    @Published var targetMoves = 10
    
    private let statsVM: StatsVM
    
    init(statsVM: StatsVM) {
        self.statsVM = statsVM
        self.highScore = UserDefaults.standard.integer(forKey: "LightItUpHighScore")
        self.lights = Array(
            repeating: Array(repeating: false, count: self.gridSize),
            count: self.gridSize
        )
    }
    
    func startGame() {
        lights = Array(
            repeating: Array(repeating: false, count: gridSize),
            count: gridSize
        )
        
        for row in 0..<gridSize {
            for col in 0..<gridSize {
                lights[row][col] = Bool.random()
            }
        }
        score = 0
        moves = 0
        isGameActive = true
        targetMoves = gridSize * 2
    }
    
    func toggleLight(row: Int, col: Int) {
        guard isGameActive else { return }
        
        toggleCell(row: row, col: col)
        toggleCell(row: row-1, col: col)
        toggleCell(row: row+1, col: col)
        toggleCell(row: row, col: col-1)
        toggleCell(row: row, col: col+1)
        
        moves += 1
        
        if checkWin() {
            score = max(100 - moves * 2, 10)
            endGame()
        }
        
        let impact = UIImpactFeedbackGenerator(style: .medium)
        impact.impactOccurred()
    }
    
    private func toggleCell(row: Int, col: Int) {
        guard row >= 0 && row < gridSize && col >= 0 && col < gridSize else { return }
        lights[row][col].toggle()
    }
    
    private func checkWin() -> Bool {
        for row in 0..<gridSize {
            for col in 0..<gridSize {
                if !lights[row][col] {
                    return false
                }
            }
        }
        return true
    }
    
    func endGame() {
        isGameActive = false
        
        let session = GameSession(
            gameMode: .lightItUp,
            score: score,
            duration: TimeInterval(moves),
            date: Date()
        )
        statsVM.saveSession(session)
        
        if score > highScore {
            highScore = score
            saveHighScore()
        }
    }
    
    // MARK: - Changed from private to internal (removed private)
    func resetGrid() {
        lights = Array(
            repeating: Array(repeating: false, count: gridSize),
            count: gridSize
        )
    }
    
    private func saveHighScore() {
        UserDefaults.standard.set(highScore, forKey: "LightItUpHighScore")
    }
}
