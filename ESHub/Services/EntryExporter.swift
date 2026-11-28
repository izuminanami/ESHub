//
//  EntryExporter.swift
//  ESHub
//

import Foundation

/// 参加バンドリストから共有用テキストを作る
enum EntryExporter {
    /// `HH:mm〜HH:mm  バンド名` 形式のタイムテーブル
    static func timeTable(entries: [LiveEntry], startTime: Date, breakMinutes: Int) -> String {
        var currentTime = startTime

        return entries.map { entry in
            let endTime = currentTime.addingTimeInterval(TimeInterval(entry.totalDurationSeconds))
            let line = "\(DateTextFormatter.time.string(from: currentTime))〜\(DateTextFormatter.time.string(from: endTime))  \(entry.bandName)"
            currentTime = endTime.addingTimeInterval(TimeInterval(breakMinutes * 60)) // 転換時間を加えて次の開始時間にする
            return line
        }
        .joined(separator: "\n")
    }

    static func soundRequests(entries: [LiveEntry]) -> String {
        requests(entries: entries, request: \.sound)
    }

    static func lightingRequests(entries: [LiveEntry]) -> String {
        requests(entries: entries, request: \.lighting)
    }

    /// バンドごとに「曲名」要望 を並べる
    private static func requests(entries: [LiveEntry], request: KeyPath<SongEntry, String>) -> String {
        entries.map { entry in
            let songs = entry.titledSongs
                .map { "「\($0.title)」\($0[keyPath: request])" }
                .joined(separator: "\n")

            return "- \(entry.bandName) \(entry.totalDurationText)\n\(songs)"
        }
        .joined(separator: "\n\n")
    }
}
