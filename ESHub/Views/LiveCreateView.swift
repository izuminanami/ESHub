//
//  LiveCreateView.swift
//  ESHub
//
//  Created by 泉七海 on 2025/05/03.
//

import SwiftUI

struct LiveCreateView: View {
    @EnvironmentObject private var store: Store
    @StateObject private var interstitial = InterstitialAdManager()
    @State private var createdLive: LiveEvent?
    @State private var liveName = ""
    @State private var alertMessage: String?
    @State private var isSending = false // 作成ボタン連打対策

    var body: some View {
        NavigationStack {
            ScreenContainer {
                VStack {
                    Spacer()
                        .frame(height: 50)

                    UnderlineTextFieldStyleComponent(title: "ライブ名", placeholder: "ex) 2025/5/1_ES大学軽音部_新歓ライブ", inputText: $liveName)

                    Text("日付、団体名、ライブタイトルなどを含めて被らないものにしてください")
                        .font(.subheadline)
                        .foregroundColor(.gray)
                        .padding(.horizontal)

                    Button {
                        createLive()
                    } label: {
                        SmallButtonLabelComponent(text: "作成")
                    }
                    .disabled(isSending)

                    Spacer()
                }

                if isSending {
                    LoadingOverlay()
                }
            }
            .hideKeyboardOnTap()
            .alert("作成エラー", isPresented: $alertMessage.isPresent()) {
                Button("OK", role: .cancel) {}
            } message: {
                Text(alertMessage ?? "")
            }
            .navigationDestination(unwrapping: $createdLive) { live in
                LiveCreateCompleteView(live: live)
            }
            .onAppear {
                interstitial.load()
            }
        }
        .navigationTitle("ライブを開催する")
    }

    private func createLive() {
        guard !isSending else {
            return
        }

        let trimmedLiveName = liveName.trimmed
        guard NetworkManager.shared.isConnected else {
            alertMessage = "ネットワークに接続されていません"
            return
        }
        guard !trimmedLiveName.isEmpty else {
            alertMessage = "ライブ名を入力してください"
            return
        }

        isSending = true
        Task {
            defer { isSending = false }
            do {
                let live = try await FirestoreManager.shared.createLive(name: trimmedLiveName)
                liveName = live.name
                createdLive = live

                if !store.isPurchased {
                    interstitial.present()
                }
            } catch {
                alertMessage = "作成失敗：\(error.localizedDescription)"
            }
        }
    }
}

#Preview {
    LiveCreateView()
        .environmentObject(Store())
}
