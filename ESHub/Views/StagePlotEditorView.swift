//
//  StagePlotEditorView.swift
//  ESHub
//

import SwiftUI

/// セット図の編集画面。機材を追加し、ドラッグで配置する。
struct StagePlotEditorView: View {
    @Environment(\.dismiss) private var dismiss
    @State private var plot: StagePlot
    @State private var selectedID: UUID?
    let onSave: (StagePlot) -> Void

    private let paletteColumns = [GridItem(.adaptive(minimum: 110), alignment: .leading)]

    init(plot: StagePlot, onSave: @escaping (StagePlot) -> Void) {
        _plot = State(initialValue: plot)
        self.onSave = onSave
    }

    private var selectedIndex: Int? {
        plot.items.firstIndex(where: { $0.id == selectedID })
    }

    var body: some View {
        NavigationStack {
            ScreenContainer {
                ScrollView {
                    Spacer()
                        .frame(height: 10)

                    Text("機材はドラッグで動かせます")
                        .font(.subheadline)
                        .foregroundColor(.gray)

                    StagePlotCanvas(
                        plot: plot,
                        selectedID: selectedID,
                        onSelect: { selectedID = $0 },
                        onMove: move
                    )
                    .frame(maxWidth: 700)
                    .padding(.horizontal)

                    if let index = selectedIndex {
                        HStack(alignment: .bottom) {
                            UnderlineTextFieldStyleComponent(placeholder: "名前・機種名(例: JC-120)", inputText: $plot.items[index].label)
                            Button("削除") {
                                plot.items.remove(at: index)
                                selectedID = nil
                            }
                            .foregroundColor(.primaryButton)
                            .padding(.trailing)
                            .padding(.bottom, 8)
                        }
                        .padding(.top, 10)
                    }

                    Spacer()
                        .frame(height: 20)

                    Text("機材を追加")

                    // 記号の見本を兼ねた追加ボタン
                    LazyVGrid(columns: paletteColumns, spacing: 16) {
                        ForEach(StagePlotItemKind.paletteCases) { kind in
                            Button {
                                add(kind)
                            } label: {
                                HStack(spacing: 8) {
                                    StagePlotSymbol(kind: kind, color: .primaryButton)
                                        .frame(width: 26, height: 20)
                                    Text(kind.displayName)
                                        .foregroundColor(.primaryButton)
                                }
                            }
                        }
                    }
                    .padding()

                    HStack(spacing: 30) {
                        Button("標準配置に戻す") {
                            plot = .standard
                            selectedID = nil
                        }
                        Button("すべて消す") {
                            plot = StagePlot()
                            selectedID = nil
                        }
                    }
                    .font(.subheadline)
                    .foregroundColor(.gray)

                    Spacer()
                        .frame(height: 20)

                    Button {
                        onSave(plot)
                        dismiss()
                    } label: {
                        SmallButtonLabelComponent(text: "保存")
                    }

                    Spacer()
                        .frame(height: 70)
                }
            }
            .hideKeyboardOnTap()
            .navigationTitle("セット図")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("キャンセル") { dismiss() }
                        .foregroundColor(.text)
                }
            }
        }
    }

    private func add(_ kind: StagePlotItemKind) {
        // 中央に重ならないよう少しずつずらして置く
        let offset = Double(plot.items.count % 5) * 0.04
        let item = StagePlotItem(kind: kind, x: 0.4 + offset, y: 0.4 + offset)
        plot.items.append(item)
        selectedID = item.id
    }

    private func move(id: UUID, x: Double, y: Double) {
        guard let index = plot.items.firstIndex(where: { $0.id == id }) else {
            return
        }
        plot.items[index].x = x
        plot.items[index].y = y
    }
}

#Preview {
    StagePlotEditorView(plot: .standard) { _ in }
        .environmentObject(Store())
}
