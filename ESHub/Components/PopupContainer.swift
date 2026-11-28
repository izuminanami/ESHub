//
//  PopupContainer.swift
//  ESHub
//

import SwiftUI

/// 半透明の背景 + 閉じるボタン付きのポップアップ。背景タップでも閉じる。
struct PopupContainer<Content: View>: View {
    let onClose: () -> Void
    @ViewBuilder let content: Content

    var body: some View {
        ZStack {
            Color.black.opacity(0.3)
                .ignoresSafeArea()
                .onTapGesture(perform: onClose)

            VStack(spacing: 30) {
                HStack {
                    Spacer()
                    Button(action: onClose) {
                        Image(systemName: "xmark.circle.fill")
                            .foregroundColor(.primaryButton)
                            .font(.system(size: 30))
                    }
                }

                content

                Spacer()
            }
            .padding()
            .frame(width: 300, height: 500)
            .background(Color.popup)
            .cornerRadius(20)
            .shadow(radius: 5)
        }
    }
}

/// 通信中に画面操作を止めるオーバーレイ
struct LoadingOverlay: View {
    var body: some View {
        ZStack {
            Color.black.opacity(0.5)
                .ignoresSafeArea()
            ProgressView("Please wait...")
        }
    }
}
