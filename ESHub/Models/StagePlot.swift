//
//  StagePlot.swift
//  ESHub
//

import Foundation

/// セット図に置ける機材の種類
enum StagePlotItemKind: String, CaseIterable, Identifiable {
    case vocalMic
    case chorusMic // 旧データ互換。表示はマイクと同じ
    case guitarAmp
    case bassAmp
    case drums
    case keyboard
    case monitor
    case di
    case power
    case other

    var id: String { rawValue }

    /// 編集画面で追加できる機材
    static let paletteCases: [StagePlotItemKind] = [
        .vocalMic, .guitarAmp, .bassAmp, .drums, .keyboard, .monitor, .di, .power, .other
    ]

    /// パレットや初期ラベルに使う名前
    var displayName: String {
        switch self {
        case .vocalMic, .chorusMic: return "マイク"
        case .guitarAmp: return "Gtアンプ"
        case .bassAmp: return "Baアンプ"
        case .drums: return "ドラム"
        case .keyboard: return "キーボード"
        case .monitor: return "返し"
        case .di: return "DI"
        case .power: return "電源"
        case .other: return "その他"
        }
    }

    /// 追加時のラベル。記号だけで伝わるものは空にする
    var defaultLabel: String {
        switch self {
        case .monitor, .di, .power: return ""
        case .vocalMic, .chorusMic: return "Vo"
        case .drums: return "Dr"
        default: return displayName
        }
    }

    /// ラベルを記号の下に出すか(小さい記号)、記号の中に書くか
    var showsLabelBelow: Bool {
        switch self {
        case .vocalMic, .chorusMic, .monitor, .drums: return true
        default: return false
        }
    }

    /// ステージの(幅, 高さ)に対する記号の大きさの割合
    var relativeSize: CGSize {
        switch self {
        case .drums: return CGSize(width: 0.2, height: 0.3)
        case .keyboard: return CGSize(width: 0.18, height: 0.12)
        case .guitarAmp, .bassAmp: return CGSize(width: 0.12, height: 0.12)
        case .monitor: return CGSize(width: 0.09, height: 0.07)
        case .vocalMic, .chorusMic: return CGSize(width: 0.05, height: 0.08)
        case .di, .power: return CGSize(width: 0.05, height: 0.07)
        case .other: return CGSize(width: 0.1, height: 0.1)
        }
    }
}

/// セット図上の機材1つ。座標はステージ左上を(0,0)、右下を(1,1)とした中心位置。
struct StagePlotItem: Identifiable, Hashable {
    let id: UUID
    var kind: StagePlotItemKind
    var label: String
    var x: Double
    var y: Double

    init(id: UUID = UUID(), kind: StagePlotItemKind, label: String? = nil, x: Double, y: Double) {
        self.id = id
        self.kind = kind
        self.label = label ?? kind.defaultLabel
        self.x = Self.clamp(x)
        self.y = Self.clamp(y)
    }

    init?(data: [String: Any]) {
        guard
            let kindValue = data["kind"] as? String,
            let kind = StagePlotItemKind(rawValue: kindValue)
        else {
            return nil
        }

        self.init(
            kind: kind,
            label: data["label"] as? String ?? kind.defaultLabel,
            x: (data["x"] as? NSNumber)?.doubleValue ?? 0.5,
            y: (data["y"] as? NSNumber)?.doubleValue ?? 0.5
        )
    }

    var firestoreData: [String: Any] {
        [
            "kind": kind.rawValue,
            "label": label.trimmed,
            "x": x,
            "y": y
        ]
    }

    static func clamp(_ value: Double) -> Double {
        min(max(value, 0), 1)
    }
}

/// バンドのセット図(ステージ上の機材配置)
struct StagePlot: Hashable {
    /// ステージの横:縦の比率
    static let aspectRatio: CGFloat = 16 / 10

    var items: [StagePlotItem]

    init(items: [StagePlotItem] = []) {
        self.items = items
    }

    init?(data: [[String: Any]]?) {
        guard let data, !data.isEmpty else {
            return nil
        }
        self.init(items: data.compactMap(StagePlotItem.init(data:)))
    }

    var isEmpty: Bool {
        items.isEmpty
    }

    var firestoreData: [[String: Any]] {
        items.map(\.firestoreData)
    }

    /// 一般的な5人編成の配置(上がステージ奥、下が客席側)。アンプはライブハウスに多い機種を仮で入れておく
    static let standard = StagePlot(items: [
        StagePlotItem(kind: .drums, label: "Dr", x: 0.5, y: 0.24),
        StagePlotItem(kind: .guitarAmp, label: "JC-120", x: 0.17, y: 0.13),
        StagePlotItem(kind: .guitarAmp, label: "Marshall", x: 0.31, y: 0.13),
        StagePlotItem(kind: .bassAmp, label: "Ampeg", x: 0.75, y: 0.13),
        StagePlotItem(kind: .keyboard, label: "Key", x: 0.84, y: 0.45),
        StagePlotItem(kind: .vocalMic, label: "Gt1", x: 0.22, y: 0.6),
        StagePlotItem(kind: .vocalMic, label: "Vo", x: 0.5, y: 0.66),
        StagePlotItem(kind: .vocalMic, label: "Ba", x: 0.75, y: 0.6),
        StagePlotItem(kind: .monitor, x: 0.22, y: 0.86),
        StagePlotItem(kind: .monitor, x: 0.5, y: 0.88),
        StagePlotItem(kind: .monitor, x: 0.75, y: 0.86)
    ])
}
