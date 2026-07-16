import SwiftUI

struct DailyChallengeView: View {
    @Environment(\.dismiss) var dismiss
    @StateObject private var challengeManager = DailyChallengeManager()
    @State private var selectedGame: GameMode?
    
    @StateObject private var statsVM: StatsVM
    @StateObject private var tapVM: TapFrenzyVM
    @StateObject private var lightVM: LightItUpVM
    @StateObject private var quizVM: QuizRushVM

    init() {
        let stats = StatsVM()
        _statsVM = StateObject(wrappedValue: stats)
        _tapVM = StateObject(wrappedValue: TapFrenzyVM(statsVM: stats))
        _lightVM = StateObject(wrappedValue: LightItUpVM(statsVM: stats))
        _quizVM = StateObject(wrappedValue: QuizRushVM(statsVM: stats))
    }
    
    var body: some View {
        ZStack {
            // Background
            spaceBackground
            
            VStack(spacing: 0) {
                // Header
                headerView
                
                ScrollView(showsIndicators: false) {
                    VStack(spacing: 20) {
                        if let challenge = challengeManager.todayChallenge {
                            // Today's Challenge
                            todayChallengeCard(challenge)
                            
                            // Stats
                            statsView
                            
                            // Completed Challenges
                            if !challengeManager.completedChallenges.isEmpty {
                                completedChallengesView
                            }
                        } else {
                            Text("No challenge available today")
                                .foregroundColor(.secondary)
                                .padding(.top, 40)
                        }
                    }
                    .padding(.horizontal, 20)
                    .padding(.bottom, 30)
                }
            }
        }
        .preferredColorScheme(.dark)
        .navigationBarHidden(true)
        .toolbar(.hidden, for: .tabBar)
        .sheet(item: $selectedGame) { game in
            NavigationView {
                gameDestination(for: game)
                    .navigationBarHidden(true)
            }
        }
    }
    
    // MARK: - Game Destination
    @ViewBuilder
    func gameDestination(for game: GameMode) -> some View {
        switch game {
        case .tapFrenzy:
            TapFrenzyView(vm: tapVM)
                .onDisappear {
                    checkChallengeCompletion()
                }
        case .lightItUp:
            LightItUpView(vm: lightVM)
                .onDisappear {
                    checkChallengeCompletion()
                }
        case .quizRush:
            QuizRushView(vm: quizVM)
                .onDisappear {
                    checkChallengeCompletion()
                }
        }
    }
    
    // MARK: - Check Challenge Completion
    func checkChallengeCompletion() {
        guard let challenge = challengeManager.todayChallenge else { return }
        
        // Get the high score for the game mode
        let highScore = getHighScore(for: challenge.gameMode)
        
        // If high score meets or exceeds target, complete the challenge
        if highScore >= challenge.targetScore && !challenge.isCompleted {
            challengeManager.completeChallenge(challenge)
        }
    }
    
    func getHighScore(for gameMode: GameMode) -> Int {
        let key: String
        switch gameMode {
        case .tapFrenzy:
            key = "TapFrenzyHighScore"
        case .lightItUp:
            key = "LightItUpHighScore"
        case .quizRush:
            key = "QuizRushHighScore"
        }
        return UserDefaults.standard.integer(forKey: key)
    }
    
    // MARK: - Header
    var headerView: some View {
        HStack {
            Button(action: { dismiss() }) {
                HStack(spacing: 4) {
                    Image(systemName: "chevron.left")
                        .font(.system(size: 16, weight: .semibold))
                    Text("Back")
                        .font(.system(size: 14, weight: .medium))
                }
                .foregroundColor(.white.opacity(0.7))
                .padding(.horizontal, 12)
                .padding(.vertical, 8)
                .background(.ultraThinMaterial)
                .cornerRadius(8)
            }
            
            Spacer()
            
            VStack(alignment: .trailing, spacing: 0) {
                Text("DAILY")
                    .font(.system(size: 10, weight: .bold, design: .rounded))
                    .foregroundColor(.white.opacity(0.3))
                    .tracking(2)
                Text("CHALLENGES")
                    .font(.system(size: 18, weight: .black, design: .rounded))
                    .foregroundStyle(
                        LinearGradient(colors: [.yellow, .orange], startPoint: .leading, endPoint: .trailing)
                    )
            }
            
            Spacer()
            
            // Refresh button
            Button(action: {
                challengeManager.generateTodaysChallenge()
                checkChallengeCompletion()
            }) {
                Image(systemName: "arrow.clockwise")
                    .font(.system(size: 18, weight: .semibold))
                    .foregroundColor(.cyan)
                    .padding(10)
                    .background(.ultraThinMaterial)
                    .clipShape(Circle())
            }
        }
        .padding(.horizontal, 20)
        .padding(.top, 60)
        .padding(.bottom, 20)
        .background(Color.black.opacity(0.3))
    }
    
