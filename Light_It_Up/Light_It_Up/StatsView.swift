//
//  StatsView.swift
//  TapFrenzy
//
//  Shows: recent sessions, personal bests, total plays/time, bar chart.
//

import SwiftUI

struct StatsView: View {

    @ObservedObject private var store = SessionStore.shared

    private let games = ["Tap Frenzy", "Grid Flash", "Quiz Brain"]
    private let gameIcons  = ["hand.tap.fill", "square.grid.3x3.fill", "brain.head.profile"]
    private let accentColors: [Color] = [
        Color(red: 0.1, green: 0.55, blue: 1.0),
        Color(red: 0.0, green: 0.75, blue: 0.85),
        Color(red: 0.6, green: 0.2,  blue: 1.0)
    ]

    var body: some View {
        ZStack {
            statsBackground

            ScrollView(showsIndicators: false) {
                VStack(spacing: 0) {

                    // ── Header ────────────────────────────────────────────
                    statsHeader
                        .padding(.top, 60)
                        .padding(.bottom, 24)

                    // ── Overview tiles ────────────────────────────────────
                    overviewSection
                        .padding(.horizontal, 20)
                        .padding(.bottom, 28)

                    // ── Bar Chart ─────────────────────────────────────────
                    sectionTitle("Best Score by Game")
                    barChartSection
                        .padding(.horizontal, 20)
                        .padding(.bottom, 28)

                    // ── Personal Bests ────────────────────────────────────
                    sectionTitle("Personal Bests")
                    personalBestSection
                        .padding(.horizontal, 20)
                        .padding(.bottom, 28)

                    // ── Recent Sessions ───────────────────────────────────
                    sectionTitle("Recent Sessions")
                    recentSessionsSection
                        .padding(.horizontal, 20)
                        .padding(.bottom, 50)
                }
            }
        }
        .ignoresSafeArea(edges: .top)
        .preferredColorScheme(.dark)
    }

    // MARK: - Header
    var statsHeader: some View {
        VStack(spacing: 6) {
            Image(systemName: "chart.bar.fill")
                .font(.system(size: 30, weight: .bold))
                .foregroundStyle(
                    LinearGradient(colors: [.cyan, .purple], startPoint: .topLeading, endPoint: .bottomTrailing)
                )
            Text("STATS")
                .font(.system(size: 28, weight: .black, design: .rounded))
                .foregroundStyle(
                    LinearGradient(colors: [.cyan, .purple], startPoint: .leading, endPoint: .trailing)
                )
            Text("your complete game history")
                .font(.system(size: 13, weight: .medium, design: .rounded))
                .foregroundColor(.white.opacity(0.35))
        }
    }

    // MARK: - Overview Section
    var overviewSection: some View {
        VStack(spacing: 12) {
            HStack(spacing: 12) {
                overviewTile(
                    icon: "gamecontroller.fill",
                    value: "\(store.sessions.count)",
                    label: "Total Sessions",
                    color: .cyan
                )
                overviewTile(
                    icon: "clock.fill",
                    value: totalTimeFormatted,
                    label: "Total Play Time",
                    color: .purple
                )
            }
            HStack(spacing: 12) {
                overviewTile(
                    icon: "star.fill",
                    value: "\(allTimeBest)",
                    label: "All-Time Best",
                    color: .yellow
                )
                overviewTile(
                    icon: "flame.fill",
                    value: "\(games.count)",
                    label: "Game Modes",
                    color: .orange
                )
            }
        }
    }

    func overviewTile(icon: String, value: String, label: String, color: Color) -> some View {
        HStack(spacing: 12) {
            ZStack {
                Circle()
                    .fill(color.opacity(0.15))
                    .frame(width: 40, height: 40)
                Image(systemName: icon)
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundColor(color)
            }
            VStack(alignment: .leading, spacing: 2) {
                Text(value)
                    .font(.system(size: 20, weight: .black, design: .rounded))
                    .foregroundColor(color)
                    .lineLimit(1)
                    .minimumScaleFactor(0.7)
                Text(label)
                    .font(.system(size: 10, weight: .semibold, design: .rounded))
                    .foregroundColor(.white.opacity(0.38))
            }
            Spacer()
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 14)
        .frame(maxWidth: .infinity)
        .background(statCard(color: color))
    }

