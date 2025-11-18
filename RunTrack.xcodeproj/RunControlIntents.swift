//
//  RunControlIntents.swift
//  RunLiveActivity (Widget Extension)
//

import AppIntents
import Foundation

// Simple broadcast keys your app can observe via NotificationCenter
enum RunControlNotification {
    static let name = Notification.Name("RunControlIntentNotification")
    static let actionKey = "action" // "pause", "resume", "stop"
}

struct PauseRunIntent: AppIntent {
    static var title: LocalizedStringResource = "Pause Run"
    static var description = IntentDescription("Pause the current run.")

    func perform() async throws -> some IntentResult {
        NotificationCenter.default.post(
            name: RunControlNotification.name,
            object: nil,
            userInfo: [RunControlNotification.actionKey: "pause"]
        )
        return .result()
    }
}

struct ResumeRunIntent: AppIntent {
    static var title: LocalizedStringResource = "Resume Run"
    static var description = IntentDescription("Resume the current run.")

    func perform() async throws -> some IntentResult {
        NotificationCenter.default.post(
            name: RunControlNotification.name,
            object: nil,
            userInfo: [RunControlNotification.actionKey: "resume"]
        )
        return .result()
    }
}

struct StopRunIntent: AppIntent {
    static var title: LocalizedStringResource = "Stop Run"
    static var description = IntentDescription("Stop the current run.")

    func perform() async throws -> some IntentResult {
        NotificationCenter.default.post(
            name: RunControlNotification.name,
            object: nil,
            userInfo: [RunControlNotification.actionKey: "stop"]
        )
        return .result()
    }
}
