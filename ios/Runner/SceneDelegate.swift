import Flutter
import UIKit

class SceneDelegate: FlutterSceneDelegate {
    override func scene(
        _ scene: UIScene,
        willConnectTo session: UISceneSession,
        options connectionOptions: UIScene.ConnectionOptions
    ) {
        for context in connectionOptions.urlContexts {
            NailFreeShortcutBridge.shared.open(context.url)
        }
        super.scene(scene, willConnectTo: session, options: connectionOptions)
    }

    override func scene(_ scene: UIScene, openURLContexts contexts: Set<UIOpenURLContext>) {
        let remaining = Set(contexts.filter { !NailFreeShortcutBridge.shared.open($0.url) })
        if !remaining.isEmpty { super.scene(scene, openURLContexts: remaining) }
    }
}
