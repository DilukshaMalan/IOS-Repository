//
//  QuizView.swift
//  TapFrenzy
//
//  Trivia quiz game — 10 rounds, 4 answers per question,
//  strike bonus system, persistent high score.
//  Data from: https://opentdb.com/api.php?amount=10&type=multiple
//

import SwiftUI
import Observation

// MARK: ── JSON MODELS ───────────────────────────────────────────────────────

struct TriviaResponse: Decodable {
    let response_code: Int
    let results: [TriviaQuestion]
}

struct TriviaQuestion: Decodable {
    let category: String
    let difficulty: String
    let question: String
    let correct_answer: String
    let incorrect_answers: [String]

    // Decoded (HTML entities removed) computed properties
    var cleanQuestion: String   { question.htmlDecoded }
    var cleanCorrect: String    { correct_answer.htmlDecoded }
    var cleanCategory: String   { category.htmlDecoded }

    // All 4 answers shuffled — generated once via QuizRound
    func shuffledAnswers() -> [String] {
        (incorrect_answers.map { $0.htmlDecoded } + [correct_answer.htmlDecoded]).shuffled()
    }
}

// MARK: ── HTML ENTITY DECODER ────────────────────────────────────────────────

extension String {
    /// Strips common HTML entities returned by the Open Trivia DB API.
    var htmlDecoded: String {
        var s = self
        let entities: [(String, String)] = [
            ("&amp;",   "&"),
            ("&lt;",    "<"),
            ("&gt;",    ">"),
            ("&quot;",  "\""),
            ("&#039;",  "'"),
            ("&ldquo;", "\u{201C}"),
            ("&rdquo;", "\u{201D}"),
            ("&lsquo;", "\u{2018}"),
            ("&rsquo;", "\u{2019}"),
            ("&ndash;", "\u{2013}"),
            ("&mdash;", "\u{2014}"),
            ("&eacute;","é"),
            ("&egrave;","è"),
            ("&uuml;",  "ü"),
            ("&ouml;",  "ö"),
            ("&auml;",  "ä"),
            ("&ntilde;","ñ"),
            ("&deg;",   "°"),
            ("&pi;",    "π"),
            ("&Prime;", "″"),
        ]
        for (entity, char) in entities { s = s.replacingOccurrences(of: entity, with: char) }
        return s
    }
}

// MARK: ── QUIZ ROUND MODEL ───────────────────────────────────────────────────

/// A single round — question + pre-shuffled answers locked at creation.
struct QuizRound: Identifiable {
    let id: Int
    let question: TriviaQuestion
    let answers: [String]           // shuffled once, never changes

    init(id: Int, question: TriviaQuestion) {
        self.id = id
        self.question = question
        self.answers = question.shuffledAnswers()
    }
}

// MARK: ── ANSWER STATE ───────────────────────────────────────────────────────

enum AnswerState {
    case unanswered
    case correct
    case wrong
}

// MARK: ── QUIZ SERVICE ───────────────────────────────────────────────────────

@Observable
final class QuizService {

    enum LoadState: Equatable {
        case idle
        case loading
        case loaded([QuizRound])
        case failed(String)

        static func == (lhs: LoadState, rhs: LoadState) -> Bool {
            switch (lhs, rhs) {
            case (.idle, .idle):       return true
            case (.loading, .loading): return true
            case (.failed(let a), .failed(let b)): return a == b
            case (.loaded(let a), .loaded(let b)): return a.map(\.id) == b.map(\.id)
            default: return false
            }
        }
    }

    var loadState: LoadState = .idle   // @Observable tracks this automatically

