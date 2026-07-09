//
//  NotificationManager.swift
//  TapFrenzy
//
//  Manages local notifications for daily challenges.
//  Scheduling is driven by user-selected time stored in @AppStorage.
//

import Foundation
import UserNotifications

final class NotificationManager {

    static let shared = NotificationManager()
    private init() {}

    private let categoryID  = "DAILY_CHALLENGE"
    private let requestID   = "dailyChallengeReminder"

    // MARK: - Permission

    func requestPermission(completion: @escaping (Bool) -> Void) {
        UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .sound, .badge]) { granted, _ in
            DispatchQueue.main.async { completion(granted) }
        }
    }

    func checkPermission(completion: @escaping (Bool) -> Void) {
        UNUserNotificationCenter.current().getNotificationSettings { settings in
            DispatchQueue.main.async {
                completion(settings.authorizationStatus == .authorized)
            }
        }
    }

    // MARK: - Schedule

    /// Schedule a daily repeating notification at the given hour and minute.
    func scheduleDailyChallenge(hour: Int, minute: Int) {
        let center = UNUserNotificationCenter.current()
        center.removePendingNotificationRequests(withIdentifiers: [requestID])

        let content = UNMutableNotificationContent()
        content.title = "🎮 Daily Challenge Ready!"
        content.body  = "Your daily challenge is waiting. Can you beat your best score today?"
        content.sound = .default
        content.categoryIdentifier = categoryID

        var dateComponents = DateComponents()
        dateComponents.hour   = hour
        dateComponents.minute = minute

        let trigger = UNCalendarNotificationTrigger(dateMatching: dateComponents, repeats: true)
        let request = UNNotificationRequest(identifier: requestID, content: content, trigger: trigger)

        center.add(request)
    }

    // MARK: - Cancel

    func cancelDailyChallenge() {
        UNUserNotificationCenter.current().removePendingNotificationRequests(withIdentifiers: [requestID])
    }
}
