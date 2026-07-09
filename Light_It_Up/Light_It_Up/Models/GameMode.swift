import Foundation
import SwiftUI

enum GameMode: String, CaseIterable, Identifiable, Codable {
    case tapFrenzy = "Tap Frenzy"
    case lightItUp = "Light It Up"
    case quizRush = "Quiz Rush"
    
    var id: String { self.rawValue }
    
    var iconName: String {
        switch self {
        case .tapFrenzy: return "hand.tap.fill"
        case .lightItUp: return "lightbulb.fill"
        case .quizRush: return "questionmark.circle.fill"
        }
    }
    
    var color: Color {
        switch self {
        case .tapFrenzy: return .blue
        case .lightItUp: return .yellow
        case .quizRush: return .green
        }
    }
}

