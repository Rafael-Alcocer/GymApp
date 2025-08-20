//
//  NotificationsService.swift
//  GymApp
//
//  Created by Axel Rafael Alcocer Lizardi on 15/08/25.
//

import UserNotifications

struct NotificationService {
    static func requestAuthorization() async throws {
        try await UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .sound, .badge])
    }
    
    static func scheduleIntervalChange(in seconds: TimeInterval, title: String, body: String, id: String) {
        let content = UNMutableNotificationContent()
        content.title = title
        content.body = body
        content.sound = .default
        
        let trigger = UNTimeIntervalNotificationTrigger(timeInterval: max(1, seconds), repeats: false)
        let req = UNNotificationRequest(identifier: id, content: content, trigger: trigger)
        UNUserNotificationCenter.current().add(req)
    }
    
    static func cancelAll() { UNUserNotificationCenter.current().removeAllPendingNotificationRequests() }
}
