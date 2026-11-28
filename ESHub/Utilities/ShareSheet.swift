//
//  ShareSheet.swift
//  ESHub
//
//  Created by 泉七海 on 2025/05/03.
//

import SwiftUI

struct ShareSheet: UIViewControllerRepresentable {
    var activityItems: [Any]

    func makeUIViewController(context: Context) -> UIActivityViewController {
        UIActivityViewController(activityItems: activityItems, applicationActivities: nil)
    }

    func updateUIViewController(_ uiViewController: UIActivityViewController, context: Context) {}
}

extension View {
    /// 共有するテキストがセットされたら共有シートを表示する
    func shareSheet(text: Binding<String?>) -> some View {
        sheet(isPresented: text.isPresent()) {
            ShareSheet(activityItems: [text.wrappedValue ?? ""])
        }
    }
}
