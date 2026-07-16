import SwiftUI

struct SettingsTab: View {
    @AppStorage("isDarkMode") private var isDarkMode = false
    @AppStorage("notificationsEnabled") private var notificationsEnabled = true
    @State private var reminderHour = 18
    @State private var reminderMinute = 0
    @State private var selectedGame = GameMode.tapFrenzy
    @State private var showingNotificationAlert = false
    @State private var notificationMessage = ""
    
    var body: some View {
        NavigationView {
            Form {
                Section("Appearance") {
                    Toggle("Dark Mode", isOn: $isDarkMode)
                        .onChange(of: isDarkMode) { _ in
                            // Apply dark mode change
                            UIApplication.shared.windows.first?.rootViewController?.overrideUserInterfaceStyle = isDarkMode ? .dark : .light
                        }
                }
                
                Section("Notifications") {
                    Toggle("Enable Notifications", isOn: $notificationsEnabled)
                    
                    if notificationsEnabled {
                        Picker("Game Reminder", selection: $selectedGame) {
                            ForEach(GameMode.allCases, id: \.self) { mode in
                                Text(mode.rawValue).tag(mode)
                            }
                        }
                        
                        HStack {
                            Text("Time")
                            Spacer()
                            Picker("Hour", selection: $reminderHour) {
                                ForEach(0..<24) { hour in
                                    Text("\(hour)h").tag(hour)
                                }
                            }
                            .pickerStyle(.menu)
                            .frame(width: 80)
                            
                            Picker("Minute", selection: $reminderMinute) {
                                ForEach(0..<60) { minute in
                                    Text("\(minute)m").tag(minute)
                                }
                            }
                            .pickerStyle(.menu)
                            .frame(width: 80)
                        }
                        
                        Button("Schedule Reminder") {
                            scheduleReminder()
                        }
                        .disabled(!notificationsEnabled)
                    }
                }
                
                Section("About") {
                    HStack {
                        Text("Version")
                        Spacer()
                        Text("1.0.0")
                            .foregroundColor(.secondary)
                    }
                    
                    HStack {
                        Text("Developer")
                        Spacer()
                        Text("PlayHub Team")
                            .foregroundColor(.secondary)
                    }
                }
                
                Section("Data") {
                    Button("Clear All Stats") {
                        clearStats()
                    }
                    .foregroundColor(.red)
                }
            }
            .navigationTitle("Settings")
            .alert("Notification", isPresented: $showingNotificationAlert) {
                Button("OK", role: .cancel) { }
            } message: {
                Text(notificationMessage)
            }
        }
    }
    
    private func scheduleReminder() {
        Task {
            let granted = await NotificationService.shared.requestPermission()
            if granted {
                NotificationService.shared.scheduleReminder(
                    for: selectedGame,
                    at: reminderHour,
                    minute: reminderMinute
                )
                notificationMessage = "Reminder scheduled for \(selectedGame.rawValue) at \(reminderHour):\(String(format: "%02d", reminderMinute))"
            } else {
                notificationMessage = "Please enable notifications in Settings"
            }
            showingNotificationAlert = true
        }
    }
    
    private func clearStats() {
        UserDefaults.standard.removeObject(forKey: "GameSessions")
        let keys = ["TapFrenzyHighScore", "LightItUpHighScore", "QuizRushHighScore"]
        for key in keys {
            UserDefaults.standard.removeObject(forKey: key)
        }
        notificationMessage = "All stats cleared"
        showingNotificationAlert = true
    }
}
