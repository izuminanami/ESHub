//
//  Formatters.swift
//  ESHub
//

import Foundation

enum DurationTextFormatter {
    /// 秒数を `m:ss`（1時間以上は `h:mm:ss`）に整形する
    static func string(from totalSeconds: Int) -> String {
        let hours = totalSeconds / 3600
        let minutes = (totalSeconds % 3600) / 60
        let seconds = totalSeconds % 60

        if hours > 0 {
            return String(format: "%d:%02d:%02d", hours, minutes, seconds)
        }

        return String(format: "%d:%02d", minutes, seconds)
    }
}

enum DateTextFormatter {
    /// 提出日時表示用 (`yyyy/MM/dd HH:mm`, 日本時間)
    static let submission: DateFormatter = {
        let formatter = DateFormatter()
        formatter.dateFormat = "yyyy/MM/dd HH:mm"
        formatter.timeZone = TimeZone(identifier: "Asia/Tokyo")
        return formatter
    }()

    /// タイムテーブル出力用 (`HH:mm`)
    static let time: DateFormatter = {
        let formatter = DateFormatter()
        formatter.dateFormat = "HH:mm"
        return formatter
    }()
}