    @MainActor
    func fetchQuestions() async {
        loadState = .loading

        guard let url = URL(string: "https://opentdb.com/api.php?amount=10&type=multiple") else {
            loadState = .failed("Invalid API URL.")
            return
        }

        do {
            let (data, response) = try await URLSession.shared.data(from: url)

            // HTTP error check
            if let http = response as? HTTPURLResponse, !(200...299).contains(http.statusCode) {
                loadState = .failed("Server returned error \(http.statusCode). Please try again.")
                return
            }

            let decoded = try JSONDecoder().decode(TriviaResponse.self, from: data)

            // API response_code: 0 = success, 1 = no results, 2 = invalid param, 5 = rate limit
            switch decoded.response_code {
            case 0:
                let rounds = decoded.results.enumerated().map { QuizRound(id: $0.offset, question: $0.element) }
                loadState = .loaded(rounds)
            case 1:
                loadState = .failed("No questions available right now. Try again shortly.")
            case 5:
                loadState = .failed("Too many requests. Please wait a moment and try again.")
            default:
                loadState = .failed("API error (code \(decoded.response_code)). Please try again.")
            }

        } catch let urlError as URLError {
            switch urlError.code {
            case .notConnectedToInternet:
                loadState = .failed("No internet connection. Check your network and try again.")
            case .timedOut:
                loadState = .failed("Request timed out. Please try again.")
            default:
                loadState = .failed("Network error: \(urlError.localizedDescription)")
            }
        } catch {
            loadState = .failed("Failed to read question data. Please try again.\n(\(error.localizedDescription))")
        }
    }
}

// MARK: ── MAIN QUIZ VIEW ─────────────────────────────────────────────────────

struct QuizView: View {

    // Persistent high score
    @AppStorage("quizHighScore") private var highScore: Int = 0

    // Service
    @State private var service = QuizService()

    // Game state
    @State private var rounds: [QuizRound] = []
    @State private var currentIndex: Int = 0
    @State private var score: Int = 0
    @State private var streak: Int = 0             // consecutive correct answers
    @State private var totalCorrect: Int = 0
    @State private var selectedAnswer: String? = nil
    @State private var answerState: AnswerState = .unanswered
    @State private var bonusMessage: String? = nil
    @State private var newHighScore: Bool = false
    @State private var showResult: Bool = false
    @State private var gameStartDate: Date = Date()

    // Points per correct answer
    private let basePoints = 10

    var currentRound: QuizRound? {
        guard currentIndex < rounds.count else { return nil }
        return rounds[currentIndex]
    }

    // MARK: Body
    var body: some View {
        ZStack {
            quizBackground

            switch service.loadState {
            case .idle:
                loadingView(message: "Getting ready…", showSpinner: false)
                    .onAppear { Task { await service.fetchQuestions() } }

            case .loading:
                loadingView(message: "Loading questions…", showSpinner: true)

            case .failed(let msg):
                errorView(message: msg)

            case .loaded:
                if showResult {
                    resultView
                } else if let round = currentRound {
                    questionView(round: round)
                }
            }
        }
        .ignoresSafeArea()
        .preferredColorScheme(.dark)
        .toolbar(.hidden, for: .tabBar)
        .onChange(of: service.loadState) { _, newState in
            if case .loaded(let r) = newState {
                rounds = r
                gameStartDate = Date()
            }
        }
    }

    // MARK: ── LOADING VIEW
    func loadingView(message: String, showSpinner: Bool) -> some View {
        VStack(spacing: 20) {
            if showSpinner {
                ProgressView()
                    .progressViewStyle(CircularProgressViewStyle(tint: .cyan))
                    .scaleEffect(1.6)
            } else {
                Image(systemName: "brain.head.profile")
                    .font(.system(size: 48))
                    .foregroundStyle(
                        LinearGradient(colors: [.cyan, .purple], startPoint: .top, endPoint: .bottom)
                    )
            }
            Text(message)
                .font(.system(size: 17, weight: .semibold, design: .rounded))
                .foregroundColor(.white.opacity(0.6))
        }
    }

