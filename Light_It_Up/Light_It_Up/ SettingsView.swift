//
//  SettingsView.swift
//  TapFrenzy
//
//  Settings: notification toggle, daily challenge time picker, reset stats.
//

import SwiftUI

struct SettingsView: View {

    // Notification state
    @AppStorage("notificationsEnabled") private var notificationsEnabled: Bool = false
    @AppStorage("challengeHour")        private var challengeHour: Int = 9
    @AppStorage("challengeMinute")      private var challengeMinute: Int = 0

    // Reset state
    @State private var showResetConfirm: Bool = false
    @State private var showResetDone: Bool = false
    @State private var permissionDenied: Bool = false

    // Time picker state
    @State private var challengeTime: Date = Date()

    private let nm = NotificationManager.shared
    private let store = SessionStore.shared

    var body: some View {
        ZStack {
            settingsBackground

            ScrollView(showsIndicators: false) {
                VStack(spacing: 0) {

                    // ── Header ────────────────────────────────────────
                    settingsHeader
                        .padding(.top, 60)
                        .padding(.bottom, 30)

                    // ── Notifications ─────────────────────────────────
                    sectionLabel("NOTIFICATIONS")

                    settingsCard {
                        // Toggle
                        HStack {
                            settingsIcon("bell.fill", color: .orange)
                            VStack(alignment: .leading, spacing: 2) {
                                Text("Daily Challenges")
                                    .font(.system(size: 15, weight: .semibold, design: .rounded))
                                    .foregroundColor(.white)
                                Text("Get reminded to play every day")
                                    .font(.system(size: 11, weight: .medium, design: .rounded))
                                    .foregroundColor(.white.opacity(0.38))
                            }
                            Spacer()
                            Toggle("", isOn: $notificationsEnabled)
                                .labelsHidden()
                                .tint(.orange)
                                .onChange(of: notificationsEnabled) { _, enabled in
                                    handleNotificationToggle(enabled)
                                }
                        }

                        if permissionDenied {
                            HStack(spacing: 6) {
                                Image(systemName: "exclamationmark.triangle.fill")
                                    .foregroundColor(.red)
                                    .font(.system(size: 12))
                                Text("Notification permission denied. Enable in iOS Settings.")
                                    .font(.system(size: 11, weight: .medium, design: .rounded))
                                    .foregroundColor(.red.opacity(0.8))
                            }
                            .padding(.top, 8)
                        }
                    }
                    .padding(.horizontal, 20)
                    .padding(.bottom, 14)

                    // ── Daily Challenge Time ──────────────────────────
                    sectionLabel("DAILY CHALLENGE TIME")

                    settingsCard {
                        HStack {
                            settingsIcon("clock.fill", color: .cyan)
                            VStack(alignment: .leading, spacing: 2) {
                                Text("Reminder Time")
                                    .font(.system(size: 15, weight: .semibold, design: .rounded))
                                    .foregroundColor(.white)
                                Text("When to send the daily challenge")
                                    .font(.system(size: 11, weight: .medium, design: .rounded))
                                    .foregroundColor(.white.opacity(0.38))
                            }
                            Spacer()
                            DatePicker(
                                "",
                                selection: $challengeTime,
                                displayedComponents: .hourAndMinute
                            )
                            .labelsHidden()
                            .colorScheme(.dark)
                            .onChange(of: challengeTime) { _, newTime in
                                let cal = Calendar.current
                                challengeHour   = cal.component(.hour,   from: newTime)
                                challengeMinute = cal.component(.minute, from: newTime)
                                if notificationsEnabled {
                                    nm.scheduleDailyChallenge(hour: challengeHour, minute: challengeMinute)
                                }
                            }
                        }
                    }
                    .padding(.horizontal, 20)
                    .padding(.bottom, 28)

                    // ── Stats & Data ──────────────────────────────────
                    sectionLabel("DATA & PRIVACY")

                    VStack(spacing: 10) {
                        // Total sessions info
                        settingsCard {
                            HStack {
                                settingsIcon("internaldrive.fill", color: .purple)
                                VStack(alignment: .leading, spacing: 2) {
                                    Text("Saved Sessions")
                                        .font(.system(size: 15, weight: .semibold, design: .rounded))
                                        .foregroundColor(.white)
                                    Text("\(store.sessions.count) game sessions stored locally")
                                        .font(.system(size: 11, weight: .medium, design: .rounded))
                                        .foregroundColor(.white.opacity(0.38))
                                }
                                Spacer()
                            }
                        }

                        // Reset button
                        Button(action: { showResetConfirm = true }) {
                            HStack {
                                settingsIcon("trash.fill", color: .red)
                                VStack(alignment: .leading, spacing: 2) {
                                    Text("Reset All Stats")
                                        .font(.system(size: 15, weight: .semibold, design: .rounded))
                                        .foregroundColor(.red)
                                    Text("Clears sessions, high scores and map pins")
                                        .font(.system(size: 11, weight: .medium, design: .rounded))
                                        .foregroundColor(.red.opacity(0.50))
                                }
                                Spacer()
                                Image(systemName: "chevron.right")
                                    .font(.system(size: 12, weight: .bold))
                                    .foregroundColor(.red.opacity(0.35))
                            }
                            .padding(16)
                            .background(
                                RoundedRectangle(cornerRadius: 16)
                                    .fill(.ultraThinMaterial)
                                    .overlay(
                                        RoundedRectangle(cornerRadius: 16)
                                            .fill(Color.red.opacity(0.08))
                                    )
                                    .overlay(
                                        RoundedRectangle(cornerRadius: 16)
                                            .stroke(Color.red.opacity(0.25), lineWidth: 1)
                                    )
                            )
                        }
                        .buttonStyle(HomeTilePress())
                    }
                    .padding(.horizontal, 20)
                    .padding(.bottom, 28)

                    // ── App Info ──────────────────────────────────────
                    sectionLabel("ABOUT")

                    settingsCard {
                        VStack(spacing: 12) {
                            infoRow(label: "App",     value: "TapVerse")
                            Divider().background(Color.white.opacity(0.07))
                            infoRow(label: "Version", value: "1.0.0")
                            Divider().background(Color.white.opacity(0.07))
                            infoRow(label: "Games",   value: "3 modes")
                        }
                    }
                    .padding(.horizontal, 20)
                    .padding(.bottom, 50)
                }
            }
        }
        .ignoresSafeArea(edges: .top)
        .preferredColorScheme(.dark)
        .onAppear { syncTimePicker() }
        // Reset confirmation
        .confirmationDialog(
            "Reset All Stats?",
            isPresented: $showResetConfirm,
            titleVisibility: .visible
        ) {
            Button("Reset Everything", role: .destructive) {
                store.resetAll()
                // Also clear high scores
                UserDefaults.standard.set(0, forKey: "tapFrenzyHighScore")
                UserDefaults.standard.set(0, forKey: "gridFlashHighScore")
                UserDefaults.standard.set(0, forKey: "quizHighScore")
                showResetDone = true
            }
            Button("Cancel", role: .cancel) {}
        } message: {
            Text("This will permanently delete all sessions, map pins and high scores. This cannot be undone.")
        }
        .alert("All Stats Reset ✓", isPresented: $showResetDone) {
            Button("OK", role: .cancel) {}
        } message: {
            Text("Your stats have been cleared. Start fresh!")
        }
    }

