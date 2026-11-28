//
//  LiveEvent.swift
//  ESHub
//
//  Created by 泉七海 on 2025/04/24.
//

import Foundation
import FirebaseFirestore

struct LiveEvent: Identifiable, Hashable {
    let id: String
    let name: String
    let normalizedName: String
    let adminToken: String
    let createdAt: Date?

    init(
        id: String,
        name: String,
        normalizedName: String? = nil,
        adminToken: String = LiveEvent.generateAdminToken(),
        createdAt: Date? = nil
    ) {
        self.id = id
        self.name = name
        self.normalizedName = normalizedName ?? Self.normalize(name)
        self.adminToken = adminToken
        self.createdAt = createdAt
    }

    init?(document: DocumentSnapshot) {
        guard
            let data = document.data(),
            let name = data["name"] as? String,
            let normalizedName = data["normalizedName"] as? String
        else {
            return nil
        }

        self.init(
            id: document.documentID,
            name: name,
            normalizedName: normalizedName,
            adminToken: data["adminToken"] as? String ?? "",
            createdAt: (data["createdAt"] as? Timestamp)?.dateValue()
        )
    }

    var entryURL: URL {
        DeepLinkDestination.entry(liveID: id).url
    }

    var manageURL: URL {
        DeepLinkDestination.manage(adminToken: adminToken).url
    }

    /// 出演希望者向けの告知文
    var entryShareMessage: String {
        "「\(name)」のエントリーを開始しました。\nURLから提出してください。\n\(entryURL.absoluteString)\nインストール: \(AppConfiguration.appStoreURL)"
    }

    /// 主催者向けの管理URL共有文
    var manageShareMessage: String {
        "「\(name)」の応募管理URLです。\n主催者のみで共有してください。\n\(manageURL.absoluteString)"
    }

    /// ライブ名の重複判定用に表記ゆれ(大文字小文字・全角半角など)を吸収する
    static func normalize(_ value: String) -> String {
        value
            .trimmed
            .folding(options: [.caseInsensitive, .diacriticInsensitive, .widthInsensitive], locale: .current)
            .lowercased()
    }

    static func generateAdminToken() -> String {
        UUID().uuidString.replacingOccurrences(of: "-", with: "").lowercased()
    }
}
