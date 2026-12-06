import Flutter
import Foundation
import UIKit
import UserNotifications

#if canImport(AlarmKit)
import AlarmKit
import SwiftUI
#endif

/// Bridges Flutter MethodChannel `com.app.alarmkit/methods` and
/// EventChannel `com.app.alarmkit/events` to iOS 26 AlarmKit with
/// automatic UNUserNotificationCenter fallback for iOS 17–25.
final class AlarmKitBridge: NSObject, FlutterStreamHandler {
    static let methodChannelName = "com.app.alarmkit/methods"
    static let eventChannelName = "com.app.alarmkit/events"

    private static let shared = AlarmKitBridge()
    private var eventSink: FlutterEventSink?

    static func register(with messenger: FlutterBinaryMessenger) {
        let methodChannel = FlutterMethodChannel(
            name: methodChannelName,
            binaryMessenger: messenger
        )
        methodChannel.setMethodCallHandler(shared.handle)

        let eventChannel = FlutterEventChannel(
            name: eventChannelName,
            binaryMessenger: messenger
        )
        eventChannel.setStreamHandler(shared)
    }

    func onListen(withArguments arguments: Any?, eventSink events: @escaping FlutterEventSink) -> FlutterError? {
        self.eventSink = events
        return nil
    }

    func onCancel(withArguments arguments: Any?) -> FlutterError? {
        self.eventSink = nil
        return nil
    }

    private func emitEvent(_ payload: [String: Any]) {
        DispatchQueue.main.async { [weak self] in
            self?.eventSink?(payload)
        }
    }

    private func handle(_ call: FlutterMethodCall, result: @escaping FlutterResult) {
        switch call.method {
        case "getCapabilities":
            getCapabilities(result: result)
        case "requestAuthorization":
            requestAuthorization(result: result)
        case "scheduleAlarm":
            guard let args = call.arguments as? [String: Any] else {
                result(FlutterError(code: "INVALID_ARGS", message: "Missing arguments", details: nil))
                return
            }
            scheduleAlarm(args: args, result: result)
        case "scheduleCountdown":
            guard let args = call.arguments as? [String: Any] else {
                result(FlutterError(code: "INVALID_ARGS", message: "Missing arguments", details: nil))
                return
            }
            scheduleCountdown(args: args, result: result)
        case "cancelAlarm":
            guard let args = call.arguments as? [String: Any],
                  let id = args["id"] as? String else {
                result(FlutterError(code: "INVALID_ARGS", message: "Missing alarm id", details: nil))
                return
            }
            cancelAlarm(id: id, result: result)
        case "cancelAllAlarms":
            cancelAllAlarms(result: result)
        case "getScheduledAlarms":
            getScheduledAlarms(result: result)
        default:
            result(FlutterMethodNotImplemented)
        }
    }

    private func getCapabilities(result: @escaping FlutterResult) {
        let iosVersion = UIDevice.current.systemVersion
        #if canImport(AlarmKit)
        if #available(iOS 26.0, *) {
            let status: String
            switch AlarmManager.shared.authorizationState {
            case .authorized: status = "authorized"
            case .denied: status = "denied"
            default: status = "notDetermined"
            }
            result([
                "supportsAlarmKit": true,
                "iosVersion": iosVersion,
                "authorizationStatus": status
            ])
            return
        }
        #endif

