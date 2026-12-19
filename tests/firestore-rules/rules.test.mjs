// firestore.rules のテスト。アプリ（v3.0.x / main / stage-plot）の実際のアクセスが通り、
// 攻撃的なアクセスが拒否されることを確認する。
// 実行: npm test（Firestore エミュレータが起動する）
import { after, before, beforeEach, test } from 'node:test';
import { readFileSync } from 'node:fs';
import { fileURLToPath } from 'node:url';
import {
  assertFails,
  assertSucceeds,
  initializeTestEnvironment,
} from '@firebase/rules-unit-testing';
import {
  addDoc,
  collection,
  deleteDoc,
  doc,
  getDoc,
  getDocs,
  limit,
  orderBy,
  query,
  serverTimestamp,
  setDoc,
  updateDoc,
  where,
} from 'firebase/firestore';

const rulesPath = fileURLToPath(new URL('../../firestore.rules', import.meta.url));
const ADMIN_TOKEN = '0123456789abcdef0123456789abcdef';
let env;
let db;

before(async () => {
  env = await initializeTestEnvironment({
    projectId: 'demo-eshub',
    firestore: { rules: readFileSync(rulesPath, 'utf8') },
  });
});

after(async () => {
  await env?.cleanup();
});

beforeEach(async () => {
  await env.clearFirestore();
  await env.withSecurityRulesDisabled(async (context) => {
    await setDoc(doc(context.firestore(), 'lives/live1'), {
      name: 'テストライブ',
      normalizedName: 'テストライブ',
      adminToken: ADMIN_TOKEN,
      createdAt: new Date(),
    });
  });
  db = env.unauthenticatedContext().firestore();
});

const liveData = (overrides = {}) => ({
  name: '新しいライブ',
  normalizedName: '新しいライブ',
  adminToken: 'fedcba9876543210fedcba9876543210',
  createdAt: serverTimestamp(),
  ...overrides,
});

const entryData = (overrides = {}) => ({
  bandName: 'バンド',
  members: [{ role: 'Vo.', name: '★山田' }],
  songs: [{ title: '曲', durationSeconds: 240, soundRequest: '', lightingRequest: '', displayOrder: 0 }],
  seEnabled: false,
  otherRequest: '',
  totalDurationSeconds: 240,
  createdAt: serverTimestamp(),
  ...overrides,
});

// --- アプリが行う操作（すべて通ること） ---

test('ライブ作成前の名前重複チェック（normalizedName, limit 1）', async () => {
  await assertSucceeds(getDocs(query(collection(db, 'lives'), where('normalizedName', '==', 'x'), limit(1))));
});

test('管理URLの照合（adminToken, limit 1）', async () => {
  await assertSucceeds(getDocs(query(collection(db, 'lives'), where('adminToken', '==', ADMIN_TOKEN), limit(1))));
});

test('ライブ作成', async () => {
  await assertSucceeds(setDoc(doc(db, 'lives/new1'), liveData()));
});

test('IDでのライブ取得', async () => {
  await assertSucceeds(getDoc(doc(db, 'lives/live1')));
});

test('エントリー提出', async () => {
  await assertSucceeds(addDoc(collection(db, 'lives/live1/entries'), entryData()));
});

test('セット図付きエントリー提出（stagePlot）', async () => {
  const stagePlot = [{ kind: 'vocal', label: 'Vo.', x: 0.5, y: 0.5 }];
  await assertSucceeds(addDoc(collection(db, 'lives/live1/entries'), entryData({ stagePlot })));
});

test('エントリー一覧取得（createdAt 順）', async () => {
  await assertSucceeds(getDocs(query(collection(db, 'lives/live1/entries'), orderBy('createdAt'))));
});

// --- 拒否されるべき操作 ---

test('ライブの一括取得は拒否', async () => {
  await assertFails(getDocs(collection(db, 'lives')));
  await assertFails(getDocs(query(collection(db, 'lives'), limit(100))));
});

test('ライブの書き換え・削除は拒否', async () => {
  await assertFails(updateDoc(doc(db, 'lives/live1'), { name: '乗っ取り' }));
  await assertFails(setDoc(doc(db, 'lives/live1'), liveData()));
  await assertFails(deleteDoc(doc(db, 'lives/live1')));
});

test('不正な形式のライブ作成は拒否', async () => {
  await assertFails(setDoc(doc(db, 'lives/bad1'), liveData({ extra: 'x' })));
  await assertFails(setDoc(doc(db, 'lives/bad2'), liveData({ name: '' })));
  await assertFails(setDoc(doc(db, 'lives/bad3'), liveData({ adminToken: 'short' })));
  await assertFails(setDoc(doc(db, 'lives/bad4'), liveData({ createdAt: new Date(0) })));
});

test('エントリーの書き換え・削除は拒否', async () => {
  let entryRef;
  await env.withSecurityRulesDisabled(async (context) => {
    entryRef = await addDoc(collection(context.firestore(), 'lives/live1/entries'), { bandName: 'x' });
  });
  await assertFails(updateDoc(doc(db, entryRef.path), { bandName: '改ざん' }));
  await assertFails(deleteDoc(doc(db, entryRef.path)));
});

test('存在しないライブへのエントリーは拒否', async () => {
  await assertFails(addDoc(collection(db, 'lives/nope/entries'), entryData()));
});

test('不正な形式のエントリーは拒否', async () => {
  await assertFails(addDoc(collection(db, 'lives/live1/entries'), entryData({ extra: 'x' })));
  await assertFails(addDoc(collection(db, 'lives/live1/entries'), entryData({ seEnabled: 'yes' })));
  await assertFails(addDoc(collection(db, 'lives/live1/entries'), entryData({ otherRequest: 'a'.repeat(5001) })));
});

test('未定義のコレクションは拒否', async () => {
  await assertFails(setDoc(doc(db, 'other/x'), { a: 1 }));
  await assertFails(getDoc(doc(db, 'other/x')));
});
