//
//  LiveCreateCompleteView.swift
//  ESHub
//
//  Created by 泉七海 on 2025/05/03.
//

import SwiftUI

struct LiveCreateCompleteView: View {
    @State private var shareText: String?
    let live: LiveEvent

    var body: some View {
        NavigationStack {
            ScreenContainer {
                VStack(spacing: 30) {
                    Text("作成完了")
                        .font(.title)

                    HStack {
                        Button {
                            shareText = live.manageShareMessage
                        } label: {
                            MiddleButtonLabelComponent(text: "管理URL共有")
                        }

                        Button {
                            shareText = live.entryShareMessage
                        } label: {
                            MiddleButtonLabelComponent(text: "応募URL共有")
                        }
                    }

                    BackToHomeLink()
                }
            }
            .shareSheet(text: $shareText)
        }
        .navigationBarBackButtonHidden()
    }
}

/// 完了画面からホームへ戻るリンク
struct BackToHomeLink: View {
    var body: some View {
        NavigationLink {
            HomeView()
        } label: {
            Text("ホームに戻る")
                .font(.title3)
                .foregroundColor(.primaryButton)
        }
    }
}

#Preview {
    LiveCreateCompleteView(live: LiveEvent(id: "preview-live", name: "模擬データ"))
        .environmentObject(Store())
        .environmentObject(AppRouter())
}