        UNUserNotificationCenter.current().getNotificationSettings { settings in
            let status: String
            switch settings.authorizationStatus {
            case .authorized, .provisional, .ephemeral: status = "authorized"
            case .denied: status = "denied"
            default: status = "notDetermined"
            }
            DispatchQueue.main.async {
                result([
                    "supportsAlarmKit": false,
                    "iosVersion": iosVersion,
                    "authorizationStatus": status
                ])
            }
        }
    }

    private func requestAuthorization(result: @escaping FlutterResult) {
        #if canImport(AlarmKit)
        if #available(iOS 26.0, *) {
            Task {
                do {
                    let state = try await AlarmManager.shared.requestAuthorization()
                    await MainActor.run { result(state == .authorized) }
                } catch {
                    await MainActor.run {
                        result(FlutterError(code: "ALARMKIT_AUTH_ERROR", message: error.localizedDescription, details: nil))
                    }
                }
            }
            return
        }
        #endif

        UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .sound, .badge]) { granted, error in
            DispatchQueue.main.async {
                if let error = error {
                    result(FlutterError(code: "UN_AUTH_ERROR", message: error.localizedDescription, details: nil))
                } else {
                    result(granted)
                }
            }
        }
    }

    private func scheduleAlarm(args: [String: Any], result: @escaping FlutterResult) {
        let id = (args["id"] as? String) ?? UUID().uuidString
        let title = (args["title"] as? String) ?? "Alarm"
        let hour = (args["hour"] as? Int) ?? 8
        let minute = (args["minute"] as? Int) ?? 0
        let weekdays = (args["weekdays"] as? [Int]) ?? []
        let soundName = args["soundName"] as? String

        #if canImport(AlarmKit)
        if #available(iOS 26.0, *), let alarmUUID = UUID(uuidString: id) {
            let week: [Locale.Weekday] = [
                .sunday, .monday, .tuesday, .wednesday, .thursday, .friday, .saturday
            ]
            let repeats = Array(Set(weekdays)).sorted().compactMap { day in
                (1...7).contains(day) ? week[day - 1] : nil
            }
            let schedule = Alarm.Schedule.relative(.init(
                time: .init(hour: hour, minute: minute),
                repeats: repeats.isEmpty ? .never : .weekly(repeats)
            ))
            scheduleSystemAlarm(
                id: alarmUUID, title: title, schedule: schedule, soundName: soundName, result: result
            )
            return
        }
        #endif

        let content = UNMutableNotificationContent()
        content.title = title
        content.userInfo = ["alarmId": id, "hour": hour, "minute": minute]
        if let soundName = soundName, !soundName.isEmpty {
            content.sound = UNNotificationSound(named: UNNotificationSoundName(soundName))
        } else {
            content.sound = .default
        }

        let center = UNUserNotificationCenter.current()
        // Clear any prior requests for this id before rescheduling
        let existingIds = [id] + (1...7).map { "\(id)_wd\($0)" }
        center.removePendingNotificationRequests(withIdentifiers: existingIds)

        if weekdays.isEmpty {
            var dateComponents = DateComponents()
            dateComponents.hour = hour
            dateComponents.minute = minute
            let trigger = UNCalendarNotificationTrigger(dateMatching: dateComponents, repeats: false)
            let request = UNNotificationRequest(identifier: id, content: content, trigger: trigger)
            center.add(request) { [weak self] error in
                DispatchQueue.main.async {
                    if let error = error {
                        result(FlutterError(code: "SCHEDULE_ERROR", message: error.localizedDescription, details: nil))
                    } else {
                        self?.emitEvent(["type": "scheduled", "id": id])
                        result(id)
                    }
                }
            }
            return
        }

        let group = DispatchGroup()
        var firstError: Error?
        for weekday in weekdays where (1...7).contains(weekday) {
            var dateComponents = DateComponents()
            dateComponents.weekday = weekday
            dateComponents.hour = hour
            dateComponents.minute = minute
            let trigger = UNCalendarNotificationTrigger(dateMatching: dateComponents, repeats: true)
            let request = UNNotificationRequest(
                identifier: "\(id)_wd\(weekday)",
                content: content,
                trigger: trigger
            )
            group.enter()
            center.add(request) { error in
                if firstError == nil {
                    firstError = error
                }
                group.leave()
            }
        }

        group.notify(queue: .main) { [weak self] in
            if let error = firstError {
                result(FlutterError(code: "SCHEDULE_ERROR", message: error.localizedDescription, details: nil))
            } else {
                self?.emitEvent(["type": "scheduled", "id": id, "weekdays": weekdays])
                result(id)
            }
        }
    }

    private func scheduleCountdown(args: [String: Any], result: @escaping FlutterResult) {
        let id = (args["id"] as? String) ?? UUID().uuidString
        let title = (args["title"] as? String) ?? "Timer"
        let durationSeconds = max(1, (args["durationSeconds"] as? Int) ?? 60)

        #if canImport(AlarmKit)
        if #available(iOS 26.0, *), let alarmUUID = UUID(uuidString: id) {
            scheduleSystemAlarm(
                id: alarmUUID, title: title,
                schedule: .fixed(Date().addingTimeInterval(TimeInterval(durationSeconds))),
                soundName: nil, result: result
            )
            return
        }
        #endif

        let content = UNMutableNotificationContent()
        content.title = title
        content.sound = .default
        content.userInfo = ["alarmId": id, "type": "countdown"]

        let trigger = UNTimeIntervalNotificationTrigger(
            timeInterval: TimeInterval(durationSeconds),
            repeats: false
        )
        let request = UNNotificationRequest(identifier: id, content: content, trigger: trigger)
        UNUserNotificationCenter.current().add(request) { [weak self] error in
            DispatchQueue.main.async {
                if let error = error {
                    result(FlutterError(code: "COUNTDOWN_ERROR", message: error.localizedDescription, details: nil))
                } else {
                    self?.emitEvent(["type": "countdownScheduled", "id": id])
                    result(id)
                }
            }
        }
    }

    #if canImport(AlarmKit)
    @available(iOS 26.0, *)
    private struct ReminderMetadata: AlarmMetadata {}

    @available(iOS 26.0, *)
    private func scheduleSystemAlarm(
        id: UUID,
        title: String,
        schedule: Alarm.Schedule,
        soundName: String?,
        result: @escaping FlutterResult
    ) {
        let button = AlarmButton(
            text: LocalizedStringResource(stringLiteral: Self.dismissTitle),
            textColor: .white, systemImageName: "xmark"
        )
        let alert = AlarmPresentation.Alert(title: LocalizedStringResource(stringLiteral: title), stopButton: button)
        let attributes = AlarmAttributes(
            presentation: AlarmPresentation(alert: alert),
            metadata: ReminderMetadata(), tintColor: .brown
        )
        let configuration = AlarmManager.AlarmConfiguration<ReminderMetadata>.alarm(
            schedule: schedule,
            attributes: attributes,
            sound: soundName.map { .named($0) } ?? .default
        )
        Task { @MainActor in
            do {
                let manager = AlarmManager.shared
                if try manager.alarms.contains(where: { $0.id == id }) {
                    try manager.cancel(id: id)
                }
                _ = try await manager.schedule(id: id, configuration: configuration)
                let identifier = id.uuidString
                let requestIDs = [identifier.lowercased(), identifier] + (1...7).flatMap {
                    ["\(identifier.lowercased())_wd\($0)", "\(identifier)_wd\($0)"]
                }
                UNUserNotificationCenter.current().removePendingNotificationRequests(withIdentifiers: requestIDs)
                self.emitEvent(["type": "scheduled", "id": identifier])
                result(identifier)
            } catch {
                result(FlutterError(code: "SCHEDULE_ERROR", message: error.localizedDescription, details: nil))
            }
        }
    }
    #endif

    private static var dismissTitle: String {
        switch Locale.current.language.languageCode?.identifier {
        case "de": return "Schließen"
        case "es": return "Cerrar"
        case "fr": return "Fermer"
        case "tr": return "Kapat"
        default: return "Dismiss"
        }
    }

    private func cancelAlarm(id: String, result: @escaping FlutterResult) {
        #if canImport(AlarmKit)
        if #available(iOS 26.0, *), let alarmUUID = UUID(uuidString: id) {
            try? AlarmManager.shared.cancel(id: alarmUUID)
        }
        #endif

        let ids = [id] + (1...7).map { "\(id)_wd\($0)" }
        UNUserNotificationCenter.current().removePendingNotificationRequests(withIdentifiers: ids)
        emitEvent(["type": "cancelled", "id": id])
        result(nil)
    }

    private func cancelAllAlarms(result: @escaping FlutterResult) {
        #if canImport(AlarmKit)
        if #available(iOS 26.0, *) {
            if let alarms = try? AlarmManager.shared.alarms {
                for alarm in alarms {
                    try? AlarmManager.shared.cancel(id: alarm.id)
                }
            }
        }
        #endif

        UNUserNotificationCenter.current().removeAllPendingNotificationRequests()
        emitEvent(["type": "cancelledAll"])
        result(nil)
    }

    private func getScheduledAlarms(result: @escaping FlutterResult) {
        UNUserNotificationCenter.current().getPendingNotificationRequests { requests in
            let items: [[String: Any]] = requests.map { req in
                [
                    "id": (req.content.userInfo["alarmId"] as? String) ?? req.identifier,
                    "identifier": req.identifier,
                    "title": req.content.title
                ]
            }
            DispatchQueue.main.async {
                #if canImport(AlarmKit)
                if #available(iOS 26.0, *), let alarms = try? AlarmManager.shared.alarms {
                    let systemItems: [[String: Any]] = alarms.map { alarm in
                        ["id": alarm.id.uuidString, "identifier": alarm.id.uuidString]
                    }
                    result(items + systemItems)
                    return
                }
                #endif
                result(items)
            }
        }
    }
}
