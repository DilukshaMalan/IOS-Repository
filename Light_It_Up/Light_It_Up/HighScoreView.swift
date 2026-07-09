//
//  HighScoreView.swift
//  TapFrenzy
//
//  Displays all-time high scores for every game.
//  Reads the same @AppStorage keys written by each game.
//

import SwiftUI

// MARK: - High Score View
struct HighScoreView: View {

    // Same keys used by each game — reads live values
    @AppStorage("tapFrenzyHighScore") private var tapFrenzyBest: Int = 0
    @AppStorage("gridFlashHighScore") private var gridFlashBest: Int = 0
    @AppStorage("quizHighScore")      private var quizBest: Int = 0

    // Reset confirmation
    @State private var resetTarget: GameEntry? = nil
    @State private var showResetAlert: Bool = false

    // Derive ranked order by score
    var rankedGames: [GameEntry] {
        let games = [
            GameEntry(
                title: "Tap Frenzy",
                subtitle: "Reflex tapping game",
                icon: "hand.tap.fill",
                accentTop: Color(red: 0.1, green: 0.55, blue: 1.0),
                accentBottom: Color(red: 0.4, green: 0.1, blue: 0.9),
                score: tapFrenzyBest,
                storageKey: "tapFrenzyHighScore"
            ),
            GameEntry(
                title: "Grid Flash",
                subtitle: "Reflex grid-tap game",
                icon: "square.grid.3x3.fill",
                accentTop: Color(red: 0.0, green: 0.75, blue: 0.85),
                accentBottom: Color(red: 0.1, green: 0.35, blue: 0.9),
                score: gridFlashBest,
                storageKey: "gridFlashHighScore"
            ),
            GameEntry(
                title: "Quiz Brain",
                subtitle: "Trivia quiz game",
                icon: "brain.head.profile",
                accentTop: Color(red: 0.6, green: 0.2, blue: 1.0),
                accentBottom: Color(red: 0.9, green: 0.1, blue: 0.5),
                score: quizBest,
                storageKey: "quizHighScore"
            ),
        ]
        return games.sorted { $0.score > $1.score }
    }

    var body: some View {
        ZStack {
            hsBackground

            ScrollView(showsIndicators: false) {
                VStack(spacing: 0) {

                    // ── Header ───────────────────────────────────────────
                    headerSection
                        .padding(.top, 20)
                        .padding(.bottom, 32)

                    // ── Podium (top 3 ranked) ────────────────────────────
                    podiumSection
                        .padding(.bottom, 32)

                    // ── Score Cards ──────────────────────────────────────
                    VStack(spacing: 14) {
                        ForEach(Array(rankedGames.enumerated()), id: \.element.title) { index, game in
                            ScoreCard(
                                game: game,
                                rank: index + 1,
                                onReset: {
                                    resetTarget = game
                                    showResetAlert = true
                                }
                            )
                        }
                    }
                    .padding(.horizontal, 22)
                    .padding(.bottom, 40)

                    // ── Reset All ────────────────────────────────────────
                    Button(action: {
                        resetTarget = nil     // nil = reset all
                        showResetAlert = true
                    }) {
                        HStack(spacing: 8) {
                            Image(systemName: "arrow.counterclockwise")
                            Text("Reset All Scores")
                        }
                        .font(.system(size: 13, weight: .semibold, design: .rounded))
                        .foregroundColor(.red.opacity(0.6))
                        .padding(.vertical, 10)
                        .padding(.horizontal, 20)
                        .background(Color.red.opacity(0.08))
                        .clipShape(Capsule())
                        .overlay(Capsule().stroke(Color.red.opacity(0.2), lineWidth: 1))
                    }
                    .padding(.bottom, 50)
                }
            }
        }
        .navigationTitle("")
        .navigationBarTitleDisplayMode(.inline)
        .ignoresSafeArea(edges: .top)
        .preferredColorScheme(.dark)
        .alert(isPresented: $showResetAlert) {
            resetAlert
        }
    }

