import Flutter
import Foundation

final class NailFreeShortcutBridge {
    static let shared = NailFreeShortcutBridge()

    private var channel: FlutterMethodChannel?
    private var pendingSos = false
    private var dartReady = false

    func register(with messenger: FlutterBinaryMessenger) {
        let channel = FlutterMethodChannel(name: "dev.nailfree/app", binaryMessenger: messenger)
        self.channel = channel
        channel.setMethodCallHandler { [weak self] call, result in
            guard let self, call.method == "consumeSos" else {
                result(FlutterMethodNotImplemented)
                return
            }
            self.dartReady = true
            result(self.pendingSos)
            self.pendingSos = false
        }
    }

    @discardableResult
    func open(_ url: URL) -> Bool {
        guard url.scheme == "nailfree", url.host == "sos" else { return false }
        if dartReady {
            channel?.invokeMethod("openSos", arguments: nil)
        } else {
            pendingSos = true
        }
        return true
    }
}