    // MARK: - Bar Chart
    var barChartSection: some View {
        VStack(spacing: 16) {
            let maxScore = games.map { store.bestScore(for: $0) }.max() ?? 1

            ForEach(Array(games.enumerated()), id: \.offset) { i, game in
                let score = store.bestScore(for: game)
                let ratio = maxScore > 0 ? CGFloat(score) / CGFloat(maxScore) : 0

                HStack(spacing: 10) {
                    // Icon
                    Image(systemName: gameIcons[i])
                        .font(.system(size: 13, weight: .semibold))
                        .foregroundColor(accentColors[i])
                        .frame(width: 22)

                    // Label
                    Text(game)
                        .font(.system(size: 12, weight: .bold, design: .rounded))
                        .foregroundColor(.white.opacity(0.65))
                        .frame(width: 78, alignment: .leading)

                    // Bar
                    GeometryReader { geo in
                        ZStack(alignment: .leading) {
                            // Track
                            RoundedRectangle(cornerRadius: 6)
                                .fill(Color.white.opacity(0.06))
                                .frame(height: 22)

                            // Fill
                            RoundedRectangle(cornerRadius: 6)
                                .fill(
                                    LinearGradient(
                                        colors: [accentColors[i], accentColors[i].opacity(0.5)],
                                        startPoint: .leading, endPoint: .trailing
                                    )
                                )
                                .frame(width: max(8, geo.size.width * ratio), height: 22)
                                .animation(.spring(response: 0.6, dampingFraction: 0.7), value: ratio)
                        }
                    }
                    .frame(height: 22)

                    // Value
                    Text(score == 0 ? "—" : "\(score)")
                        .font(.system(size: 13, weight: .black, design: .rounded))
                        .foregroundColor(score == 0 ? .white.opacity(0.25) : accentColors[i])
                        .frame(width: 36, alignment: .trailing)
                }
            }
        }
        .padding(18)
        .background(
            RoundedRectangle(cornerRadius: 18)
                .fill(.ultraThinMaterial)
                .overlay(RoundedRectangle(cornerRadius: 18).stroke(Color.white.opacity(0.08), lineWidth: 1))
        )
    }

    // MARK: - Personal Bests
    var personalBestSection: some View {
        VStack(spacing: 10) {
            ForEach(Array(games.enumerated()), id: \.offset) { i, game in
                HStack(spacing: 14) {
                    ZStack {
                        Circle()
                            .fill(accentColors[i].opacity(0.15))
                            .frame(width: 42, height: 42)
                        Image(systemName: gameIcons[i])
                            .font(.system(size: 17, weight: .semibold))
                            .foregroundColor(accentColors[i])
                    }

                    VStack(alignment: .leading, spacing: 3) {
                        Text(game)
                            .font(.system(size: 15, weight: .bold, design: .rounded))
                            .foregroundColor(.white)
                        HStack(spacing: 12) {
                            Label("\(store.totalPlays(for: game)) plays", systemImage: "play.circle")
                                .font(.system(size: 11, weight: .medium, design: .rounded))
                                .foregroundColor(.white.opacity(0.38))
                            Label(durationString(store.totalDuration(for: game)), systemImage: "clock")
                                .font(.system(size: 11, weight: .medium, design: .rounded))
                                .foregroundColor(.white.opacity(0.38))
                        }
                    }

                    Spacer()

                    VStack(alignment: .trailing, spacing: 2) {
                        let best = store.bestScore(for: game)
                        Text(best == 0 ? "—" : "\(best)")
                            .font(.system(size: 22, weight: .black, design: .rounded))
                            .foregroundStyle(
                                best == 0
                                    ? AnyShapeStyle(Color.white.opacity(0.22))
                                    : AnyShapeStyle(LinearGradient(
                                        colors: [accentColors[i], accentColors[i].opacity(0.6)],
                                        startPoint: .top, endPoint: .bottom
                                    ))
                            )
                        Text("best score")
                            .font(.system(size: 9, weight: .bold, design: .rounded))
                            .foregroundColor(.white.opacity(0.28))
                    }
                }
                .padding(.horizontal, 16)
                .padding(.vertical, 14)
                .background(
                    RoundedRectangle(cornerRadius: 16)
                        .fill(.ultraThinMaterial)
                        .overlay(
                            RoundedRectangle(cornerRadius: 16)
                                .fill(LinearGradient(
                                    colors: [accentColors[i].opacity(0.10), accentColors[i].opacity(0.03)],
                                    startPoint: .topLeading, endPoint: .bottomTrailing
                                ))
                        )
                        .overlay(
                            RoundedRectangle(cornerRadius: 16)
                                .stroke(accentColors[i].opacity(0.28), lineWidth: 1)
                        )
                )
            }
        }
    }

