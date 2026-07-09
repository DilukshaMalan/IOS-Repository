//
//  DailyChallengeView.swift
//  TapFrenzy
//
//  Daily challenge sheet — shown when the bell button is tapped.
//  Picks one challenge per game each day and lets the player navigate.
//

import SwiftUI

// MARK: - Daily Challenge Definition
struct DailyChallenge: Identifiable {
    let id = UUID()
    let game: String
    let description: String
    let goal: String
    let icon: String
    let accentTop: Color
    let accentBottom: Color
}

// MARK: - Daily Challenge View
struct DailyChallengeView: View {

    @Environment(\.dismiss) private var dismiss
    @ObservedObject private var store = SessionStore.shared

    // Deterministic seed from today's date so challenges are consistent all day
    private var todaysSeed: Int {
        let cal = Calendar.current
        let now = Date()
        return cal.component(.day, from: now) * 31 + cal.component(.month, from: now)
    }

    private var challenges: [DailyChallenge] {
        let tapGoals  = ["Score 15+ points", "Score 25+ points", "Score 35+ points"]
        let gridGoals = ["Complete Level 1", "Complete Level 2", "Complete all levels"]
        let quizGoals = ["Answer 6+ correctly", "Answer 8+ correctly", "Get a 5-streak"]

        let i = todaysSeed % 3
        return [
            DailyChallenge(
                game: "Tap Frenzy",
                description: "Tap challenge of the day",
                goal: tapGoals[i],
                icon: "hand.tap.fill",
                accentTop: Color(red: 0.1, green: 0.55, blue: 1.0),
                accentBottom: Color(red: 0.4, green: 0.1, blue: 0.9)
            ),
            DailyChallenge(
                game: "Grid Flash",
                description: "Grid challenge of the day",
                goal: gridGoals[i],
                icon: "square.grid.3x3.fill",
                accentTop: Color(red: 0.0, green: 0.75, blue: 0.85),
                accentBottom: Color(red: 0.1, green: 0.35, blue: 0.9)
            ),
            DailyChallenge(
                game: "Quiz Brain",
                description: "Trivia challenge of the day",
                goal: quizGoals[i],
                icon: "brain.head.profile",
                accentTop: Color(red: 0.6, green: 0.2, blue: 1.0),
                accentBottom: Color(red: 0.9, green: 0.1, blue: 0.5)
            ),
        ]
    }

    var body: some View {
        ZStack {
            // Background
            LinearGradient(
                colors: [
                    Color(red: 0.03, green: 0.03, blue: 0.14),
                    Color(red: 0.06, green: 0.02, blue: 0.20)
                ],
                startPoint: .topLeading, endPoint: .bottomTrailing
            )
            .ignoresSafeArea()

            VStack(spacing: 0) {

                // Handle + header
                Capsule()
                    .fill(Color.white.opacity(0.15))
                    .frame(width: 40, height: 4)
                    .padding(.top, 12)
                    .padding(.bottom, 20)

                VStack(spacing: 6) {
                    Text("🌟 DAILY CHALLENGES")
                        .font(.system(size: 20, weight: .black, design: .rounded))
                        .foregroundStyle(
                            LinearGradient(colors: [.yellow, .orange], startPoint: .leading, endPoint: .trailing)
                        )
                    Text(todayDateString)
                        .font(.system(size: 12, weight: .medium, design: .rounded))
                        .foregroundColor(.white.opacity(0.35))
                }
                .padding(.bottom, 24)

                // Challenge cards
                VStack(spacing: 14) {
                    ForEach(challenges) { challenge in
                        ChallengeCard(challenge: challenge, dismiss: dismiss)
                    }
                }
                .padding(.horizontal, 20)

                Spacer()

                Text("New challenges every day at midnight")
                    .font(.system(size: 11, weight: .medium, design: .rounded))
                    .foregroundColor(.white.opacity(0.20))
                    .padding(.bottom, 30)
            }
        }
    }

    var todayDateString: String {
        let f = DateFormatter()
        f.dateStyle = .full
        f.timeStyle = .none
        return f.string(from: Date())
    }
}

// MARK: - Challenge Card
struct ChallengeCard: View {
    let challenge: DailyChallenge
    let dismiss: DismissAction

    var body: some View {
        NavigationLink(destination: destinationView) {
            HStack(spacing: 14) {
                // Icon
                ZStack {
                    Circle()
                        .fill(
                            LinearGradient(
                                colors: [challenge.accentTop.opacity(0.30), challenge.accentBottom.opacity(0.15)],
                                startPoint: .topLeading, endPoint: .bottomTrailing
                            )
                        )
                        .frame(width: 48, height: 48)
                    Image(systemName: challenge.icon)
                        .font(.system(size: 20, weight: .semibold))
                        .foregroundColor(challenge.accentTop)
                }

                VStack(alignment: .leading, spacing: 4) {
                    Text(challenge.game)
                        .font(.system(size: 16, weight: .bold, design: .rounded))
                        .foregroundColor(.white)
                    Text(challenge.goal)
                        .font(.system(size: 13, weight: .semibold, design: .rounded))
                        .foregroundStyle(
                            LinearGradient(
                                colors: [challenge.accentTop, challenge.accentBottom],
                                startPoint: .leading, endPoint: .trailing
                            )
                        )
                    Text(challenge.description)
                        .font(.system(size: 11, weight: .medium, design: .rounded))
                        .foregroundColor(.white.opacity(0.38))
                }

                Spacer()

                Image(systemName: "chevron.right")
                    .font(.system(size: 12, weight: .bold))
                    .foregroundColor(.white.opacity(0.25))
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 16)
            .background(
                RoundedRectangle(cornerRadius: 18)
                    .fill(.ultraThinMaterial)
                    .overlay(
                        RoundedRectangle(cornerRadius: 18)
                            .fill(
                                LinearGradient(
                                    colors: [challenge.accentTop.opacity(0.14), challenge.accentBottom.opacity(0.06)],
                                    startPoint: .topLeading, endPoint: .bottomTrailing
                                )
                            )
                    )
                    .overlay(
                        RoundedRectangle(cornerRadius: 18)
                            .stroke(challenge.accentTop.opacity(0.35), lineWidth: 1)
                    )
                    .shadow(color: challenge.accentTop.opacity(0.15), radius: 10, x: 0, y: 4)
            )
        }
        .buttonStyle(HomeTilePress())
        .simultaneousGesture(TapGesture().onEnded { dismiss() })
    }

    @ViewBuilder
    var destinationView: some View {
        switch challenge.game {
        case "Tap Frenzy": TapFrenzyView()
        case "Grid Flash":  GridFlashView()
        default:            QuizView()
        }
    }
}

#Preview {
    DailyChallengeView()
}
