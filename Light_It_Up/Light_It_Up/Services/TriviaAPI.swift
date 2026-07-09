import Foundation

class TriviaAPI {
    private let baseURL = "https://opentdb.com/api.php"
    
    struct APIQuestion: Codable {
        let category: String
        let type: String
        let difficulty: String
        let question: String
        let correctAnswer: String
        let incorrectAnswers: [String]
        
        enum CodingKeys: String, CodingKey {
            case category, type, difficulty, question
            case correctAnswer = "correct_answer"
            case incorrectAnswers = "incorrect_answers"
        }
    }
    
    struct APIResponse: Codable {
        let responseCode: Int
        let results: [APIQuestion]
        
        enum CodingKeys: String, CodingKey {
            case responseCode = "response_code"
            case results
        }
    }
    
    func fetchQuestions(amount: Int = 10, category: Int? = nil) async throws -> [APIQuestion] {
        var urlComponents = URLComponents(string: baseURL)
        var queryItems = [URLQueryItem(name: "amount", value: String(amount))]
        if let category = category {
            queryItems.append(URLQueryItem(name: "category", value: String(category)))
        }
        queryItems.append(URLQueryItem(name: "type", value: "multiple"))
        urlComponents?.queryItems = queryItems
        
        guard let url = urlComponents?.url else {
            throw URLError(.badURL)
        }
        
        let (data, _) = try await URLSession.shared.data(from: url)
        let decoder = JSONDecoder()
        let response = try decoder.decode(APIResponse.self, from: data)
        
        guard response.responseCode == 0 else {
            throw URLError(.badServerResponse)
        }
        
        return response.results
    }
}
