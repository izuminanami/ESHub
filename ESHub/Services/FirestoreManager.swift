//
//  FirestoreManager.swift
//  ESHub
//
//  Created by 泉七海 on 2025/04/24.
//

import Foundation
import FirebaseFirestore

enum FirestoreManagerError: LocalizedError {
    case duplicateLiveName

    var errorDescription: String? {
        switch self {
        case .duplicateLiveName:
            return "入力されたライブ名は既に存在しています"
        }
    }
}

final class FirestoreManager {
    static let shared = FirestoreManager()

    private enum CollectionName {
        static let lives = "lives"
        static let entries = "entries"
    }

    private let database = Firestore.firestore()

    private var livesCollection: CollectionReference {
        database.collection(CollectionName.lives)
    }

    private init() {}

    // MARK: - Lives

    func createLive(name: String) async throws -> LiveEvent {
        let trimmedName = name.trimmed

        guard try await fetchLive(named: trimmedName) == nil else {
            throw FirestoreManagerError.duplicateLiveName
        }

        let document = livesCollection.document()
        let live = LiveEvent(
            id: document.documentID,
            name: trimmedName,
            createdAt: Date()
        )

        try await document.setData([
            "name": live.name,
            "normalizedName": live.normalizedName,
            "adminToken": live.adminToken,
            "createdAt": FieldValue.serverTimestamp()
        ])

        return live
    }

    /// ディープリンクの種類に応じてライブを取得する
    func fetchLive(for destination: DeepLinkDestination) async throws -> LiveEvent? {
        switch destination {
        case .entry(let liveID):
            return try await fetchLive(id: liveID)
        case .manage(let adminToken):
            return try await fetchLive(adminToken: adminToken)
        }
    }

    func fetchLive(named name: String) async throws -> LiveEvent? {
        let normalizedName = LiveEvent.normalize(name)
        guard !normalizedName.isEmpty else {
            return nil
        }

        return try await fetchFirstLive(where: "normalizedName", isEqualTo: normalizedName)
    }

    func fetchLive(id: String) async throws -> LiveEvent? {
        let trimmedID = id.trimmed
        guard !trimmedID.isEmpty else {
            return nil
        }

        let document = try await livesCollection.document(trimmedID).getDocument()
        guard document.exists else {
            return nil
        }

        return LiveEvent(document: document)
    }

    func fetchLive(adminToken: String) async throws -> LiveEvent? {
        let trimmedToken = adminToken.trimmed
        guard !trimmedToken.isEmpty else {
            return nil
        }

        return try await fetchFirstLive(where: "adminToken", isEqualTo: trimmedToken)
    }

    private func fetchFirstLive(where field: String, isEqualTo value: String) async throws -> LiveEvent? {
        let snapshot = try await livesCollection
            .whereField(field, isEqualTo: value)
            .limit(to: 1)
            .getDocuments()

        return snapshot.documents.compactMap(LiveEvent.init(document:)).first
    }

    // MARK: - Entries

    func fetchEntries(for live: LiveEvent) async throws -> [LiveEntry] {
        let snapshot = try await entriesCollection(for: live.id)
            .order(by: "createdAt")
            .getDocuments()

        return snapshot.documents.compactMap(LiveEntry.init(document:))
    }

    @discardableResult
    func submitEntry(to live: LiveEvent, draft: LiveEntryDraft) async throws -> LiveEntry {
        let document = try await entriesCollection(for: live.id).addDocument(data: draft.firestoreData)
        return LiveEntry(id: document.documentID, draft: draft)
    }

    private func entriesCollection(for liveID: String) -> CollectionReference {
        livesCollection
            .document(liveID)
            .collection(CollectionName.entries)
    }
}