    // MARK: ── ERROR VIEW
    func errorView(message: String) -> some View {
        VStack(spacing: 24) {
            Image(systemName: "wifi.exclamationmark")
                .font(.system(size: 44))
                .foregroundColor(.orange)

            Text("Oops!")
                .font(.system(size: 28, weight: .black, design: .rounded))
                .foregroundColor(.white)

            Text(message)
                .font(.system(size: 14, weight: .medium, design: .rounded))
                .foregroundColor(.white.opacity(0.55))
                .multilineTextAlignment(.center)
                .padding(.horizontal, 8)

            Button(action: {
                Task { await service.fetchQuestions() }
            }) {
                HStack(spacing: 8) {
                    Image(systemName: "arrow.clockwise")
                    Text("Try Again")
                }
                .font(.system(size: 16, weight: .bold, design: .rounded))
                .foregroundColor(.black)
                .padding(.horizontal, 32)
                .padding(.vertical, 14)
                .background(
                    LinearGradient(colors: [.cyan, Color(red: 0.2, green: 0.7, blue: 1.0)],
                                   startPoint: .leading, endPoint: .trailing)
                )
                .clipShape(RoundedRectangle(cornerRadius: 14))
                .shadow(color: .cyan.opacity(0.4), radius: 12)
            }
            .buttonStyle(QuizPressStyle())
        }
        .padding(32)
        .quizGlass()
        .padding(.horizontal, 32)
    }

    // MARK: ── QUESTION VIEW
    func questionView(round: QuizRound) -> some View {
        ScrollView(showsIndicators: false) {
            VStack(spacing: 0) {

                // HUD
                quizHUD
                    .padding(.bottom, 20)

                // Bonus streak banner
                if let bonus = bonusMessage {
                    Text(bonus)
                        .font(.system(size: 18, weight: .black, design: .rounded))
                        .foregroundStyle(
                            LinearGradient(colors: [.yellow, .orange], startPoint: .leading, endPoint: .trailing)
                        )
                        .padding(.horizontal, 20)
                        .padding(.vertical, 10)
                        .background(Color.yellow.opacity(0.14))
                        .clipShape(Capsule())
                        .overlay(Capsule().stroke(Color.yellow.opacity(0.4), lineWidth: 1))
                        .transition(.asymmetric(
                            insertion: .scale(scale: 0.7).combined(with: .opacity),
                            removal: .move(edge: .top).combined(with: .opacity)
                        ))
                        .padding(.bottom, 14)
                }

                // Category + difficulty
                HStack(spacing: 8) {
                    Text(round.question.cleanCategory)
                        .font(.system(size: 11, weight: .bold, design: .rounded))
                        .foregroundColor(.white.opacity(0.5))
                        .lineLimit(1)

                    Spacer()

                    difficultyBadge(round.question.difficulty)
                }
                .padding(.horizontal, 24)
                .padding(.bottom, 12)

                // Question card
                VStack(alignment: .leading, spacing: 0) {
                    Text("Question \(currentIndex + 1) of \(rounds.count)")
                        .font(.system(size: 11, weight: .bold, design: .rounded))
                        .foregroundColor(.white.opacity(0.35))
                        .tracking(1)
                        .padding(.bottom, 10)

                    Text(round.question.cleanQuestion)
                        .font(.system(size: 19, weight: .bold, design: .rounded))
                        .foregroundColor(.white)
                        .fixedSize(horizontal: false, vertical: true)
                        .lineSpacing(4)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(22)
                .quizGlass()
                .padding(.horizontal, 20)
                .padding(.bottom, 20)

                // Answer buttons
                VStack(spacing: 12) {
                    ForEach(round.answers, id: \.self) { answer in
                        answerButton(answer: answer, correct: round.question.cleanCorrect)
                    }
                }
                .padding(.horizontal, 20)
                .padding(.bottom, 30)

                // Next button (appears after answering)
                if answerState != .unanswered {
                    Button(action: advanceRound) {
                        HStack(spacing: 8) {
                            Text(currentIndex < rounds.count - 1 ? "Next Question" : "See Results")
                                .font(.system(size: 16, weight: .bold, design: .rounded))
                            Image(systemName: currentIndex < rounds.count - 1 ? "arrow.right" : "flag.checkered")
                                .font(.system(size: 14, weight: .bold))
                        }
                        .foregroundColor(.black)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 16)
                        .background(
                            LinearGradient(
                                colors: [Color(red: 0.1, green: 0.85, blue: 0.5), .cyan],
                                startPoint: .leading, endPoint: .trailing
                            )
                        )
                        .clipShape(RoundedRectangle(cornerRadius: 16))
                        .shadow(color: Color.green.opacity(0.4), radius: 14)
                    }
                    .buttonStyle(QuizPressStyle())
                    .padding(.horizontal, 20)
                    .padding(.bottom, 30)
                    .transition(.move(edge: .bottom).combined(with: .opacity))
                }
            }
            .padding(.top, 60)
        }
    }

