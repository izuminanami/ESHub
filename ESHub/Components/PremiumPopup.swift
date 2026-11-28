//
//  PremiumPopup.swift
//  ESHub
//

import SwiftUI

/// 広告削除(ESHub Premium)の購入ポップアップ
struct PremiumPopup: View {
    @EnvironmentObject private var store: Store
    let onClose: () -> Void

    var body: some View {
        PopupContainer(onClose: onClose) {
            VStack(spacing: 30) {
                if let product = store.removeAdsProduct {
                    Text("【ESHub Premium】")
                        .font(.title)

                    Text("「プレミアム機能：広告の削除」\n一度の購入で、永続的に広告を非表示にできます")

                    Text("¥320")
                        .font(.headline)

                    Button {
                        Task { await store.purchase(product: product) }
                    } label: {
                        SmallButtonLabelComponent(text: "購入")
                    }

                    Button {
                        Task { await store.restorePurchase() }
                    } label: {
                        Text("購入を復元")
                            .foregroundColor(.primaryButton)
                    }
                } else {
                    ProgressView("loading...")
                }
            }
        }
    }
}
