//
//  StagePlotCanvas.swift
//  ESHub
//

import SwiftUI

/// セット図の描画。`onMove` を渡すと機材をドラッグで動かせる。
struct StagePlotCanvas: View {
    let plot: StagePlot
    var selectedID: UUID?
    var onSelect: ((UUID?) -> Void)?
    var onMove: ((UUID, Double, Double) -> Void)?

    /// ドラッグ開始時の機材位置
    @State private var dragOrigin: (id: UUID, x: Double, y: Double)?

    private static let stageSpace = "stagePlotStage"

    private var isEditable: Bool {
        onMove != nil
    }

    var body: some View {
        VStack(spacing: 4) {
            GeometryReader { geometry in
                let size = geometry.size

                ZStack(alignment: .topLeading) {
                    Color.popup
                        .contentShape(Rectangle())
                        .onTapGesture { onSelect?(nil) }

                    ForEach(plot.items) { item in
                        itemView(item, stageSize: size)
                    }
                }
            }
            .coordinateSpace(name: Self.stageSpace)
            .aspectRatio(StagePlot.aspectRatio, contentMode: .fit)
            .clipped()
            .overlay(Rectangle().stroke(Color.text, lineWidth: 1))
            // 客席側の辺を太線にして向きがわかるようにする
            .overlay(alignment: .bottom) {
                Rectangle()
                    .fill(Color.primaryButton)
                    .frame(height: 3)
            }

            Text("客席")
                .font(.caption)
                .foregroundColor(.gray)
        }
    }

    private func itemView(_ item: StagePlotItem, stageSize: CGSize) -> some View {
        let width = stageSize.width * item.kind.relativeSize.width
        let height = stageSize.height * item.kind.relativeSize.height
        let isSelected = item.id == selectedID
        let lineColor = isSelected ? Color.primaryButton : Color.text
        let fontSize = max(8, min(stageSize.width * 0.022, 12))

        return StagePlotSymbol(kind: item.kind, color: lineColor, lineWidth: isSelected ? 2 : 1)
            .frame(width: width, height: height)
            .overlay(alignment: labelAlignment(for: item.kind)) {
                if !item.label.isEmpty {
                    Text(item.label)
                        .font(.system(size: fontSize))
                        .foregroundColor(lineColor)
                        .lineLimit(1)
                        .minimumScaleFactor(0.6)
                        .frame(width: item.kind.showsLabelBelow ? width * 2.4 : width * 0.9)
                        .frame(height: item.kind == .keyboard ? height * 0.6 : nil) // スタンド部分を避けて鍵盤の中に書く
                        .fixedSize(horizontal: false, vertical: true)
                        .offset(y: item.kind.showsLabelBelow ? fontSize + 3 : 0)
                }
            }
            .contentShape(Rectangle())
            .onTapGesture { onSelect?(item.id) }
            .gesture(isEditable ? dragGesture(for: item, stageSize: stageSize) : nil)
            .position(x: item.x * stageSize.width, y: item.y * stageSize.height)
    }

    private func labelAlignment(for kind: StagePlotItemKind) -> Alignment {
        if kind.showsLabelBelow {
            return .bottom
        }
        return kind == .keyboard ? .top : .center
    }

    private func dragGesture(for item: StagePlotItem, stageSize: CGSize) -> some Gesture {
        // 機材自身の座標系だと動かすたびに基準がずれて表示が揺れるので、ステージの座標系で測る
        DragGesture(minimumDistance: 2, coordinateSpace: CoordinateSpace.named(Self.stageSpace))
            .onChanged { value in
                if dragOrigin?.id != item.id {
                    dragOrigin = (item.id, item.x, item.y)
                    onSelect?(item.id)
                }
                guard let origin = dragOrigin, stageSize.width > 0, stageSize.height > 0 else {
                    return
                }
                onMove?(
                    item.id,
                    StagePlotItem.clamp(origin.x + value.translation.width / stageSize.width),
                    StagePlotItem.clamp(origin.y + value.translation.height / stageSize.height)
                )
            }
            .onEnded { _ in
                dragOrigin = nil
            }
    }
}

#Preview {
    StagePlotCanvas(plot: .standard)
        .padding()
}