    // MARK: ── ANSWER BUTTON
    func answerButton(answer: String, correct: String) -> some View {
        let isSelected = selectedAnswer == answer
        let isCorrect  = answer == correct

        // Colour logic after tap
        let bgColor: Color = {
            guard answerState != .unanswered else { return .clear }
            if isCorrect { return Color.green.opacity(0.22) }
            if isSelected { return Color.red.opacity(0.22) }
            return .clear
        }()

        let borderColor: Color = {
            guard answerState != .unanswered else { return Color.white.opacity(0.12) }
            if isCorrect { return Color.green.opacity(0.7) }
            if isSelected { return Color.red.opacity(0.7) }
            return Color.white.opacity(0.07)
        }()

        let textColor: Color = {
            guard answerState != .unanswered else { return .white }
            if isCorrect { return .green }
            if isSelected { return Color(red: 1.0, green: 0.4, blue: 0.4) }
            return Color.white.opacity(0.35)
        }()

        return Button(action: {
            guard answerState == .unanswered else { return }
            selectAnswer(answer, correct: correct)
        }) {
            HStack(spacing: 14) {
                // Result icon
                if answerState != .unanswered {
                    Image(systemName: isCorrect ? "checkmark.circle.fill" : (isSelected ? "xmark.circle.fill" : "circle"))
                        .font(.system(size: 16, weight: .bold))
                        .foregroundColor(isCorrect ? .green : (isSelected ? Color(red: 1.0, green: 0.4, blue: 0.4) : Color.white.opacity(0.15)))
                } else {
                    Circle()
                        .stroke(Color.white.opacity(0.2), lineWidth: 1.5)
                        .frame(width: 18, height: 18)
                }

                Text(answer)
                    .font(.system(size: 15, weight: .semibold, design: .rounded))
                    .foregroundColor(textColor)
                    .multilineTextAlignment(.leading)
                    .fixedSize(horizontal: false, vertical: true)

                Spacer()
            }
            .padding(.horizontal, 18)
            .padding(.vertical, 16)
            .background(
                RoundedRectangle(cornerRadius: 14)
                    .fill(.ultraThinMaterial)
                    .overlay(RoundedRectangle(cornerRadius: 14).fill(bgColor))
                    .overlay(RoundedRectangle(cornerRadius: 14).stroke(borderColor, lineWidth: 1.5))
            )
            .shadow(color: isCorrect && answerState != .unanswered ? Color.green.opacity(0.3) : .clear, radius: 10)
        }
        .buttonStyle(QuizPressStyle())
        .disabled(answerState != .unanswered)
        .animation(.easeInOut(duration: 0.25), value: answerState)
    }

