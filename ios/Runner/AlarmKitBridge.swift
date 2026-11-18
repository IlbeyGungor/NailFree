import Flutter
import Foundation
import UIKit
import UserNotifications

#if canImport(AlarmKit)
import AlarmKit
#endif

/// Bridges Flutter MethodChannel `com.app.alarmkit/methods` to iOS 26 AlarmKit
/// with automatic UNUserNotificationCenter fallback for iOS 17–25.
final class AlarmKitBridge: NSObject {
    static let channelName = "com.app.alarmkit/methods"

    static func register(with messenger: FlutterBinaryMessenger) {
        let channel = FlutterMethodChannel(name: channelName, binaryMessenger: messenger)
        let instance = AlarmKitBridge()
        channel.setMethodCallHandler(instance.handle)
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
        case "cancelAlarm":
            guard let args = call.arguments as? [String: Any], let id = args["id"] as? String else {
                result(FlutterError(code: "INVALID_ARGS", message: "Missing alarm id", details: nil))
                return
            }
            cancelAlarm(id: id, result: result)
        default:
            result(FlutterMethodNotImplemented)
        }
    }

    private func supportsAlarmKit() -> Bool {
        #if canImport(AlarmKit)
        if #available(iOS 26.0, *) {
            return true
        }
        #endif
        return false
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

        // TODO(ios-native-engineer): Wire AlarmKit AlarmManager.shared.schedule(...) on iOS 26+
        // Fallback for iOS 17–25 via UNUserNotificationCenter:
        let content = UNMutableNotificationContent()
        content.title = title
        content.sound = .default

        var dateComponents = DateComponents()
        dateComponents.hour = hour
        dateComponents.minute = minute

        let trigger = UNCalendarNotificationTrigger(dateMatching: dateComponents, repeats: false)
        let request = UNNotificationRequest(identifier: id, content: content, trigger: trigger)

        UNUserNotificationCenter.current().add(request) { error in
            DispatchQueue.main.async {
                if let error = error {
                    result(FlutterError(code: "SCHEDULE_ERROR", message: error.localizedDescription, details: nil))
                } else {
                    result(id)
                }
            }
        }
    }

    private func cancelAlarm(id: String, result: @escaping FlutterResult) {
        UNUserNotificationCenter.current().removePendingNotificationRequests(withIdentifiers: [id])
        result(nil)
    }
}
