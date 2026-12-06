import Flutter
import UIKit

@main
@objc class AppDelegate: FlutterAppDelegate, FlutterImplicitEngineDelegate {
    func didInitializeImplicitFlutterEngine(_ engineBridge: FlutterImplicitEngineBridge) {
        GeneratedPluginRegistrant.register(with: engineBridge.pluginRegistry)
        let messenger = engineBridge.applicationRegistrar.messenger()
        AlarmKitBridge.register(with: messenger)
        StoreKit2Bridge.register(with: messenger)
        NailFreePhotoBridge.register(with: messenger)
        NailFreeShortcutBridge.shared.register(with: messenger)
    }
}
