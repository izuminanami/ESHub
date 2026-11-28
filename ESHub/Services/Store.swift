//
//  Store.swift
//  ESHub
//
//  Created by 泉七海 on 2025/05/07.
//

import SwiftUI
import StoreKit

/// 広告削除(買い切り)の購入状態を管理する。アプリ全体で1インスタンスを `environmentObject` で共有する。
@MainActor
final class Store: ObservableObject {
    @Published private(set) var removeAdsProduct: Product?
    @Published private(set) var isPurchased: Bool

    private let productID = AppConfiguration.removeAdsProductID

    init() {
        isPurchased = UserDefaults.standard.bool(forKey: productID)
    }

    func loadProducts() async {
        await checkPurchaseStatus()
        do {
            removeAdsProduct = try await Product.products(for: [productID]).first
        } catch {
            print("商品読み込みエラー: \(error)")
        }
    }

    func checkPurchaseStatus() async {
        for await result in Transaction.currentEntitlements {
            if case .verified(let transaction) = result, transaction.productID == productID {
                isPurchased = true
                return
            }
        }
        isPurchased = false
    }

    func purchase(product: Product) async {
        do {
            switch try await product.purchase() {
            case .success(.verified(let transaction)):
                await transaction.finish()
                UserDefaults.standard.set(true, forKey: productID)
                isPurchased = true
            case .success(.unverified):
                print("検証失敗")
            case .userCancelled:
                print("キャンセル")
            case .pending:
                print("保留中")
            @unknown default:
                print("未知の状態")
            }
        } catch {
            print("購入エラー: \(error)")
        }
    }

    func restorePurchase() async {
        do {
            try await AppStore.sync()
            await checkPurchaseStatus()
        } catch {
            print("復元エラー: \(error)")
        }
    }
}
