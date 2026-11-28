//
//  AdMobBannerComponent.swift
//  ESHub
//
//  Created by 泉七海 on 2025/05/07.
//

import SwiftUI

/// 画面下部のバナー広告。広告削除を購入済みなら何も表示しない。
struct AdBannerContainerView: View {
    @EnvironmentObject private var store: Store

    var body: some View {
        if !store.isPurchased {
            VStack {
                Spacer()
                AdMobBannerView()
                    .frame(width: 320, height: 50)
            }
        }
    }
}

/// 各画面共通の土台（背景色 + 下部バナー広告）
struct ScreenContainer<Content: View>: View {
    @ViewBuilder let content: Content

    var body: some View {
        ZStack {
            Color.background
                .ignoresSafeArea()
            content
            AdBannerContainerView()
        }
    }
}
