import SwiftUI

struct HomeTab: View {
    @StateObject private var statsVM = StatsVM()
    @StateObject private var tapVM: TapFrenzyVM
    @StateObject private var lightVM: LightItUpVM
    @StateObject private var quizVM: QuizRushVM
    @State private var showDailyChallenge = false
    
    @AppStorage("tapFrenzyHighScore") private var tapFrenzyBest: Int = 0
    @AppStorage("lightItUpHighScore") private var lightItUpBest: Int = 0
    @AppStorage("QuizRushHighScore") private var quizBest: Int = 0
    
    init() {
        let stats = StatsVM()
        _statsVM = StateObject(wrappedValue: stats)
        _tapVM = StateObject(wrappedValue: TapFrenzyVM(statsVM: stats))
        _lightVM = StateObject(wrappedValue: LightItUpVM(statsVM: stats))
        _quizVM = StateObject(wrappedValue: QuizRushVM(statsVM: stats))
    }
    
    var body: some View {
        NavigationStack {
            ZStack {
                homeBackground
                
                ScrollView(showsIndicators: false) {
                    VStack(spacing: 0) {
                        // Title Section
                        VStack(spacing: 6) {
                            Text("PLAY")
                                .font(.system(size: 11, weight: .bold, design: .rounded))
                                .foregroundColor(.white.opacity(0.30))
                                .tracking(8)
                            
                            HStack(spacing: 0) {
                                Text("PLAY")
                                    .font(.system(size: 42, weight: .black, design: .rounded))
                                    .foregroundStyle(
                                        LinearGradient(
                                            colors: [Color(red: 0.2, green: 0.7, blue: 1.0), .cyan],
                                            startPoint: .leading, endPoint: .trailing
                                        )
                                    )
                                Text("HUB")
                                    .font(.system(size: 42, weight: .black, design: .rounded))
                                    .foregroundStyle(
                                        LinearGradient(
                                            colors: [.purple, Color(red: 0.6, green: 0.2, blue: 1.0)],
                                            startPoint: .leading, endPoint: .trailing
                                        )
                                    )
                            }
                            
                            Text("choose your game")
                                .font(.system(size: 13, weight: .medium, design: .rounded))
                                .foregroundColor(.white.opacity(0.30))
                        }
                        .padding(.top, 24)
                        .padding(.bottom, 28)
                        
                        // Game Tiles
                        VStack(spacing: 14) {
                            NavigationLink(destination: TapFrenzyView(vm: tapVM)) {
                                GameTile(
                                    title: "Tap Frenzy",
                                    subtitle: "Tap the button before it runs away",
                                    tag: "REFLEXES",
                                    icon: "hand.tap.fill",
                                    accentTop: Color(red: 0.1, green: 0.55, blue: 1.0),
                                    accentBottom: Color(red: 0.4, green: 0.1, blue: 0.9),
                                    stats: [("20s", "Time"), ("+1/-1", "Points")],
                                    highScore: tapFrenzyBest
                                )
                            }
                            .buttonStyle(HomeTilePress())
                            
                            NavigationLink(destination: LightItUpView(vm: lightVM)) {
                                GameTile(
                                    title: "Light It Up",
                                    subtitle: "Tap lit tiles before they go dark",
                                    tag: "REFLEX",
                                    icon: "lightbulb.fill",
                                    accentTop: Color(red: 0.0, green: 0.75, blue: 0.85),
                                    accentBottom: Color(red: 0.1, green: 0.35, blue: 0.9),
                                    stats: [("4", "Levels"), ("6×6", "Grid")],
                                    highScore: lightItUpBest
                                )
                            }
                            .buttonStyle(HomeTilePress())
                            
                            NavigationLink(destination: QuizRushView(vm: quizVM)) {
                                GameTile(
                                    title: "Quiz Rush",
                                    subtitle: "Answer trivia questions, build your streak",
                                    tag: "TRIVIA",
                                    icon: "brain.head.profile",
                                    accentTop: Color(red: 0.6, green: 0.2, blue: 1.0),
                                    accentBottom: Color(red: 0.9, green: 0.1, blue: 0.5),
                                    stats: [("10", "Questions"), ("×3🔥", "Streak")],
                                    highScore: quizBest
                                )
                            }
                            .buttonStyle(HomeTilePress())
                        }
                        .padding(.horizontal, 20)
                        
                        // Footer
                        Text("3 games · more coming soon")
                            .font(.system(size: 11, weight: .medium, design: .rounded))
                            .foregroundColor(.white.opacity(0.18))
                            .padding(.top, 28)
                            .padding(.bottom, 40)
                    }
                }
            }
            .ignoresSafeArea(edges: .top)
            .toolbar {
                // Bell - Daily Challenges (now navigates to DailyChallengeView)
                ToolbarItem(placement: .topBarLeading) {
                    NavigationLink(destination: DailyChallengeView()) {
                        ZStack {
                            Circle()
                                .fill(Color.orange.opacity(0.14))
                                .frame(width: 36, height: 36)
                            Circle()
                                .stroke(Color.orange.opacity(0.28), lineWidth: 1)
                                .frame(width: 36, height: 36)
                            Image(systemName: "bell.fill")
                                .font(.system(size: 15, weight: .semibold))
                                .foregroundStyle(
                                    LinearGradient(colors: [.yellow, .orange], startPoint: .top, endPoint: .bottom)
                                )
                        }
                    }
                }
                
                // Trophy - High Scores
                ToolbarItem(placement: .topBarTrailing) {
                    NavigationLink(destination: StatsTab().environmentObject(statsVM)) {
                        ZStack {
                            Circle()
                                .fill(Color.yellow.opacity(0.12))
                                .frame(width: 36, height: 36)
                            Circle()
                                .stroke(Color.yellow.opacity(0.22), lineWidth: 1)
                                .frame(width: 36, height: 36)
                            Image(systemName: "trophy.fill")
                                .font(.system(size: 15, weight: .semibold))
                                .foregroundStyle(
                                    LinearGradient(colors: [.yellow, .orange], startPoint: .top, endPoint: .bottom)
                                )
                        }
                    }
                }
            }
            .toolbarBackground(.hidden, for: .navigationBar)
        }
        .preferredColorScheme(.dark)
    }
    