    // MARK: ── HUD
    var quizHUD: some View {
        HStack(spacing: 0) {
            // Score
            VStack(spacing: 2) {
                Text("SCORE")
                    .font(.system(size: 9, weight: .bold, design: .rounded))
                    .foregroundColor(.white.opacity(0.35))
                    .tracking(1)
                Text("\(score)")
                    .font(.system(size: 24, weight: .black, design: .rounded))
                    .foregroundStyle(LinearGradient(colors: [.cyan, Color(red: 0.2, green: 0.7, blue: 1.0)],
                                                    startPoint: .leading, endPoint: .trailing))
            }
            .frame(maxWidth: .infinity)

            // Progress dots
            VStack(spacing: 6) {
                HStack(spacing: 5) {
                    ForEach(0..<rounds.count, id: \.self) { i in
                        Circle()
                            .fill(i < currentIndex ? Color.cyan :
                                  i == currentIndex ? Color.white :
                                  Color.white.opacity(0.18))
                            .frame(width: i == currentIndex ? 8 : 6,
                                   height: i == currentIndex ? 8 : 6)
                            .animation(.spring(), value: currentIndex)
                    }
                }
                Text("\(currentIndex + 1) / \(rounds.count)")
                    .font(.system(size: 10, weight: .bold, design: .rounded))
                    .foregroundColor(.white.opacity(0.35))
            }
            .frame(maxWidth: .infinity)

            // Streak
            VStack(spacing: 2) {
                Text("STREAK")
                    .font(.system(size: 9, weight: .bold, design: .rounded))
                    .foregroundColor(.white.opacity(0.35))
                    .tracking(1)
                HStack(spacing: 3) {
                    Text("\(streak)")
                        .font(.system(size: 24, weight: .black, design: .rounded))
                        .foregroundColor(streak >= 3 ? .orange : .white)
                    if streak >= 3 {
                        Text("🔥")
                            .font(.system(size: 18))
                    }
                }
            }
            .frame(maxWidth: .infinity)
        }
        .padding(.vertical, 14)
        .padding(.horizontal, 20)
        .background(Color.black.opacity(0.3))
        .overlay(Divider().background(Color.white.opacity(0.07)), alignment: .bottom)
    }

