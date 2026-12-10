//
//  StagePlotSymbol.swift
//  ESHub
//
//  ライブハウスの手書きセット図で使われる記号
//

import SwiftUI

/// 機材1つ分の記号。与えられた枠いっぱいに描く。
struct StagePlotSymbol: View {
    let kind: StagePlotItemKind
    var color: Color = .text
    var lineWidth: CGFloat = 1

    var body: some View {
        let style = StrokeStyle(lineWidth: lineWidth, lineCap: .round, lineJoin: .round)

        ZStack {
            switch kind {
            case .vocalMic, .chorusMic:
                MicSymbolShape().stroke(color, style: style)
            case .guitarAmp, .bassAmp, .other:
                Rectangle()
                    .stroke(color, style: kind == .other ? StrokeStyle(lineWidth: lineWidth, dash: [4, 3]) : style)
            case .drums:
                DrumKitShape().stroke(color, style: style)
                DrumCymbalShape().stroke(color, style: StrokeStyle(lineWidth: lineWidth, dash: [3, 3]))
            case .keyboard:
                KeyboardSymbolShape().stroke(color, style: style)
            case .monitor:
                MonitorSymbolShape().stroke(color, style: style)
            case .di:
                labeledBox("DI", style: style)
            case .power:
                labeledBox("AC", style: style)
            }
        }
        .contentShape(Rectangle())
    }

    private func labeledBox(_ text: String, style: StrokeStyle) -> some View {
        Rectangle()
            .stroke(color, style: style)
            .overlay(
                Text(text)
                    .font(.system(size: 10))
                    .minimumScaleFactor(0.5)
                    .foregroundColor(color)
            )
    }
}

/// マイクスタンド: 〇に×
private struct MicSymbolShape: Shape {
    func path(in rect: CGRect) -> Path {
        let radius = min(rect.width, rect.height) / 2
        let center = CGPoint(x: rect.midX, y: rect.midY)
        let cross = radius * 0.7

        var path = Path()
        path.addEllipse(in: CGRect(x: center.x - radius, y: center.y - radius, width: radius * 2, height: radius * 2))
        path.move(to: CGPoint(x: center.x - cross, y: center.y - cross))
        path.addLine(to: CGPoint(x: center.x + cross, y: center.y + cross))
        path.move(to: CGPoint(x: center.x + cross, y: center.y - cross))
        path.addLine(to: CGPoint(x: center.x - cross, y: center.y + cross))
        return path
    }
}

/// 返し(ウェッジモニター): 客席側が広い台形
private struct MonitorSymbolShape: Shape {
    func path(in rect: CGRect) -> Path {
        let inset = rect.width * 0.18
        var path = Path()
        path.move(to: CGPoint(x: rect.minX + inset, y: rect.minY))
        path.addLine(to: CGPoint(x: rect.maxX - inset, y: rect.minY))
        path.addLine(to: CGPoint(x: rect.maxX, y: rect.maxY))
        path.addLine(to: CGPoint(x: rect.minX, y: rect.maxY))
        path.closeSubpath()
        return path
    }
}

/// キーボード: 鍵盤の四角 + 下にXスタンド
private struct KeyboardSymbolShape: Shape {
    func path(in rect: CGRect) -> Path {
        let keysHeight = rect.height * 0.6
        let standTop = rect.minY + keysHeight + rect.height * 0.1
        let standInset = rect.width * 0.15

        var path = Path()
        path.addRect(CGRect(x: rect.minX, y: rect.minY, width: rect.width, height: keysHeight))
        path.move(to: CGPoint(x: rect.minX + standInset, y: standTop))
        path.addLine(to: CGPoint(x: rect.maxX - standInset, y: rect.maxY))
        path.move(to: CGPoint(x: rect.maxX - standInset, y: standTop))
        path.addLine(to: CGPoint(x: rect.minX + standInset, y: rect.maxY))
        return path
    }
}

/// ドラムの太鼓: バスドラ・スネア・タム2つ・フロアタム(上がドラマー側、下が客席側)
private struct DrumKitShape: Shape {
    func path(in rect: CGRect) -> Path {
        let unit = min(rect.width, rect.height)
        var path = Path()
        func drum(_ x: CGFloat, _ y: CGFloat, _ radius: CGFloat) {
            let r = unit * radius
            let center = CGPoint(x: rect.minX + rect.width * x, y: rect.minY + rect.height * y)
            path.addEllipse(in: CGRect(x: center.x - r, y: center.y - r, width: r * 2, height: r * 2))
        }
        drum(0.5, 0.68, 0.22)  // バスドラ(客席側を向く)
        drum(0.38, 0.36, 0.1)  // タム
        drum(0.62, 0.36, 0.1)  // タム
        drum(0.72, 0.18, 0.12) // スネア(ドラマーの左手側 = 客席から見て右)
        drum(0.26, 0.2, 0.14)  // フロアタム
        return path
    }
}

/// ドラムのシンバル(点線で描く)
private struct DrumCymbalShape: Shape {
    func path(in rect: CGRect) -> Path {
        let unit = min(rect.width, rect.height)
        var path = Path()
        func cymbal(_ x: CGFloat, _ y: CGFloat, _ radius: CGFloat) {
            let r = unit * radius
            let center = CGPoint(x: rect.minX + rect.width * x, y: rect.minY + rect.height * y)
            path.addEllipse(in: CGRect(x: center.x - r, y: center.y - r, width: r * 2, height: r * 2))
        }
        cymbal(0.1, 0.55, 0.12)
        cymbal(0.9, 0.55, 0.12)
        cymbal(0.92, 0.14, 0.09) // ハイハット
        return path
    }
}

#Preview {
    HStack(spacing: 20) {
        ForEach(StagePlotItemKind.paletteCases) { kind in
            StagePlotSymbol(kind: kind)
                .frame(width: 50, height: 40)
        }
    }
    .padding()
}
