//
//  HomeView.swift
//  TapFrenzy
//
//  App home screen — choose between TapFrenzy, GridFlash and Quiz Brain.
//

import SwiftUI

// MARK: - Home View
struct HomeView: View {

    // Bell binding passed from MainTabView — only HomeView owns the bell
    @Binding var showDailyChallenge: Bool

    @AppStorage("tapFrenzyHighScore") private var tapFrenzyBest: Int = 0
    @AppStorage("gridFlashHighScore") private var gridFlashBest: Int = 0
    @AppStorage("quizHighScore")      private var quizBest: Int = 0

    var body: some View {
        NavigationStack {
            ZStack {
                homeBackground

                ScrollView(showsIndicators: false) {
                    VStack(spacing: 0) {

                        // ── Title Section ───────────────────────────────
                        VStack(spacing: 6) {
                            Text("ARCADE")
                                .font(.system(size: 11, weight: .bold, design: .rounded))
                                .foregroundColor(.white.opacity(0.30))
                                .tracking(8)

                            HStack(spacing: 0) {
                                Text("TAP")
                                    .font(.system(size: 42, weight: .black, design: .rounded))
                                    .foregroundStyle(
                                        LinearGradient(
                                            colors: [Color(red: 0.2, green: 0.7, blue: 1.0), .cyan],
                                            startPoint: .leading, endPoint: .trailing
                                        )
                                    )
                                Text("VERSE")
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

                        // ── Game Tiles ──────────────────────────────────
                        VStack(spacing: 14) {

                            NavigationLink(destination: TapFrenzyView()) {
                                GameTile(
                                    title: "Tap Frenzy",
                                    subtitle: "Tap the button before it runs away",
                                    tag: "REFLEXES",
                                    icon: "hand.tap.fill",
                                    accentTop: Color(red: 0.1, green: 0.55, blue: 1.0),
                                    accentBottom: Color(red: 0.4, green: 0.1, blue: 0.9),
                                    stats: [("20s", "Time"), ("+1/-1", "Points"), ("20+", "Frenzy")],
                                    highScore: tapFrenzyBest
                                )
                            }
                            .buttonStyle(HomeTilePress())

                            NavigationLink(destination: GridFlashView()) {
                                GameTile(
                                    title: "Grid Flash",
                                    subtitle: "Tap lit tiles before they go dark",
                                    tag: "REFLEX",
                                    icon: "square.grid.3x3.fill",
                                    accentTop: Color(red: 0.0, green: 0.75, blue: 0.85),
                                    accentBottom: Color(red: 0.1, green: 0.35, blue: 0.9),
                                    stats: [("4", "Levels"), ("6×6", "Grid"), ("25s", "Final")],
                                    highScore: gridFlashBest
                                )
                            }
                            .buttonStyle(HomeTilePress())

                            NavigationLink(destination: QuizView()) {
                                GameTile(
                                    title: "Quiz Brain",
                                    subtitle: "Answer trivia questions, build your streak",
                                    tag: "TRIVIA",
                                    icon: "brain.head.profile",
                                    accentTop: Color(red: 0.6, green: 0.2, blue: 1.0),
                                    accentBottom: Color(red: 0.9, green: 0.1, blue: 0.5),
                                    stats: [("10", "Questions"), ("×3🔥", "Streak"), ("+15", "Bonus")],
                                    highScore: quizBest
                                )
                            }
                            .buttonStyle(HomeTilePress())
                        }
                        .padding(.horizontal, 20)

                        // ── Footer ──────────────────────────────────────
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
                // Bell — daily challenges (left side)
                ToolbarItem(placement: .topBarLeading) {
                    Button(action: { showDailyChallenge = true }) {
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

                // Trophy — high scores (right side)
                ToolbarItem(placement: .topBarTrailing) {
                    NavigationLink(destination: HighScoreView()) {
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

            // ── Row 1: Tag  ·  Best Score  ·  Icon ─────────────────────
            HStack(alignment: .center, spacing: 10) {

                // Genre tag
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

                // Best score badge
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

                // Icon bubble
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

            // ── Row 2: Title ────────────────────────────────────────────
            Text(title)
                .font(.system(size: 22, weight: .black, design: .rounded))
                .foregroundColor(.white)
                .padding(.bottom, 4)

            // ── Row 3: Subtitle ─────────────────────────────────────────
            Text(subtitle)
                .font(.system(size: 12, weight: .medium, design: .rounded))
                .foregroundColor(.white.opacity(0.42))
                .lineLimit(1)
                .padding(.bottom, 16)

            // ── Divider ─────────────────────────────────────────────────
            Rectangle()
                .fill(accentTop.opacity(0.15))
                .frame(height: 1)
                .padding(.bottom, 14)

            // ── Row 4: Stats ────────────────────────────────────────────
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

            // ── Row 5: Play cue ─────────────────────────────────────────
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

#Preview {
    HomeView(showDailyChallenge: .constant(false))
}