    // MARK: - Recent Sessions
    var recentSessionsSection: some View {
        Group {
            if store.recentSessions.isEmpty {
                VStack(spacing: 10) {
                    Image(systemName: "gamecontroller")
                        .font(.system(size: 34))
                        .foregroundColor(.white.opacity(0.15))
                    Text("No sessions yet.\nPlay a game to see your history!")
                        .font(.system(size: 13, weight: .medium, design: .rounded))
                        .foregroundColor(.white.opacity(0.30))
                        .multilineTextAlignment(.center)
                }
                .frame(maxWidth: .infinity)
                .padding(.vertical, 32)
            } else {
                VStack(spacing: 8) {
                    ForEach(store.recentSessions) { session in
                        RecentSessionRow(session: session, accentColors: accentColors, games: games)
                    }
                }
            }
        }
    }

    // MARK: - Section Title
    func sectionTitle(_ text: String) -> some View {
        HStack {
            Text(text.uppercased())
                .font(.system(size: 11, weight: .black, design: .rounded))
                .foregroundColor(.white.opacity(0.35))
                .tracking(2)
            Spacer()
        }
        .padding(.horizontal, 20)
        .padding(.bottom, 10)
    }

    // MARK: - Helpers
    var totalTimeFormatted: String {
        let total = games.reduce(0) { $0 + store.totalDuration(for: $1) }
        return durationString(total)
    }

    var allTimeBest: Int {
        games.map { store.bestScore(for: $0) }.max() ?? 0
    }

    func durationString(_ seconds: Int) -> String {
        if seconds < 60   { return "\(seconds)s" }
        if seconds < 3600 { return "\(seconds / 60)m" }
        return "\(seconds / 3600)h \((seconds % 3600) / 60)m"
    }

    // MARK: - Stat Card background helper
    func statCard(color: Color) -> some View {
        RoundedRectangle(cornerRadius: 16)
            .fill(.ultraThinMaterial)
            .overlay(
                RoundedRectangle(cornerRadius: 16)
                    .fill(color.opacity(0.07))
            )
            .overlay(
                RoundedRectangle(cornerRadius: 16)
                    .stroke(color.opacity(0.22), lineWidth: 1)
            )
            .shadow(color: color.opacity(0.12), radius: 10, x: 0, y: 4)
    }

    // MARK: - Background
    var statsBackground: some View {
        ZStack {
            LinearGradient(
                colors: [
                    Color(red: 0.03, green: 0.03, blue: 0.14),
                    Color(red: 0.06, green: 0.02, blue: 0.20),
                    Color(red: 0.02, green: 0.08, blue: 0.18)
                ],
                startPoint: .topLeading, endPoint: .bottomTrailing
            )
            Circle()
                .fill(Color.cyan.opacity(0.12))
                .frame(width: 320, height: 320)
                .blur(radius: 90)
                .offset(x: -100, y: -160)
            Circle()
                .fill(Color.purple.opacity(0.12))
                .frame(width: 280, height: 280)
                .blur(radius: 80)
                .offset(x: 130, y: 300)
        }
        .ignoresSafeArea()
    }
}

// MARK: - Recent Session Row
struct RecentSessionRow: View {
    let session: GameSession
    let accentColors: [Color]
    let games: [String]

    var accent: Color {
        let i = games.firstIndex(of: session.game) ?? 0
        return accentColors[min(i, accentColors.count - 1)]
    }

    var body: some View {
        HStack(spacing: 12) {
            // Colour dot
            Circle()
                .fill(accent)
                .frame(width: 8, height: 8)

            VStack(alignment: .leading, spacing: 2) {
                Text(session.game)
                    .font(.system(size: 14, weight: .bold, design: .rounded))
                    .foregroundColor(.white)
                Text(session.formattedDate)
                    .font(.system(size: 11, weight: .medium, design: .rounded))
                    .foregroundColor(.white.opacity(0.35))
            }

            Spacer()

            VStack(alignment: .trailing, spacing: 2) {
                Text("\(session.score)")
                    .font(.system(size: 16, weight: .black, design: .rounded))
                    .foregroundColor(accent)
                Text(session.formattedDuration)
                    .font(.system(size: 10, weight: .medium, design: .rounded))
                    .foregroundColor(.white.opacity(0.30))
            }
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 12)
        .background(
            RoundedRectangle(cornerRadius: 12)
                .fill(.ultraThinMaterial)
                .overlay(RoundedRectangle(cornerRadius: 12).stroke(Color.white.opacity(0.06), lineWidth: 1))
        )
    }
}

#Preview {
    StatsView()
}
