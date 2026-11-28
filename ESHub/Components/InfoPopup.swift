//
//  InfoPopup.swift
//  ESHub
//
//  Created by 泉七海 on 2025/05/05.
//

import SwiftUI

/// 使い方の説明ポップアップ
struct InfoPopup: View {
    let onClose: () -> Void

    var body: some View {
        PopupContainer(onClose: onClose) {
            Text("【使い方】")
                .font(.title)

            VStack(alignment: .leading, spacing: 10) {
                Text("【ライブ主催者の方へ】")
                    .font(.headline)

                Text("「ライブを開催する」からライブ名と合言葉を設定してください。\n設定後、ライブ名を出演希望者に伝えてください。\n集まったESは「ESを確認する」から管理、出力できます。\n")

                Text("【出演希望者の方へ】")
                    .font(.headline)

                Text("「ESを提出する」から主催者に伝えられたライブ名を入力し、必要な情報を記入してESを提出してください。")
            }
        }
    }
}