    // MARK: ── RESULT VIEW
    var resultView: some View {
        ScrollView(showsIndicators: false) {
            VStack(spacing: 24) {

                // Trophy / emoji header
                Text(resultEmoji)
                    .font(.system(size: 64))
                    .padding(.top, 20)

                Text("QUIZ COMPLETE!")
                    .font(.system(size: 28, weight: .black, design: .rounded))
                    .foregroundStyle(
                        LinearGradient(colors: [.cyan, .purple], startPoint: .leading, endPoint: .trailing)
                    )

                // New high score banner
                if newHighScore {
                    HStack(spacing: 8) {
                        Image(systemName: "trophy.fill")
                            .foregroundColor(.yellow)
                        Text("NEW HIGH SCORE!")
                            .font(.system(size: 15, weight: .black, design: .rounded))
                            .foregroundColor(.yellow)
                    }
                    .padding(.horizontal, 20)
                    .padding(.vertical, 10)
                    .background(Color.yellow.opacity(0.15))
                    .clipShape(Capsule())
                    .overlay(Capsule().stroke(Color.yellow.opacity(0.45), lineWidth: 1))
                    .transition(.scale.combined(with: .opacity))
                }

                // Final score big
                VStack(spacing: 4) {
                    Text("\(score)")
                        .font(.system(size: 80, weight: .black, design: .rounded))
                        .foregroundStyle(
                            LinearGradient(colors: [.cyan, .purple], startPoint: .top, endPoint: .bottom)
                        )
                    Text("points")
                        .font(.system(size: 14, weight: .medium, design: .rounded))
                        .foregroundColor(.white.opacity(0.4))
                }

                // Stats grid
                HStack(spacing: 12) {
                    resultStat(label: "Correct", value: "\(totalCorrect)/\(rounds.count)", color: .green)
                    resultStat(label: "Best Streak", value: "\(streak)🔥", color: .orange)
                    resultStat(label: "All-Time Best", value: "\(highScore)", color: .yellow)
                }
                .padding(.horizontal, 20)

                Text(resultComment)
                    .font(.system(size: 14, weight: .semibold, design: .rounded))
                    .italic()
                    .foregroundColor(.white.opacity(0.45))
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 20)

                // Buttons
                VStack(spacing: 12) {
                    Button(action: restartGame) {
                        Text("Play Again")
                            .font(.system(size: 17, weight: .bold, design: .rounded))
                            .foregroundColor(.black)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 16)
                            .background(
                                LinearGradient(colors: [.green, .cyan], startPoint: .leading, endPoint: .trailing)
                            )
                            .clipShape(RoundedRectangle(cornerRadius: 16))
                            .shadow(color: .green.opacity(0.4), radius: 12)
                    }
                    .buttonStyle(QuizPressStyle())

                    Button(action: restartGame) {
                        Text("New Questions")
                            .font(.system(size: 15, weight: .semibold, design: .rounded))
                            .foregroundColor(.white.opacity(0.45))
                    }
                }
                .padding(.horizontal, 24)

                // Share score
                ShareLink(
                    item: "I scored \(score) points in Quiz Brain! 🧠 Got \(totalCorrect)/\(rounds.count) correct! #TapVerse",
                    subject: Text("My Quiz Brain Score")
                ) {
                    HStack(spacing: 8) {
                        Image(systemName: "square.and.arrow.up")
                            .font(.system(size: 14, weight: .bold))
                        Text("Share Score")
                            .font(.system(size: 15, weight: .bold, design: .rounded))
                    }
                    .foregroundColor(.cyan)
                    .padding(.vertical, 10)
                    .frame(maxWidth: .infinity)
                    .background(Color.cyan.opacity(0.10))
                    .clipShape(RoundedRectangle(cornerRadius: 12))
                    .overlay(RoundedRectangle(cornerRadius: 12).stroke(Color.cyan.opacity(0.35), lineWidth: 1))
                }
                .padding(.horizontal, 24)
                .padding(.bottom, 40)
            }
        }
        .padding(.top, 60)
    }

    // MARK: ── DIFFICULTY BADGE
    func difficultyBadge(_ difficulty: String) -> some View {
        let color: Color = difficulty == "easy" ? .green : difficulty == "medium" ? .yellow : .red
        return Text(difficulty.uppercased())
            .font(.system(size: 10, weight: .black, design: .rounded))
            .foregroundColor(color)
            .padding(.horizontal, 10)
            .padding(.vertical, 5)
            .background(color.opacity(0.14))
            .clipShape(Capsule())
            .overlay(Capsule().stroke(color.opacity(0.4), lineWidth: 1))
    }

    // MARK: ── RESULT STAT CARD
    func resultStat(label: String, value: String, color: Color) -> some View {
        VStack(spacing: 4) {
            Text(value)
                .font(.system(size: 20, weight: .black, design: .rounded))
                .foregroundColor(color)
            Text(label)
                .font(.system(size: 10, weight: .bold, design: .rounded))
                .foregroundColor(.white.opacity(0.35))
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 14)
        .quizGlass()
    }

    // MARK: ── GAME LOGIC

    func selectAnswer(_ answer: String, correct: String) {
        selectedAnswer = answer
        let isCorrect = answer == correct

        withAnimation(.easeInOut(duration: 0.2)) {
            answerState = isCorrect ? .correct : .wrong
        }

        if isCorrect {
            streak += 1
            totalCorrect += 1

            // Bonus points for streaks
            var bonus = 0
            var bonusMsg: String? = nil
            if streak == 3 {
                bonus = 5
                bonusMsg = "🔥 3-Streak! +5 Bonus"
            } else if streak == 5 {
                bonus = 10
                bonusMsg = "⚡ 5-Streak! +10 Bonus"
            } else if streak > 5 && streak % 5 == 0 {
                bonus = 15
                bonusMsg = "🏆 \(streak)-Streak! +15 Bonus"
            }

            score += basePoints + bonus

            if bonusMsg != nil {
                withAnimation(.spring(response: 0.3)) { bonusMessage = bonusMsg }
                DispatchQueue.main.asyncAfter(deadline: .now() + 1.8) {
                    withAnimation(.easeOut(duration: 0.3)) { bonusMessage = nil }
                }
            }
        } else {
            streak = 0
            withAnimation { bonusMessage = nil }
        }
    }

    func advanceRound() {
        withAnimation(.easeInOut(duration: 0.2)) {
            bonusMessage = nil
        }

        if currentIndex < rounds.count - 1 {
            withAnimation(.spring(response: 0.35)) {
                currentIndex += 1
                selectedAnswer = nil
                answerState = .unanswered
            }
        } else {
            // Game over — save high score
            if score > highScore {
                highScore = score
                newHighScore = true
            }
            // Save session
            let duration = Int(Date().timeIntervalSince(gameStartDate))
            SessionStore.shared.saveSession(
                game: "Quiz Brain",
                score: score,
                durationSeconds: max(duration, rounds.count * 10)
            )
            withAnimation(.spring()) { showResult = true }
        }
    }

    func restartGame() {
        // Reset state then fetch fresh questions
        currentIndex = 0
        score = 0
        streak = 0
        totalCorrect = 0
        selectedAnswer = nil
        answerState = .unanswered
        bonusMessage = nil
        newHighScore = false
        showResult = false
        rounds = []
        Task { await service.fetchQuestions() }
    }

    // MARK: ── RESULT COPY

    var resultEmoji: String {
        let pct = Double(totalCorrect) / Double(max(rounds.count, 1))
        switch pct {
        case 0.9...: return "🏆"
        case 0.7...: return "🎯"
        case 0.5...: return "👍"
        default:     return "📚"
        }
    }

    var resultComment: String {
        let pct = Double(totalCorrect) / Double(max(rounds.count, 1))
        switch pct {
        case 0.9...: return "Outstanding! You're a trivia master."
        case 0.7...: return "Great job! Sharp knowledge."
        case 0.5...: return "Not bad! Keep learning."
        default:     return "Better luck next time. Give it another go!"
        }
    }

    // MARK: ── BACKGROUND
    var quizBackground: some View {
        ZStack {
            LinearGradient(
                colors: [
                    Color(red: 0.04, green: 0.03, blue: 0.16),
                    Color(red: 0.08, green: 0.03, blue: 0.22),
                    Color(red: 0.02, green: 0.09, blue: 0.20)
                ],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            Circle()
                .fill(Color(red: 0.3, green: 0.1, blue: 0.9).opacity(0.20))
                .frame(width: 340, height: 340)
                .blur(radius: 90)
                .offset(x: -110, y: -200)
            Circle()
                .fill(Color(red: 0.0, green: 0.5, blue: 0.9).opacity(0.16))
                .frame(width: 280, height: 280)
                .blur(radius: 70)
                .offset(x: 130, y: 260)
        }
        .ignoresSafeArea()
    }
}

// MARK: ── GLASS MODIFIER (local to Quiz) ────────────────────────────────────

struct QuizGlassModifier: ViewModifier {
    func body(content: Content) -> some View {
        content
            .background(
                RoundedRectangle(cornerRadius: 18)
                    .fill(.ultraThinMaterial)
                    .overlay(
                        RoundedRectangle(cornerRadius: 18)
                            .stroke(
                                LinearGradient(
                                    colors: [Color.white.opacity(0.35), Color.white.opacity(0.07)],
                                    startPoint: .topLeading,
                                    endPoint: .bottomTrailing
                                ),
                                lineWidth: 1.2
                            )
                    )
                    .shadow(color: .black.opacity(0.25), radius: 18, x: 0, y: 8)
            )
    }
}

extension View {
    func quizGlass() -> some View { modifier(QuizGlassModifier()) }
}

// MARK: ── PRESS STYLE ────────────────────────────────────────────────────────

struct QuizPressStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .scaleEffect(configuration.isPressed ? 0.95 : 1.0)
            .animation(.spring(response: 0.18, dampingFraction: 0.6), value: configuration.isPressed)
    }
}

// MARK: ── PREVIEW ────────────────────────────────────────────────────────────

#Preview {
    QuizView()
}