    // MARK: - Header
    var headerSection: some View {
        VStack(spacing: 10) {
            ZStack {
                Circle()
                    .fill(Color.yellow.opacity(0.12))
                    .frame(width: 80, height: 80)
                Circle()
                    .stroke(Color.yellow.opacity(0.25), lineWidth: 1.5)
                    .frame(width: 80, height: 80)
                Image(systemName: "trophy.fill")
                    .font(.system(size: 34, weight: .bold))
                    .foregroundStyle(
                        LinearGradient(
                            colors: [Color.yellow, Color.orange],
                            startPoint: .top, endPoint: .bottom
                        )
                    )
            }

            Text("HIGH SCORES")
                .font(.system(size: 28, weight: .black, design: .rounded))
                .foregroundStyle(
                    LinearGradient(
                        colors: [Color.yellow, Color.orange],
                        startPoint: .leading, endPoint: .trailing
                    )
                )

            Text("your best across all games")
                .font(.system(size: 13, weight: .medium, design: .rounded))
                .foregroundColor(.white.opacity(0.35))
        }
    }

    // MARK: - Podium
    var podiumSection: some View {
        let games = rankedGames
        guard games.count == 3 else { return AnyView(EmptyView()) }

        return AnyView(
            HStack(alignment: .bottom, spacing: 12) {

                // 2nd place
                PodiumPillar(
                    game: games[1],
                    rank: 2,
                    height: 80,
                    medal: "🥈"
                )

                // 1st place (tallest)
                PodiumPillar(
                    game: games[0],
                    rank: 1,
                    height: 110,
                    medal: "🥇"
                )

                // 3rd place
                PodiumPillar(
                    game: games[2],
                    rank: 3,
                    height: 56,
                    medal: "🥉"
                )
            }
            .padding(.horizontal, 28)
        )
    }

    // MARK: - Reset Alert
    var resetAlert: Alert {
        if let target = resetTarget {
            return Alert(
                title: Text("Reset \(target.title)?"),
                message: Text("This will clear the high score for \(target.title). This cannot be undone."),
                primaryButton: .destructive(Text("Reset")) {
                    UserDefaults.standard.set(0, forKey: target.storageKey)
                },
                secondaryButton: .cancel()
            )
        } else {
            return Alert(
                title: Text("Reset All Scores?"),
                message: Text("This will clear high scores for all 3 games. This cannot be undone."),
                primaryButton: .destructive(Text("Reset All")) {
                    UserDefaults.standard.set(0, forKey: "tapFrenzyHighScore")
                    UserDefaults.standard.set(0, forKey: "gridFlashHighScore")
                    UserDefaults.standard.set(0, forKey: "quizHighScore")
                },
                secondaryButton: .cancel()
            )
        }
    }

    // MARK: - Background
    var hsBackground: some View {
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
                .fill(Color.yellow.opacity(0.08))
                .frame(width: 360, height: 360)
                .blur(radius: 100)
                .offset(x: 0, y: -180)
            Circle()
                .fill(Color.orange.opacity(0.07))
                .frame(width: 260, height: 260)
                .blur(radius: 70)
                .offset(x: 120, y: 260)
        }
        .ignoresSafeArea()
    }
}

// MARK: - Game Entry Model
struct GameEntry: Identifiable {
    let id = UUID()
    let title: String
    let subtitle: String
    let icon: String
    let accentTop: Color
    let accentBottom: Color
    let score: Int
    let storageKey: String
}

// MARK: - Podium Pillar
struct PodiumPillar: View {
    let game: GameEntry
    let rank: Int
    let height: CGFloat
    let medal: String

    var body: some View {
        VStack(spacing: 8) {

            // Medal emoji
            Text(medal)
                .font(.system(size: rank == 1 ? 32 : 24))

            // Game icon bubble
            ZStack {
                Circle()
                    .fill(
                        LinearGradient(
                            colors: [game.accentTop.opacity(0.35), game.accentBottom.opacity(0.18)],
                            startPoint: .topLeading, endPoint: .bottomTrailing
                        )
                    )
                    .frame(width: rank == 1 ? 52 : 42, height: rank == 1 ? 52 : 42)
                Image(systemName: game.icon)
                    .font(.system(size: rank == 1 ? 22 : 17, weight: .semibold))
                    .foregroundColor(game.accentTop)
            }

            // Game name
            Text(game.title)
                .font(.system(size: 11, weight: .bold, design: .rounded))
                .foregroundColor(.white.opacity(0.6))
                .lineLimit(1)
                .minimumScaleFactor(0.7)

            // Score
            Text(game.score == 0 ? "—" : "\(game.score)")
                .font(.system(size: rank == 1 ? 22 : 17, weight: .black, design: .rounded))
                .foregroundStyle(
                    game.score == 0
                        ? AnyShapeStyle(Color.white.opacity(0.25))
                        : AnyShapeStyle(LinearGradient(
                            colors: [game.accentTop, game.accentBottom],
                            startPoint: .leading, endPoint: .trailing
                        ))
                )

            // Pillar bar
            RoundedRectangle(cornerRadius: 8)
                .fill(
                    LinearGradient(
                        colors: [game.accentTop.opacity(0.45), game.accentBottom.opacity(0.25)],
                        startPoint: .top, endPoint: .bottom
                    )
                )
                .overlay(
                    RoundedRectangle(cornerRadius: 8)
                        .stroke(game.accentTop.opacity(0.4), lineWidth: 1)
                )
                .frame(height: height)
        }
        .frame(maxWidth: .infinity)
    }
}

