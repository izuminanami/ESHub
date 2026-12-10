# Firestore セキュリティ改善計画

対象プロジェクト: `eshub-d6e29`
現状（2026-04-20 公開のルール）: `lives` と `lives/{id}/entries` が `allow read, write: if true`。

## 1. アプリのアクセスパターン

公開済み v3.0.x と main は同じアクセスをしている（`FirestoreManager.swift`）。

| 操作 | Firestore 上の操作 | 使う人 |
| --- | --- | --- |
| ライブ名の重複チェック | `lives` を `normalizedName ==` で検索、`limit(1)` | 主催者（作成時） |
| ライブ作成 | `lives/{autoId}` に `set`（`name`, `normalizedName`, `adminToken`, `createdAt`） | 主催者 |
| 応募URLから開く | `lives/{id}` を `get` | 出演者 |
| 管理URLから開く | `lives` を `adminToken ==` で検索、`limit(1)` | 主催者 |
| エントリー提出 | `lives/{id}/entries` に `add` | 出演者 |
| エントリー一覧 | `lives/{id}/entries` を `createdAt` 順で取得 | 主催者 |

update と delete はどのバージョンも使っていない。

## 2. ルールだけで防げること／防げないこと

### ルールだけで防げる（段階1、このPR）

- ライブとエントリーの書き換え・削除（改ざん、全消し）
- 想定外のフィールドや巨大データの書き込み（スキーマと長さを検証）
- 存在しないライブへのエントリー投稿
- `lives` の一括取得（`limit` なし、または `limit > 1` の検索を拒否）
- `lives` 以外のコレクションへの書き込み

### ルールだけでは防げない（アプリの変更が必要）

1. **管理URLの漏えい（最重要）**: `adminToken` が `lives` ドキュメント本体にあるため、
   - 応募URL（出演者全員が持つ）からライブIDを知れば、`get` で `adminToken` まで読める
   - ライブ名を知っていれば、`normalizedName` 検索で `adminToken` を読める
   
   ルールはフィールド単位で読み取りを隠せず、v3.0.x が検索を使う限り `list` も閉じられない。
2. **エントリーの閲覧**: ライブIDを知っていれば誰でも全エントリー（メンバー名など）を読める。主催者かどうかをルールで判定するには認証が必要。
3. **少しずつの全件取得**: `limit(1)` とカーソルを繰り返せば、時間をかけて全ライブを列挙できる。

## 3. 段階的な移行案

既存ユーザーのアプリを壊さないため、「ルールを締める」のは対応アプリが行き渡った後にする。

### 段階1: 互換ルールの適用（このPR、アプリ変更なし）

- `firestore.rules` をデプロイする。v3.0.x と main（セット図の `stagePlot` を含む）の操作はすべて通ることをエミュレータで確認済み。
- 効果: 改ざん・削除・ゴミデータ投入・一括取得を止める。

### 段階2: `adminToken` の分離（アプリ v3.1）

- 管理URLの照合用に `adminTokens/{adminToken}` = `{ liveId }` を作る。ルールは `get` のみ許可（`list` 禁止）。トークンを知らなければ読めない。
- 名前重複チェック用に `liveNames/{normalizedName の SHA-256}` を作る。`get` と `create` のみ許可。作成は `lives` と同じバッチで行い、ルールで `existsAfter` を使って整合を確認する。
- v3.1 は `lives` ドキュメントに `adminToken` を書かない。検索（`list`）も使わない。
- 既存ライブ分の `adminTokens` / `liveNames` は管理者権限のスクリプトで一括作成する（実行は泉さんの確認後）。
- 管理URLの読み込みは「`adminTokens` を引く → なければ旧方式の検索」とし、移行期間は両方に対応する。
- 注意: v3.1 で作ったライブの管理URLは、v3.0.x では開けない（共同主催者にはアップデートを案内する）。

### 段階3: 旧方式の停止（v3.1 が十分に行き渡った後）

- ルールで `lives` の `list` を禁止する。
- 既存の `lives` ドキュメントから `adminToken` フィールドを削除するスクリプトを実行する。
- この時点で v3.0.x は「ライブ作成」と「管理URLから開く」ができなくなる（応募の提出は使える）。

### 段階4: エントリー閲覧を主催者に限定（匿名認証）

- Firebase Authentication の匿名認証を有効化し、アプリに `FirebaseAuth` を追加する。
- 管理URLを開いたときに `lives/{liveId}/admins/{uid}` = `{ adminToken }` を作成する。ルールで `adminTokens/{adminToken}.liveId == liveId` を検証する（トークンを持つ人だけが主催者になれる）。
- `entries` の読み取りを `exists(lives/{liveId}/admins/{request.auth.uid})` に限定する。
- あわせて App Check（App Attest）を入れると、アプリ以外からのスクリプトアクセスも抑えられる。

## 4. デプロイとテスト

```bash
# ルールのテスト（Firestore エミュレータ、Java が必要）
cd tests/firestore-rules && npm install && npm test

# 本番反映（泉さんの確認後に実行）
npx firebase-tools deploy --only firestore:rules --project eshub-d6e29
```