    // MARK: - Helpers

    func settingsIcon(_ name: String, color: Color) -> some View {
        ZStack {
            RoundedRectangle(cornerRadius: 8)
                .fill(color.opacity(0.18))
                .frame(width: 34, height: 34)
            Image(systemName: name)
                .font(.system(size: 15, weight: .semibold))
                .foregroundColor(color)
        }
        .padding(.trailing, 4)
    }

    func infoRow(label: String, value: String) -> some View {
        HStack {
            Text(label)
                .font(.system(size: 14, weight: .medium, design: .rounded))
                .foregroundColor(.white.opacity(0.5))
            Spacer()
            Text(value)
                .font(.system(size: 14, weight: .bold, design: .rounded))
                .foregroundColor(.white.opacity(0.8))
        }
    }

    func syncTimePicker() {
        var comps        = DateComponents()
        comps.hour       = challengeHour
        comps.minute     = challengeMinute
        challengeTime    = Calendar.current.date(from: comps) ?? Date()
    }

    func handleNotificationToggle(_ enabled: Bool) {
        if enabled {
            nm.requestPermission { granted in
                if granted {
                    permissionDenied = false
                    nm.scheduleDailyChallenge(hour: challengeHour, minute: challengeMinute)
                } else {
                    permissionDenied = true
                    notificationsEnabled = false
                }
            }
        } else {
            nm.cancelDailyChallenge()
            permissionDenied = false
        }
    }

    // MARK: - Reusable card wrapper
    func settingsCard<Content: View>(@ViewBuilder content: () -> Content) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            content()
        }
        .padding(16)
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(.ultraThinMaterial)
                .overlay(RoundedRectangle(cornerRadius: 16).stroke(Color.white.opacity(0.08), lineWidth: 1))
        )
    }

    // MARK: - Section label
    func sectionLabel(_ text: String) -> some View {
        HStack {
            Text(text)
                .font(.system(size: 11, weight: .black, design: .rounded))
                .foregroundColor(.white.opacity(0.30))
                .tracking(2)
            Spacer()
        }
        .padding(.horizontal, 20)
        .padding(.bottom, 8)
    }

    // MARK: - Header
    var settingsHeader: some View {
        VStack(spacing: 6) {
            Image(systemName: "gearshape.fill")
                .font(.system(size: 30, weight: .bold))
                .foregroundStyle(
                    LinearGradient(colors: [.cyan, .purple], startPoint: .topLeading, endPoint: .bottomTrailing)
                )
            Text("SETTINGS")
                .font(.system(size: 28, weight: .black, design: .rounded))
                .foregroundStyle(
                    LinearGradient(colors: [.cyan, .purple], startPoint: .leading, endPoint: .trailing)
                )
        }
    }

    // MARK: - Background
    var settingsBackground: some View {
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
                .fill(Color.purple.opacity(0.12))
                .frame(width: 320)
                .blur(radius: 90)
                .offset(x: -100, y: -160)
            Circle()
                .fill(Color.cyan.opacity(0.09))
                .frame(width: 260)
                .blur(radius: 80)
                .offset(x: 140, y: 280)
        }
        .ignoresSafeArea()
    }
}

#Preview {
    SettingsView()
}
