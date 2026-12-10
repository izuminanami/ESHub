//
//  LiveEntry.swift
//  ESHub
//
//  Created by 泉七海 on 2025/04/24.
//

import Foundation
import FirebaseFirestore

/// 提出フォームの入力内容
struct LiveEntryDraft: Hashable {
    var bandName: String
    var members: [BandMember]
    var songs: [SongEntry]
    var seEnabled: Bool
    var otherRequest: String
    var stagePlot: StagePlot?

    var validSongs: [SongEntry] {
        songs.filter(\.hasTitle)
    }

    var totalDurationSeconds: Int {
        validSongs.reduce(0) { $0 + $1.durationInSeconds }
    }

    var firestoreData: [String: Any] {
        var data: [String: Any] = [
            "bandName": bandName.trimmed,
            "members": members.map(\.firestoreData),
            "songs": validSongs.enumerated().map { index, song in
                song.firestoreData(displayOrder: index)
            },
            "seEnabled": seEnabled,
            "otherRequest": otherRequest.trimmed,
            "totalDurationSeconds": totalDurationSeconds,
            "createdAt": FieldValue.serverTimestamp()
        ]
        if let stagePlot, !stagePlot.isEmpty {
            data["stagePlot"] = stagePlot.firestoreData
        }
        return data
    }
}

/// 提出済みのエントリー
struct LiveEntry: Identifiable, Hashable {
    let id: String
    let bandName: String
    let members: [BandMember]
    let songs: [SongEntry]
    let seEnabled: Bool
    let otherRequest: String
    let totalDurationSeconds: Int
    let stagePlot: StagePlot?
    let createdAt: Date?

    init(
        id: String,
        bandName: String,
        members: [BandMember],
        songs: [SongEntry],
        seEnabled: Bool,
        otherRequest: String,
        totalDurationSeconds: Int,
        stagePlot: StagePlot? = nil,
        createdAt: Date?
    ) {
        self.id = id
        self.bandName = bandName
        self.members = members
        self.songs = songs
        self.seEnabled = seEnabled
        self.otherRequest = otherRequest
        self.totalDurationSeconds = totalDurationSeconds
        self.stagePlot = stagePlot
        self.createdAt = createdAt
    }

    init(id: String, draft: LiveEntryDraft, createdAt: Date? = Date()) {
        self.init(
            id: id,
            bandName: draft.bandName.trimmed,
            members: draft.members,
            songs: draft.validSongs,
            seEnabled: draft.seEnabled,
            otherRequest: draft.otherRequest.trimmed,
            totalDurationSeconds: draft.totalDurationSeconds,
            stagePlot: draft.stagePlot?.isEmpty == false ? draft.stagePlot : nil,
            createdAt: createdAt
        )
    }

    init?(document: DocumentSnapshot) {
        guard
            let data = document.data(),
            let bandName = data["bandName"] as? String
        else {
            return nil
        }

        let songData = data["songs"] as? [[String: Any]] ?? []
        let songs = songData
            .sorted { ($0["displayOrder"] as? Int ?? 0) < ($1["displayOrder"] as? Int ?? 0) }
            .compactMap(SongEntry.init(data:))

        let memberData = data["members"] as? [[String: Any]] ?? []
        let members = memberData.compactMap(BandMember.init(data:))

        self.init(
            id: document.documentID,
            bandName: bandName,
            members: members,
            songs: songs,
            seEnabled: data["seEnabled"] as? Bool ?? false,
            otherRequest: data["otherRequest"] as? String ?? "",
            totalDurationSeconds: data["totalDurationSeconds"] as? Int ?? songs.reduce(0) { $0 + $1.durationInSeconds },
            stagePlot: StagePlot(data: data["stagePlot"] as? [[String: Any]]),
            createdAt: (data["createdAt"] as? Timestamp)?.dateValue()
        )
    }

    var titledSongs: [SongEntry] {
        songs.filter(\.hasTitle)
    }

    var namedMembers: [BandMember] {
        members.filter(\.hasName)
    }

    var totalDurationText: String {
        DurationTextFormatter.string(from: totalDurationSeconds)
    }

    var createdAtText: String {
        guard let createdAt else {
            return ""
        }

        return DateTextFormatter.submission.string(from: createdAt)
    }
}