// MARK: - Score Card
struct ScoreCard: View {
    let game: GameEntry
    let rank: Int
    let onReset: () -> Void

    var rankColor: Color {
        switch rank {
        case 1: return .yellow
        case 2: return Color(white: 0.75)
        case 3: return Color(red: 0.8, green: 0.5, blue: 0.2)
        default: return .white.opacity(0.3)
        }
    }

    var rankLabel: String {
        switch rank {
        case 1: return "🥇"
        case 2: return "🥈"
        case 3: return "🥉"
        default: return "#\(rank)"
        }
    }

    var body: some View {
        HStack(spacing: 16) {

            // Rank medal
            Text(rankLabel)
                .font(.system(size: 26))
                .frame(width: 36)

            // Icon bubble
            ZStack {
                Circle()
                    .fill(
                        LinearGradient(
                            colors: [game.accentTop.opacity(0.28), game.accentBottom.opacity(0.14)],
                            startPoint: .topLeading, endPoint: .bottomTrailing
                        )
                    )
                    .frame(width: 46, height: 46)
                Image(systemName: game.icon)
                    .font(.system(size: 18, weight: .semibold))
                    .foregroundColor(game.accentTop)
            }

            // Title + subtitle
            VStack(alignment: .leading, spacing: 3) {
                Text(game.title)
                    .font(.system(size: 16, weight: .bold, design: .rounded))
                    .foregroundColor(.white)
                Text(game.subtitle)
                    .font(.system(size: 11, weight: .medium, design: .rounded))
                    .foregroundColor(.white.opacity(0.4))
            }

            Spacer()

            // Score + reset
            VStack(alignment: .trailing, spacing: 6) {
                Text(game.score == 0 ? "—" : "\(game.score)")
                    .font(.system(size: 22, weight: .black, design: .rounded))
                    .foregroundStyle(
                        game.score == 0
                            ? AnyShapeStyle(Color.white.opacity(0.25))
                            : AnyShapeStyle(LinearGradient(
                                colors: [game.accentTop, game.accentBottom],
                                startPoint: .leading, endPoint: .trailing
                            ))
                    )

                // Reset button (only show if score exists)
                if game.score > 0 {
                    Button(action: onReset) {
                        Text("Reset")
                            .font(.system(size: 10, weight: .bold, design: .rounded))
                            .foregroundColor(.red.opacity(0.6))
                            .padding(.horizontal, 8)
                            .padding(.vertical, 3)
                            .background(Color.red.opacity(0.10))
                            .clipShape(Capsule())
                            .overlay(Capsule().stroke(Color.red.opacity(0.2), lineWidth: 1))
                    }
                }
            }
        }
        .padding(.horizontal, 18)
        .padding(.vertical, 16)
        .background(
            RoundedRectangle(cornerRadius: 20)
                .fill(.ultraThinMaterial)
                .overlay(
                    RoundedRectangle(cornerRadius: 20)
                        .fill(
                            LinearGradient(
                                colors: [game.accentTop.opacity(0.10), game.accentBottom.opacity(0.04)],
                                startPoint: .topLeading, endPoint: .bottomTrailing
                            )
                        )
                )
                .overlay(
                    RoundedRectangle(cornerRadius: 20)
                        .stroke(
                            LinearGradient(
                                colors: [game.accentTop.opacity(0.4), game.accentBottom.opacity(0.12)],
                                startPoint: .topLeading, endPoint: .bottomTrailing
                            ),
                            lineWidth: 1.2
                        )
                )
                .shadow(color: .black.opacity(0.2), radius: 12, x: 0, y: 6)
        )
    }
}

#Preview {
    NavigationStack {
        HighScoreView()
    }
}