    // MARK: - Today's Challenge Card
    func todayChallengeCard(_ challenge: DailyChallenge) -> some View {
        VStack(alignment: .leading, spacing: 16) {
            // Status Badge
            HStack {
                Image(systemName: challenge.isCompleted ? "checkmark.circle.fill" : "star.circle.fill")
                    .foregroundColor(challenge.isCompleted ? .green : .yellow)
                    .font(.system(size: 22))
                
                Text(challenge.isCompleted ? "Completed! 🎉" : "Today's Challenge")
                    .font(.system(size: 16, weight: .bold, design: .rounded))
                    .foregroundColor(challenge.isCompleted ? .green : .yellow)
                
                Spacer()
                
                Text("🔥")
                    .font(.system(size: 20))
            }
            
            Divider()
                .background(Color.white.opacity(0.1))
            
            // Challenge Content
            VStack(alignment: .leading, spacing: 12) {
                HStack {
                    Image(systemName: challenge.gameMode.iconName)
                        .foregroundColor(challenge.gameMode.color)
                        .font(.system(size: 24))
                    
                    Text(challenge.gameMode.rawValue)
                        .font(.system(size: 18, weight: .bold, design: .rounded))
                        .foregroundColor(.white)
                    
                    Spacer()
                    
                    Text("🎯 \(challenge.targetScore)")
                        .font(.system(size: 16, weight: .black, design: .rounded))
                        .foregroundColor(.yellow)
                }
                
                Text(challenge.description)
                    .font(.system(size: 14, weight: .medium, design: .rounded))
                    .foregroundColor(.white.opacity(0.7))
                
                Text("Reward: \(challenge.reward)")
                    .font(.system(size: 13, weight: .semibold, design: .rounded))
                    .foregroundColor(.green)
            }
            
            // Progress Bar
            VStack(spacing: 4) {
                HStack {
                    Text("Progress")
                        .font(.system(size: 12, weight: .medium, design: .rounded))
                        .foregroundColor(.white.opacity(0.5))
                    
                    Spacer()
                    
                    if challenge.isCompleted {
                        Text("100%")
                            .font(.system(size: 12, weight: .bold, design: .rounded))
                            .foregroundColor(.green)
                    } else {
                        let progress = getProgress(for: challenge)
                        Text("\(Int(progress * 100))%")
                            .font(.system(size: 12, weight: .bold, design: .rounded))
                            .foregroundColor(.yellow)
                    }
                }
                
                GeometryReader { geometry in
                    ZStack(alignment: .leading) {
                        RoundedRectangle(cornerRadius: 6)
                            .fill(Color.white.opacity(0.1))
                            .frame(height: 8)
                        
                        RoundedRectangle(cornerRadius: 6)
                            .fill(
                                LinearGradient(
                                    colors: challenge.isCompleted ? [.green, .cyan] : [.yellow, .orange],
                                    startPoint: .leading,
                                    endPoint: .trailing
                                )
                            )
                            .frame(width: challenge.isCompleted ? geometry.size.width : geometry.size.width * getProgress(for: challenge), height: 8)
                            .animation(.easeInOut(duration: 0.5), value: challenge.isCompleted)
                    }
                }
                .frame(height: 8)
            }
            
            // Action Button
            if !challenge.isCompleted {
                Button(action: {
                    selectedGame = challenge.gameMode
                }) {
                    Text("Play Now →")
                        .font(.system(size: 16, weight: .bold, design: .rounded))
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 14)
                        .background(
                            LinearGradient(
                                colors: [.blue, .purple],
                                startPoint: .leading,
                                endPoint: .trailing
                            )
                        )
                        .cornerRadius(12)
                }
                .buttonStyle(QuietButtonStyle())
            } else {
                HStack {
                    Spacer()
                    Image(systemName: "checkmark.circle.fill")
                        .foregroundColor(.green)
                    Text("Challenge Complete!")
                        .font(.system(size: 16, weight: .bold, design: .rounded))
                        .foregroundColor(.green)
                    Spacer()
                }
                .padding(.vertical, 14)
                .background(Color.green.opacity(0.1))
                .cornerRadius(12)
                .overlay(
                    RoundedRectangle(cornerRadius: 12)
                        .stroke(Color.green.opacity(0.3), lineWidth: 1)
                )
            }
        }
        .padding(20)
        .background(
            RoundedRectangle(cornerRadius: 20)
                .fill(.ultraThinMaterial)
                .overlay(
                    RoundedRectangle(cornerRadius: 20)
                        .stroke(
                            LinearGradient(
                                colors: [Color.white.opacity(0.2), Color.white.opacity(0.05)],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            ),
                            lineWidth: 1
                        )
                )
                .shadow(color: .black.opacity(0.2), radius: 20)
        )
    }
    
    // MARK: - Get Progress
    func getProgress(for challenge: DailyChallenge) -> Double {
        let highScore = getHighScore(for: challenge.gameMode)
        return min(Double(highScore) / Double(challenge.targetScore), 1.0)
    }
    
    // MARK: - Stats View
    var statsView: some View {
        HStack(spacing: 12) {
            StatCard(
                icon: "flame.fill",
                value: "\(challengeManager.completedChallenges.count)",
                label: "Completed",
                color: .orange
            )
            
            StatCard(
                icon: "trophy.fill",
                value: "\(challengeManager.completedChallenges.count * 50)",
                label: "Total Points",
                color: .yellow
            )
            
            StatCard(
                icon: "star.fill",
                value: "\(challengeManager.completedChallenges.count)",
                label: "Streak",
                color: .purple
            )
        }
    }
    
    // MARK: - Completed Challenges
    var completedChallengesView: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("🏆 Previous Challenges")
                .font(.system(size: 18, weight: .bold, design: .rounded))
                .foregroundColor(.white)
            
            ForEach(challengeManager.completedChallenges.prefix(5)) { challenge in
                HStack {
                    Image(systemName: challenge.gameMode.iconName)
                        .foregroundColor(challenge.gameMode.color)
                        .font(.system(size: 16))
                    
                    VStack(alignment: .leading, spacing: 2) {
                        Text(challenge.title)
                            .font(.system(size: 14, weight: .semibold, design: .rounded))
                            .foregroundColor(.white)
                        Text(challenge.formattedDate)
                            .font(.system(size: 11, weight: .medium, design: .rounded))
                            .foregroundColor(.white.opacity(0.4))
                    }
                    
                    Spacer()
                    
                    Image(systemName: "checkmark.circle.fill")
                        .foregroundColor(.green)
                        .font(.system(size: 16))
                }
                .padding(.vertical, 8)
                .padding(.horizontal, 12)
                .background(Color.white.opacity(0.05))
                .cornerRadius(8)
            }
        }
        .padding(20)
        .background(
            RoundedRectangle(cornerRadius: 20)
                .fill(.ultraThinMaterial)
                .overlay(
                    RoundedRectangle(cornerRadius: 20)
                        .stroke(Color.white.opacity(0.05), lineWidth: 1)
                )
        )
    }
    
    // MARK: - Background
    var spaceBackground: some View {
        ZStack {
            LinearGradient(
                colors: [
                    Color(red: 0.03, green: 0.03, blue: 0.15),
                    Color(red: 0.06, green: 0.02, blue: 0.20),
                    Color(red: 0.01, green: 0.08, blue: 0.18)
                ],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            Circle()
                .fill(Color(red: 0.0, green: 0.4, blue: 1.0).opacity(0.18))
                .frame(width: 360, height: 360)
                .blur(radius: 90)
                .offset(x: -120, y: -200)
            Circle()
                .fill(Color.purple.opacity(0.14))
                .frame(width: 280, height: 280)
                .blur(radius: 70)
                .offset(x: 130, y: 260)
        }
        .ignoresSafeArea()
    }
}

// MARK: - Stat Card
struct StatCard: View {
    let icon: String
    let value: String
    let label: String
    let color: Color
    
    var body: some View {
        VStack(spacing: 6) {
            Image(systemName: icon)
                .font(.system(size: 18))
                .foregroundColor(color)
            
            Text(value)
                .font(.system(size: 22, weight: .black, design: .rounded))
                .foregroundColor(.white)
            
            Text(label)
                .font(.system(size: 10, weight: .medium, design: .rounded))
                .foregroundColor(.white.opacity(0.4))
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 14)
        .background(
            RoundedRectangle(cornerRadius: 14)
                .fill(.ultraThinMaterial)
                .overlay(
                    RoundedRectangle(cornerRadius: 14)
                        .stroke(Color.white.opacity(0.05), lineWidth: 1)
                )
        )
    }
}

// MARK: - Quiet Button Style
struct QuietButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .scaleEffect(configuration.isPressed ? 0.97 : 1.0)
    }
}
