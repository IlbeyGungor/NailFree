import Flutter
import Foundation
import StoreKit

/// Bridges Flutter MethodChannel `com.app.storekit2/methods` to StoreKit 2 (iOS 17+).
final class StoreKit2Bridge: NSObject {
    static let channelName = "com.app.storekit2/methods"

    private static let shared = StoreKit2Bridge()
    private var updatesTask: Task<Void, Never>?

    static func register(with messenger: FlutterBinaryMessenger) {
        let channel = FlutterMethodChannel(name: channelName, binaryMessenger: messenger)
        shared.startTransactionUpdatesListener()
        channel.setMethodCallHandler(shared.handle)
    }

    private func startTransactionUpdatesListener() {
        guard updatesTask == nil else { return }
        updatesTask = Task.detached(priority: .background) {
            for await verification in Transaction.updates {
                if case .verified(let transaction) = verification {
                    await transaction.finish()
                }
            }
        }
    }

    private func handle(_ call: FlutterMethodCall, result: @escaping FlutterResult) {
        switch call.method {
        case "fetchProducts":
            guard let args = call.arguments as? [String: Any],
                  let ids = args["productIds"] as? [String] else {
                result(FlutterError(code: "INVALID_ARGS", message: "Missing productIds", details: nil))
                return
            }
            Task {
                do {
                    let products = try await Product.products(for: ids)
                    let payload = products.map { product -> [String: Any] in
                        [
                            "id": product.id,
                            "displayName": product.displayName,
                            "description": product.description,
                            "displayPrice": product.displayPrice
                        ]
                    }
                    await MainActor.run { result(payload) }
                } catch {
                    await MainActor.run {
                        result(FlutterError(code: "STOREKIT_FETCH_ERROR", message: error.localizedDescription, details: nil))
                    }
                }
            }

        case "purchase":
            guard let args = call.arguments as? [String: Any],
                  let productId = args["productId"] as? String else {
                result(FlutterError(code: "INVALID_ARGS", message: "Missing productId", details: nil))
                return
            }
            Task {
                do {
                    guard let product = try await Product.products(for: [productId]).first else {
                        await MainActor.run { result("failed") }
                        return
                    }
                    let purchaseResult = try await product.purchase()
                    switch purchaseResult {
                    case .success(let verification):
                        switch verification {
                        case .verified(let transaction):
                            await transaction.finish()
                            await MainActor.run { result("purchased") }
                        case .unverified:
                            await MainActor.run { result("unverified") }
                        }
                    case .pending:
                        await MainActor.run { result("pending") }
                    case .userCancelled:
                        await MainActor.run { result("cancelled") }
                    @unknown default:
                        await MainActor.run { result("failed") }
                    }
                } catch {
                    await MainActor.run {
                        result(FlutterError(code: "STOREKIT_PURCHASE_ERROR", message: error.localizedDescription, details: nil))
                    }
                }
            }

        case "getActiveEntitlements":
            Task {
                var activeIds: [String] = []
                for await entitlement in Transaction.currentEntitlements {
                    if case .verified(let transaction) = entitlement {
                        activeIds.append(transaction.productID)
                    }
                }
                await MainActor.run { result(activeIds) }
            }

        case "restorePurchases":
            Task {
                do {
                    try await AppStore.sync()
                    var activeIds: [String] = []
                    for await entitlement in Transaction.currentEntitlements {
                        if case .verified(let transaction) = entitlement {
                            activeIds.append(transaction.productID)
                        }
                    }
                    await MainActor.run { result(activeIds) }
                } catch {
                    await MainActor.run {
                        result(FlutterError(code: "STOREKIT_RESTORE_ERROR", message: error.localizedDescription, details: nil))
                    }
                }
            }

        default:
            result(FlutterMethodNotImplemented)
        }
    }
}
