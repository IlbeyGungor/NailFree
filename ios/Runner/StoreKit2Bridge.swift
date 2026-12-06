import Flutter
import Foundation
import StoreKit
import UIKit

@MainActor
final class StoreKit2Bridge: NSObject {
    static let channelName = "com.app.storekit2/methods"

    private static let shared = StoreKit2Bridge()
    private var channel: FlutterMethodChannel?
    private var updatesTask: Task<Void, Never>?

    static func register(with messenger: FlutterBinaryMessenger) {
        let channel = FlutterMethodChannel(name: channelName, binaryMessenger: messenger)
        shared.channel = channel
        channel.setMethodCallHandler { call, result in
            Task { @MainActor in
                await shared.handle(call, result: result)
            }
        }
        shared.startTransactionUpdatesListener()
    }

    private func startTransactionUpdatesListener() {
        guard updatesTask == nil else { return }
        updatesTask = Task { [weak self] in
            for await verification in Transaction.updates {
                guard case .verified(let transaction) = verification else { continue }
                await transaction.finish()
                self?.channel?.invokeMethod("entitlementsChanged", arguments: nil)
            }
        }
    }

    private func activeEntitlements() async -> [String] {
        var ids = Set<String>()
        // StoreKit includes auto-renewables in subscribed or grace-period state.
        // Expiration alone could incorrectly remove access during billing grace.
        for await entitlement in Transaction.currentEntitlements {
            guard case .verified(let transaction) = entitlement,
                  transaction.revocationDate == nil,
                  !transaction.isUpgraded else { continue }
            if transaction.productType == .autoRenewable || transaction.productType == .nonConsumable {
                ids.insert(transaction.productID)
            }
        }
        return ids.sorted()
    }

    private func activeScene() throws -> UIWindowScene {
        guard let scene = UIApplication.shared.connectedScenes
            .compactMap({ $0 as? UIWindowScene })
            .first(where: { $0.activationState == .foregroundActive }) else {
            throw BridgeError.noActiveScene
        }
        return scene
    }

    private func handle(_ call: FlutterMethodCall, result: @escaping FlutterResult) async {
        let args = call.arguments as? [String: Any]
        do {
            switch call.method {
            case "fetchProducts":
                guard let ids = args?["productIds"] as? [String] else {
                    throw BridgeError.invalidArguments
                }
                let products = try await Product.products(for: ids)
                result(products.map { product -> [String: Any] in
                    var payload: [String: Any] = [
                        "id": product.id,
                        "displayName": product.displayName,
                        "description": product.description,
                        "displayPrice": product.displayPrice
                    ]
                    if product.type == .autoRenewable, let period = product.subscription?.subscriptionPeriod {
                        payload["productType"] = "subscription"
                        payload["periodValue"] = period.value
                        payload["periodUnit"] = period.unit == .month ? "month" :
                            period.unit == .year ? "year" : "other"
                    } else if product.type == .nonConsumable {
                        payload["productType"] = "nonConsumable"
                    }
                    return payload
                })
            case "purchase":
                guard let id = args?["productId"] as? String else {
                    throw BridgeError.invalidArguments
                }
                guard let product = try await Product.products(for: [id]).first,
                      product.type == .nonConsumable || product.type == .autoRenewable else {
                    result("failed")
                    return
                }
                switch try await product.purchase() {
                case .success(.verified(let transaction)):
                    await transaction.finish()
                    channel?.invokeMethod("entitlementsChanged", arguments: nil)
                    result("purchased")
                case .success(.unverified):
                    result("unverified")
                case .pending:
                    result("pending")
                case .userCancelled:
                    result("cancelled")
                @unknown default:
                    result("failed")
                }
            case "getActiveEntitlements":
                result(await activeEntitlements())
            case "restorePurchases":
                try await AppStore.sync()
                result(await activeEntitlements())
            case "manageSubscriptions":
                try await AppStore.showManageSubscriptions(in: activeScene())
                result(nil)
            case "requestReview":
                AppStore.requestReview(in: try activeScene())
                result(nil)
            case "openStandardTerms":
                guard let terms = URL(string: "https://www.apple.com/legal/internet-services/itunes/dev/stdeula/"),
                      await UIApplication.shared.open(terms) else {
                    throw BridgeError.termsUnavailable
                }
                result(nil)
            default:
                result(FlutterMethodNotImplemented)
            }
        } catch {
            result(FlutterError(code: "STOREKIT_ERROR", message: error.localizedDescription, details: nil))
        }
    }
}

private enum BridgeError: LocalizedError {
    case invalidArguments
    case noActiveScene
    case termsUnavailable
}
