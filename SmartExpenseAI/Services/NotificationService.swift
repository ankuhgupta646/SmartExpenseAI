//
//  NotificationService.swift
//  SmartExpenseAI
//
//  Created by Ankush Gupta on 06/12/26.
//



import Foundation
import UserNotifications

final class NotificationService {

    static let shared = NotificationService()

    private init() {}

    func requestPermission() async -> Bool {
        do {
            return try await UNUserNotificationCenter.current()
                .requestAuthorization(
                    options: [.alert, .sound, .badge]
                )
        } catch {
            print("Notification permission error: \(error)")
            return false
        }
    }

    func scheduleReminder(
        identifier: String,
        title: String,
        amount: Double,
        dueDate: Date
    ) {

        cancelReminder(identifier: identifier)

        // Remind one day before at 9 AM
        guard let reminderDate = Calendar.current.date(
            byAdding: .day,
            value: -1,
            to: dueDate
        ) else { return }

        let calendar = Calendar.current

        var components = calendar.dateComponents(
            [.year, .month, .day],
            from: reminderDate
        )

        components.hour = 9
        components.minute = 0

        guard let fireDate = calendar.date(from: components),
              fireDate > .now else {
            return
        }

        let content = UNMutableNotificationContent()
        content.title = "\(title) Due Tomorrow!"
        content.body = "Your payment of \(amount.formatted(.currency(code: "INR"))) is due tomorrow."
        content.sound = .default

        let trigger = UNCalendarNotificationTrigger(
            dateMatching: components,
            repeats: false
        )

        let request = UNNotificationRequest(
            identifier: identifier,
            content: content,
            trigger: trigger
        )

        UNUserNotificationCenter.current().add(request) { error in
            if let error {
                print("Notification error: \(error)")
            } else {
                print("Reminder scheduled: \(title)")
            }
        }
    }

    func cancelReminder(identifier: String) {
        UNUserNotificationCenter.current()
            .removePendingNotificationRequests(
                withIdentifiers: [identifier]
            )
    }
}
