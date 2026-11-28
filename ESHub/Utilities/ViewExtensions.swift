//
//  ViewExtensions.swift
//  ESHub
//
//  Created by 泉七海 on 2025/05/01.
//

import SwiftUI

extension View {
    func hideKeyboardOnTap() -> some View {
        onTapGesture {
            UIApplication.shared.sendAction(#selector(UIResponder.resignFirstResponder), to: nil, from: nil, for: nil)
        }
    }

    /// オプショナルな値がセットされたら遷移し、戻ったら nil に戻す `navigationDestination`（iOS 16対応）
    func navigationDestination<Item, Destination: View>(
        unwrapping item: Binding<Item?>,
        @ViewBuilder destination: @escaping (Item) -> Destination
    ) -> some View {
        navigationDestination(isPresented: item.isPresent()) {
            if let value = item.wrappedValue {
                destination(value)
            }
        }
    }
}

extension Binding {
    /// `Binding<T?>` を「値があるか」の `Binding<Bool>` に変換する。false が書き込まれたら nil にする。
    func isPresent<Wrapped>() -> Binding<Bool> where Value == Wrapped? {
        Binding<Bool>(
            get: { wrappedValue != nil },
            set: { if !$0 { wrappedValue = nil } }
        )
    }
}

extension UIApplication {
    /// 現在表示中の最前面の ViewController
    var topViewController: UIViewController? {
        let keyWindow = connectedScenes
            .compactMap { $0 as? UIWindowScene }
            .flatMap(\.windows)
            .first(where: \.isKeyWindow)

        var top = keyWindow?.rootViewController
        while let presented = top?.presentedViewController {
            top = presented
        }
        return top
    }
}
