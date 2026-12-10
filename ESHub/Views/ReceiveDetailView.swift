//
//  ReceiveDetailView.swift
//  ESHub
//
//  Created by 泉七海 on 2025/04/24.
//

import SwiftUI

struct ReceiveDetailView: View {
    let entry: LiveEntry
    @State private var stagePlotImage: UIImage?

    var body: some View {
        GeometryReader { geometry in
            let titleWidth = geometry.size.width / 5
            let requestWidth = geometry.size.width / 3.5

            ScreenContainer {
                ScrollView {
                    Spacer()
                        .frame(height: 20)

                    Text("バンド名")
                        .padding(.vertical, 5)
                    Text(entry.bandName)
                        .font(.title3)
                        .foregroundColor(.primaryButton)
                        .singleLine()

                    Spacer()
                        .frame(height: 30)

                    HStack {
                        Spacer()
                            .frame(width: 20)
                        Text("曲名")
                            .frame(width: titleWidth, alignment: .leading)
                        Text("時間")
                            .frame(width: 50, alignment: .leading)
                        Text("音響要望")
                            .frame(width: requestWidth, alignment: .leading)
                        Text("照明要望")
                            .frame(width: requestWidth, alignment: .leading)
                    }
                    .padding(.vertical, 5)

                    ForEach(entry.titledSongs) { song in
                        HStack {
                            Spacer()
                                .frame(width: 20)
                            Text(song.title)
                                .singleLine()
                                .frame(width: titleWidth, alignment: .leading)
                            Text(song.durationInSeconds > 0 ? song.formattedDuration : "")
                                .singleLine()
                                .frame(width: 50, alignment: .leading)
                            Text(song.sound)
                                .singleLine()
                                .frame(width: requestWidth, alignment: .leading)
                            Text(song.lighting)
                                .singleLine()
                                .frame(width: requestWidth, alignment: .leading)
                        }
                        .padding(.vertical, 2)
                    }

                    if entry.totalDurationSeconds > 0 {
                        HStack {
                            Spacer()
                                .frame(width: geometry.size.width / 15)
                            Text("合計時間：" + entry.totalDurationText)
                            Spacer()
                        }
                    }

                    Spacer()
                        .frame(height: 30)

                    Text("バンドメンバー")
                        .font(.title3)
                        .padding(.vertical, 5)

                    VStack(alignment: .leading) {
                        ForEach(entry.namedMembers) { member in
                            HStack {
                                Text(member.role)
                                    .frame(width: 50)
                                Text(":")
                                Text(member.name)
                                    .foregroundColor(member.isLeader ? .primaryButton : .primary)
                                    .singleLine()
                            }
                            .padding(.horizontal)
                        }
                    }

                    if let stagePlot = entry.stagePlot {
                        section("セット図") {
                            StagePlotCanvas(plot: stagePlot)
                                .frame(width: min(geometry.size.width * 0.9, 700))
                            Button {
                                stagePlotImage = renderStagePlotImage(stagePlot)
                            } label: {
                                Text("画像で共有する")
                            }
                            .foregroundColor(.primaryButton)
                            .padding(.top, 5)
                        }
                    }

                    section("SE") {
                        Text(entry.seEnabled ? "あり" : "なし")
                    }

                    if !entry.otherRequest.isEmpty {
                        section("その他") {
                            Text(entry.otherRequest)
                                .padding(.horizontal)
                                .lineLimit(5)
                                .truncationMode(.tail)
                        }
                    }

                    Spacer()
                        .frame(height: 30)

                    Text("提出日時：" + entry.createdAtText)
                        .padding(.vertical, 5)

                    Spacer()
                        .frame(height: 70)
                }
            }
            .sheet(isPresented: $stagePlotImage.isPresent()) {
                if let stagePlotImage {
                    ShareSheet(activityItems: [stagePlotImage])
                }
            }
            .navigationTitle("バンド詳細(横画面推奨)")
            .frame(width: geometry.size.width, height: geometry.size.height)
        }
    }

    /// PAや照明スタッフに渡せるよう、バンド名付きのセット図を画像にする
    @MainActor
    private func renderStagePlotImage(_ stagePlot: StagePlot) -> UIImage? {
        let content = VStack(spacing: 8) {
            Text(entry.bandName)
                .font(.title3)
                .foregroundColor(.black)
            StagePlotCanvas(plot: stagePlot)
        }
        .padding()
        .frame(width: 800)
        .background(Color.white)
        .environment(\.colorScheme, .light)

        let renderer = ImageRenderer(content: content)
        renderer.scale = 2
        return renderer.uiImage
    }

    /// 見出し + 内容のブロック
    @ViewBuilder
    private func section<Content: View>(_ title: String, @ViewBuilder content: () -> Content) -> some View {
        Spacer()
            .frame(height: 30)
        Text(title)
            .font(.title3)
        Spacer()
            .frame(height: 10)
        content()
    }
}

private extension Text {
    func singleLine() -> some View {
        lineLimit(1).truncationMode(.tail)
    }
}
