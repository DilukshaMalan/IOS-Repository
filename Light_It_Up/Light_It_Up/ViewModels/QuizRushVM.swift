import SwiftUI
import Combine 

@MainActor
class QuizRushVM: ObservableObject {
    @Published var questions: [TriviaQuestion] = []
    @Published var currentQuestionIndex = 0
    @Published var score = 0
    @Published var isGameActive = false
    @Published var isLoading = false
    @Published var errorMessage: String?
    @Published var highScore = 0
    @Published var selectedAnswerIndex: Int?
    
    private let triviaService: TriviaAPI
    private let statsVM: StatsVM
    private var startTime: Date?
    
    init(statsVM: StatsVM) {
        self.statsVM = statsVM
        self.triviaService = TriviaAPI()
        self.highScore = UserDefaults.standard.integer(forKey: "QuizRushHighScore")
        // All stored properties are now initialized
    }
    
    func fetchQuestions() async {
        isLoading = true
        errorMessage = nil
        
        do {
            let apiQuestions = try await triviaService.fetchQuestions(amount: 10)
            questions = apiQuestions.map { TriviaQuestion(from: $0) }
            if questions.isEmpty {
                errorMessage = "No questions available"
            }
        } catch {
            errorMessage = "Failed to load questions: \(error.localizedDescription)"
        }
        
        isLoading = false
    }
    
    func startGame() async {
        await fetchQuestions()
        guard !questions.isEmpty else { return }
        
        currentQuestionIndex = 0
        score = 0
        isGameActive = true
        selectedAnswerIndex = nil
        startTime = Date()
    }
    
    func submitAnswer(selectedIndex: Int) {
        guard isGameActive, currentQuestionIndex < questions.count else { return }
        
        selectedAnswerIndex = selectedIndex
        let question = questions[currentQuestionIndex]
        
        if selectedIndex == question.correctAnswerIndex {
            score += 10
        }
        
        // Move to next question after delay
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.8) { [weak self] in
            guard let self = self else { return }
            self.selectedAnswerIndex = nil
            self.currentQuestionIndex += 1
            
            if self.currentQuestionIndex >= self.questions.count {
                self.endGame()
            }
        }
    }
    
    func endGame() {
        isGameActive = false
        let duration = Date().timeIntervalSince(startTime ?? Date())
        
        let session = GameSession(
            gameMode: .quizRush,
            score: score,
            duration: duration,
            date: Date()
        )
        statsVM.saveSession(session)
        
        if score > highScore {
            highScore = score
            saveHighScore()
        }
    }
    
    private func loadHighScore() {
        highScore = UserDefaults.standard.integer(forKey: "QuizRushHighScore")
    }
    
    private func saveHighScore() {
        UserDefaults.standard.set(highScore, forKey: "QuizRushHighScore")
    }
}