    // MARK: - Background
    var homeBackground: some View {
        ZStack {
            LinearGradient(
                colors: [
                    Color(red: 0.03, green: 0.03, blue: 0.14),
                    Color(red: 0.06, green: 0.02, blue: 0.20),
                    Color(red: 0.02, green: 0.08, blue: 0.18)
                ],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            Circle()
                .fill(Color(red: 0.1, green: 0.4, blue: 1.0).opacity(0.18))
                .frame(width: 380, height: 380)
                .blur(radius: 100)
                .offset(x: -130, y: -220)
            Circle()
                .fill(Color.purple.opacity(0.16))
                .frame(width: 300, height: 300)
                .blur(radius: 80)
                .offset(x: 140, y: 280)
            Circle()
                .fill(Color.cyan.opacity(0.10))
                .frame(width: 200, height: 200)
                .blur(radius: 60)
                .offset(x: 60, y: 60)
        }
        .ignoresSafeArea()
    }
}

// MARK: - Game Tile
struct GameTile: View {
    let title: String
    let subtitle: String
    let tag: String
    let icon: String
    let accentTop: Color
    let accentBottom: Color
    let stats: [(String, String)]
    let highScore: Int
    
    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            HStack(alignment: .center, spacing: 10) {
                Text(tag)
                    .font(.system(size: 10, weight: .black, design: .rounded))
                    .foregroundColor(accentTop)
                    .tracking(2)
                    .padding(.horizontal, 10)
                    .padding(.vertical, 5)
                    .background(accentTop.opacity(0.14))
                    .clipShape(Capsule())
                    .overlay(Capsule().stroke(accentTop.opacity(0.35), lineWidth: 1))
                
                Spacer()
                
                if highScore > 0 {
                    HStack(spacing: 4) {
                        Image(systemName: "trophy.fill")
                            .font(.system(size: 9, weight: .bold))
                            .foregroundColor(.yellow)
                        Text("\(highScore)")
                            .font(.system(size: 12, weight: .black, design: .rounded))
                            .foregroundColor(.yellow)
                    }
                    .padding(.horizontal, 9)
                    .padding(.vertical, 5)
                    .background(Color.yellow.opacity(0.12))
                    .clipShape(Capsule())
                    .overlay(Capsule().stroke(Color.yellow.opacity(0.30), lineWidth: 1))
                }
                
                ZStack {
                    Circle()
                        .fill(
                            LinearGradient(
                                colors: [accentTop.opacity(0.28), accentBottom.opacity(0.14)],
                                startPoint: .topLeading, endPoint: .bottomTrailing
                            )
                        )
                        .frame(width: 44, height: 44)
                    Image(systemName: icon)
                        .font(.system(size: 18, weight: .semibold))
                        .foregroundColor(accentTop)
                }
            }
            .padding(.bottom, 14)
            
