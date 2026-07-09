import Foundation

struct TriviaQuestion: Identifiable, Codable {
    let id = UUID()
    let question: String
    let options: [String]
    let correctAnswerIndex: Int
    var category: String?
    var difficulty: String?
    
    // For API response from Open Trivia DB
    init(from apiQuestion: TriviaAPI.APIQuestion) {
        self.question = apiQuestion.question
        self.options = apiQuestion.incorrectAnswers + [apiQuestion.correctAnswer]
        self.correctAnswerIndex = self.options.count - 1
        self.category = apiQuestion.category
        self.difficulty = apiQuestion.difficulty
    }
}
