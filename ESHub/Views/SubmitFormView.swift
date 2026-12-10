//
//  SubmitFormView.swift
//  ESHub
//
//  Created by 泉七海 on 2025/04/22.
//

import SwiftUI

struct SubmitFormView: View {
    @EnvironmentObject private var store: Store
    @StateObject private var interstitial = InterstitialAdManager()
    @State private var entryURLText: String
    @State private var bandName = ""
    @State private var songs = SongEntry.emptyRows(count: 10)
    @State private var members = BandMember.defaultLineup
    @State private var seEnabled = true
    @State private var otherRequest = ""
    @State private var stagePlot: StagePlot?
    @State private var isEditingStagePlot = false
    @State private var editingSongID: UUID? // 時間ピッカーで編集中の曲
    @State private var alertMessage: String?
    @State private var isSending = false // 提出ボタン連打対策
    @State private var isSubmitted = false
    let live: LiveEvent?

    init(live: LiveEvent? = nil) {
        self.live = live
        _entryURLText = State(initialValue: live?.entryURL.absoluteString ?? "")
    }

    var body: some View {
        GeometryReader { geometry in
            let formWidth = geometry.size.width / 1.5
            let titleFormWidth = geometry.size.width / 5
            let requestFormWidth = geometry.size.width / 4

            NavigationStack {
                ScreenContainer {
                    ScrollView {
                        Spacer()
                            .frame(height: 20)

                        if let live {
                            HStack {
                                Text("ライブ名：")
                                Text(live.name)
                                    .frame(width: formWidth, alignment: .leading)
                                    .foregroundColor(.primaryButton)
                            }
                            .padding(.horizontal)
                        } else {
                            labeledField("応募URL：", placeholder: "共有されたURLを入力してください", text: $entryURLText, width: formWidth)
                        }

                        Spacer()
                            .frame(height: 20)

                        labeledField("バンド名：", placeholder: "バンド名を入力してください", text: $bandName, width: formWidth)

                        HStack {
                            Spacer()
                                .frame(width: 20)
                            Text("曲名")
                                .frame(width: titleFormWidth, alignment: .leading)
                            Text("時間")
                                .frame(width: 80, alignment: .leading)
                            Text("音響要望")
                                .frame(width: requestFormWidth, alignment: .leading)
                            Text("照明要望")
                                .frame(width: requestFormWidth, alignment: .leading)
                        }
                        .padding()

                        ForEach($songs) { $song in
                            HStack {
                                UnderlineTextFieldStyleComponent(placeholder: "曲名", inputText: $song.title)
                                    .frame(width: titleFormWidth)
                                Button("\(song.minute)分\(song.second)秒") {
                                    withAnimation { editingSongID = song.id }
                                }
                                .foregroundColor(.primaryButton)
                                .frame(width: 80)
                                UnderlineTextFieldStyleComponent(placeholder: "音響要望", inputText: $song.sound)
                                    .frame(width: requestFormWidth)
                                UnderlineTextFieldStyleComponent(placeholder: "照明要望", inputText: $song.lighting)
                                    .frame(width: requestFormWidth)
                            }
                            .padding(.horizontal)
                        }

                        Spacer()
                            .frame(height: 20)

                        Text("バンドメンバー")
                        Text("リーダーの名前の前に⭐︎をつけてください")
                            .font(.subheadline)
                            .foregroundColor(.gray)

                        ForEach($members) { $member in
                            HStack {
                                Text(member.role)
                                    .frame(width: 50, alignment: .leading)
                                Text(":")
                                UnderlineTextFieldStyleComponent(placeholder: "いない場合は空欄", inputText: $member.name)
                                    .frame(width: formWidth)
                            }
                            .padding(.horizontal)
                        }

                        stagePlotSection(width: formWidth)

                        Spacer()
                            .frame(height: 20)

                        Text("SE")
                        Picker("", selection: $seEnabled) {
                            Text("あり").tag(true)
                            Text("なし").tag(false)
                        }
                        .pickerStyle(.segmented)
                        .frame(width: 100)

                        Spacer()
                            .frame(height: 20)

                        Text("その他")
                        UnderlineTextFieldStyleComponent(placeholder: "その他要望があれば入力してください", inputText: $otherRequest)
                            .frame(width: geometry.size.width / 1.25)

                        Spacer()
                            .frame(height: 20)

                        Button {
                            submit()
                        } label: {
                            SmallButtonLabelComponent(text: "提出")
                        }
                        .disabled(isSending)

                        Spacer()
                            .frame(height: 70)
                    }

                    if let index = songs.firstIndex(where: { $0.id == editingSongID }) {
                        DurationPickerPopup(song: $songs[index]) {
                            withAnimation { editingSongID = nil }
                        }
                    }

                    if isSending {
                        LoadingOverlay()
                    }
                }
                .hideKeyboardOnTap()
                .alert("提出エラー", isPresented: $alertMessage.isPresent()) {
                    Button("OK", role: .cancel) {}
                } message: {
                    Text(alertMessage ?? "")
                }
                .navigationDestination(isPresented: $isSubmitted) {
                    SubmitCompleteView()
                }
                .onAppear {
                    interstitial.load()
                }
                .sheet(isPresented: $isEditingStagePlot) {
                    StagePlotEditorView(plot: stagePlot ?? .standard) { edited in
                        stagePlot = edited.isEmpty ? nil : edited
                    }
                }
            }
            .navigationTitle("ESを提出する(横画面推奨)")
            .frame(width: geometry.size.width, height: geometry.size.height)
        }
    }

