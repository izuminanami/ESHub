//
//  ReceiveLoginView.swift
//  ESHub
//
//  Created by 泉七海 on 2025/04/22.
//

import SwiftUI

struct ReceiveLoginView: View {
    @State private var authorizedLive: LiveEvent?
    @State private var manageURLText = ""
    @State private var alertMessage: String?

    var body: some View {
        NavigationStack {
            ScreenContainer {
                VStack {
                    Spacer()
                        .frame(height: 50)

                    UnderlineTextFieldStyleComponent(title: "管理URL", placeholder: "管理用URLを入力してください", inputText: $manageURLText)

                    Text("ライブ作成完了画面で共有される管理用URLを入力してください")
                        .font(.subheadline)
                        .foregroundColor(.gray)
                        .padding(.horizontal)

                    Spacer()
                        .frame(height: 50)

                    Button {
                        openManagePage()
                    } label: {
                        SmallButtonLabelComponent(text: "表示")
                    }

                    Spacer()
                }
            }
            .hideKeyboardOnTap()
            .alert("表示エラー", isPresented: $alertMessage.isPresent()) {
                Button("OK", role: .cancel) {}
            } message: {
                Text(alertMessage ?? "")
            }
            .navigationDestination(unwrapping: $authorizedLive) { live in
                ReceiveListView(live: live)
            }
        }
        .navigationTitle("ESを確認する")
    }

    private func openManagePage() {
        guard NetworkManager.shared.isConnected else {
            alertMessage = "ネットワークに接続されていません"
            return
        }
        guard !manageURLText.isBlank else {
            alertMessage = "管理URLを入力してください"
            return
        }
        guard case .manage(let adminToken) = DeepLinkDestination(string: manageURLText) else {
            alertMessage = "管理URLが正しくありません"
            return
        }

        Task {
            do {
                guard let live = try await FirestoreManager.shared.fetchLive(adminToken: adminToken) else {
                    alertMessage = "入力されたライブは存在しません"
                    return
                }
                manageURLText = live.manageURL.absoluteString
                authorizedLive = live
            } catch {
                alertMessage = "表示失敗：\(error.localizedDescription)"
            }
        }
    }
}

#Preview {
    ReceiveLoginView()
        .environmentObject(Store())
}
