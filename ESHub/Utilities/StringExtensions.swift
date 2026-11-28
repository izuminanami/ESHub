//
//  StringExtensions.swift
//  ESHub
//

import Foundation

extension String {
    /// 前後の空白・改行を除いた文字列
    var trimmed: String {
        trimmingCharacters(in: .whitespacesAndNewlines)
    }

    /// 空白・改行のみ、または空の場合に true
    var isBlank: Bool {
        trimmed.isEmpty
    }
}