    private func labeledField(_ label: String, placeholder: String, text: Binding<String>, width: CGFloat) -> some View {
        HStack {
            Text(label)
            UnderlineTextFieldStyleComponent(placeholder: placeholder, inputText: text)
                .frame(width: width)
        }
        .padding(.horizontal)
    }

    // MARK: - Stage Plot

    /// セット図(任意)の作成・プレビュー
    @ViewBuilder
    private func stagePlotSection(width: CGFloat) -> some View {
        Spacer()
            .frame(height: 20)

        Text("セット図")
        Text("楽器・アンプの配置がある場合のみ作成してください")
            .font(.subheadline)
            .foregroundColor(.gray)

        if let stagePlot {
            StagePlotCanvas(plot: stagePlot)
                .frame(width: width)
                .padding(.top, 5)
                .onTapGesture { isEditingStagePlot = true }

            HStack(spacing: 30) {
                Button("編集する") { isEditingStagePlot = true }
                Button("削除する") { self.stagePlot = nil }
            }
            .foregroundColor(.primaryButton)
            .padding(.top, 5)
        } else {
            Button("セット図を作成する") {
                isEditingStagePlot = true
            }
            .foregroundColor(.primaryButton)
            .padding(.top, 5)
        }
    }

    // MARK: - Submit

    /// 入力内容の不備があればエラーメッセージを返す
    private var validationError: String? {
        if !NetworkManager.shared.isConnected {
            return "ネットワークに接続されていません"
        }
        if live == nil && entryURLText.isBlank {
            return "応募URLを入力してください"
        }
        if bandName.isBlank {
            return "バンド名を入力してください"
        }
        if !songs.contains(where: \.hasTitle) {
            return "少なくとも1曲は入力してください"
        }
        return nil
    }

    private func submit() {
        guard !isSending else {
            return
        }
        if let validationError {
            alertMessage = validationError
            return
        }

        let draft = LiveEntryDraft(
            bandName: bandName.trimmed,
            members: members,
            songs: songs,
            seEnabled: seEnabled,
            otherRequest: otherRequest,
            stagePlot: stagePlot
        )

        isSending = true
        Task {
            defer { isSending = false }
            do {
                guard let targetLive = try await resolveLive() else {
                    alertMessage = "応募URLが正しくありません"
                    return
                }
                guard !targetLive.name.isEmpty else {
                    alertMessage = "入力されたライブは存在しません"
                    return
                }

                try await FirestoreManager.shared.submitEntry(to: targetLive, draft: draft)

                if !store.isPurchased {
                    interstitial.present()
                }
                isSubmitted = true
            } catch {
                alertMessage = "提出失敗：\(error.localizedDescription)"
            }
        }
    }

    /// 提出先のライブ。ディープリンクで開いた場合はそのライブ、手入力の場合は応募URLから取得する。
    private func resolveLive() async throws -> LiveEvent? {
        if let live {
            return live
        }
        guard case .entry(let liveID) = DeepLinkDestination(string: entryURLText) else {
            return nil
        }
        return try await FirestoreManager.shared.fetchLive(id: liveID)
    }
}

/// 曲の長さ(分・秒)を選ぶポップアップ
private struct DurationPickerPopup: View {
    @Binding var song: SongEntry
    let onClose: () -> Void

    private static let secondOptions = Array(stride(from: 0, to: 60, by: 5))

    var body: some View {
        ZStack {
            Color.black.opacity(0.3)
                .ignoresSafeArea()
                .onTapGesture(perform: onClose)

            VStack(spacing: 20) {
                HStack(spacing: 30) {
                    Picker("分", selection: $song.minute) {
                        ForEach(0..<20, id: \.self) { Text("\($0)分") }
                    }
                    .pickerStyle(.wheel)
                    .frame(width: 100)
                    .clipped()

                    Picker("秒", selection: $song.second) {
                        ForEach(Self.secondOptions, id: \.self) { Text("\($0)秒") }
                    }
                    .pickerStyle(.wheel)
                    .frame(width: 100)
                    .clipped()
                }

                Button("完了", action: onClose)
                    .frame(width: 60, height: 40)
                    .shadow(radius: 5)
                    .background(Color.primaryButton)
                    .foregroundColor(.white)
                    .cornerRadius(10)
            }
            .frame(width: 300, height: 400)
            .background(Color.popup)
            .cornerRadius(20)
            .shadow(radius: 5)
        }
    }
}

#Preview {
    SubmitFormView()
        .environmentObject(Store())
}
