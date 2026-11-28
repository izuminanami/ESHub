//
//  SongEntry.swift
//  ESHub
//
//  Created by 泉七海 on 2025/04/24.
//

import Foundation

struct SongEntry: Identifiable, Hashable {
    let id: UUID
    var title: String
    var minute: Int
    var second: Int
    var sound: String
    var lighting: String

    init(
        id: UUID = UUID(),
        title: String = "",
        minute: Int = 0,
        second: Int = 0,
        sound: String = "",
        lighting: String = ""
    ) {
        self.id = id
        self.title = title
        self.minute = minute
        self.second = second
        self.sound = sound
        self.lighting = lighting
    }

    init?(data: [String: Any]) {
        guard let title = data["title"] as? String else {
            return nil
        }

        let durationSeconds = data["durationSeconds"] as? Int ?? 0

        self.init(
            title: title,
            minute: durationSeconds / 60,
            second: durationSeconds % 60,
            sound: data["soundRequest"] as? String ?? "",
            lighting: data["lightingRequest"] as? String ?? ""
        )
    }

    /// 提出フォームの空欄行
    static func emptyRows(count: Int) -> [SongEntry] {
        (0..<count).map { _ in SongEntry() }
    }

    var durationInSeconds: Int {
        (minute * 60) + second
    }

    var formattedDuration: String {
        String(format: "%d:%02d", minute, second)
    }

    var hasTitle: Bool {
        !title.isBlank
    }

    func firestoreData(displayOrder: Int) -> [String: Any] {
        [
            "title": title.trimmed,
            "durationSeconds": durationInSeconds,
            "soundRequest": sound.trimmed,
            "lightingRequest": lighting.trimmed,
            "displayOrder": displayOrder
        ]
    }
}
