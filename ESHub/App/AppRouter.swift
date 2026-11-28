//
//  AppRouter.swift
//  ESHub
//
//  Created by 泉七海 on 2026/04/18.
//

import Foundation

/// `eshub://entry/<liveID>` と `eshub://manage/<adminToken>` を表すディープリンク
enum DeepLinkDestination: Hashable {
    case entry(liveID: String)
    case manage(adminToken: String)

    private static let scheme = "eshub"

    init?(url: URL) {
        guard url.scheme?.lowercased() == Self.scheme else {
            return nil
        }

        let value = url.pathComponents.dropFirst().first?.trimmed ?? ""
        guard !value.isEmpty else {
            return nil
        }

        switch url.host?.lowercased() {
        case "entry":
            self = .entry(liveID: value)
        case "manage":
            self = .manage(adminToken: value)
        default:
            return nil
        }
    }

    /// ユーザーが入力したURL文字列から生成する
    init?(string: String) {
        guard let url = URL(string: string.trimmed) else {
            return nil
        }
        self.init(url: url)
    }

    var url: URL {
        switch self {
        case .entry(let liveID):
            return URL(string: "\(Self.scheme)://entry/\(liveID)")!
        case .manage(let adminToken):
            return URL(string: "\(Self.scheme)://manage/\(adminToken)")!
        }
    }
}

@MainActor
final class AppRouter: ObservableObject {
    @Published var entryLive: LiveEvent?
    @Published var manageLive: LiveEvent?
    @Published var alertMessage: String?

    func open(url: URL) async {
        guard let deepLink = DeepLinkDestination(url: url) else {
            alertMessage = "URLの形式が正しくありません"
            return
        }

        do {
            guard let live = try await FirestoreManager.shared.fetchLive(for: deepLink) else {
                alertMessage = "指定されたライブが見つかりません"
                return
            }

            switch deepLink {
            case .entry:
                manageLive = nil
                entryLive = live
            case .manage:
                entryLive = nil
                manageLive = live
            }
        } catch {
            alertMessage = "URLの読み込みに失敗しました: \(error.localizedDescription)"
        }
    }
}