            Text(title)
                .font(.system(size: 22, weight: .black, design: .rounded))
                .foregroundColor(.white)
                .padding(.bottom, 4)
            
            Text(subtitle)
                .font(.system(size: 12, weight: .medium, design: .rounded))
                .foregroundColor(.white.opacity(0.42))
                .lineLimit(1)
                .padding(.bottom, 16)
            
            Rectangle()
                .fill(accentTop.opacity(0.15))
                .frame(height: 1)
                .padding(.bottom, 14)
            
            HStack(spacing: 0) {
                ForEach(Array(stats.enumerated()), id: \.offset) { i, stat in
                    VStack(spacing: 3) {
                        Text(stat.0)
                            .font(.system(size: 15, weight: .black, design: .rounded))
                            .foregroundColor(accentTop)
                            .minimumScaleFactor(0.7)
                            .lineLimit(1)
                        Text(stat.1)
                            .font(.system(size: 10, weight: .semibold, design: .rounded))
                            .foregroundColor(.white.opacity(0.32))
                    }
                    .frame(maxWidth: .infinity)
                    
                    if i < stats.count - 1 {
                        Rectangle()
                            .fill(Color.white.opacity(0.08))
                            .frame(width: 1, height: 26)
                    }
                }
            }
            .padding(.bottom, 12)
            
            HStack {
                Spacer()
                HStack(spacing: 5) {
                    Text("Play")
                        .font(.system(size: 12, weight: .bold, design: .rounded))
                        .foregroundColor(accentTop.opacity(0.65))
                    Image(systemName: "chevron.right")
                        .font(.system(size: 10, weight: .bold))
                        .foregroundColor(accentTop.opacity(0.45))
                }
            }
        }
        .padding(18)
        .background(
            RoundedRectangle(cornerRadius: 22)
                .fill(.ultraThinMaterial)
                .overlay(
                    RoundedRectangle(cornerRadius: 22)
                        .fill(
                            LinearGradient(
                                colors: [accentTop.opacity(0.18), accentBottom.opacity(0.08)],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )
                )
                .overlay(
                    RoundedRectangle(cornerRadius: 22)
                        .stroke(
                            LinearGradient(
                                colors: [accentTop.opacity(0.50), accentBottom.opacity(0.12)],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            ),
                            lineWidth: 1.2
                        )
                )
                .shadow(color: accentTop.opacity(0.20), radius: 18, x: 0, y: 8)
        )
        .frame(maxWidth: .infinity)
    }
}

// MARK: - Tile Press Style
struct HomeTilePress: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .scaleEffect(configuration.isPressed ? 0.97 : 1.0)
            .opacity(configuration.isPressed ? 0.90 : 1.0)
            .animation(.spring(response: 0.20, dampingFraction: 0.65), value: configuration.isPressed)
    }
}
