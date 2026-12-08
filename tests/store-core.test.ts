import { test } from 'node:test'
import assert from 'node:assert/strict'
import {
  GUEST_KEY, addHistory, completedCount, createInitialState, formatHistoryTime, getActiveProfile, login, logout,
  markTocPages, migrateLegacy, recordLevelComplete, recordLevelStart, resetActiveProfile, sanitizeState,
} from '../lib/store-core.ts'

const NOW = new Date(2026, 11, 8, 14, 30).getTime()
const result = { stars: 3, mistakes: 0, hints: 0, durationMs: 42_000 }

test('progres tamu pindah ke profil baru saat login pertama', () => {
  let s = createInitialState()
  s = recordLevelStart(s, 'u1-l1', NOW)
  s = recordLevelComplete(s, 'u1-l1', result, 'U1L1', NOW)
  s = login(s, '  Budi  ', NOW)
  assert.equal(s.activeProfile, 'budi')
  assert.equal(getActiveProfile(s).name, 'Budi')
  assert.equal(getActiveProfile(s).levels['u1-l1']?.completions, 1)
  assert.equal(Object.keys(s.profiles[GUEST_KEY].levels).length, 0)
})

test('keluar akun tidak menghapus data; masuk lagi memulihkannya', () => {
  let s = login(createInitialState(), 'Sari', NOW)
  s = recordLevelComplete(s, 'u2-l3', { ...result, stars: 2 }, 'U2L3', NOW)
  s = logout(s)
  assert.equal(s.activeProfile, null)
  s = login(s, 'sari', NOW)
  assert.equal(getActiveProfile(s).levels['u2-l3']?.bestStars, 2)
})

test('profil berbeda tidak saling menimpa', () => {
  let s = login(createInitialState(), 'Ani', NOW)
  s = recordLevelComplete(s, 'u1-l2', result, 'x', NOW)
  s = login(s, 'Dodi', NOW)
  assert.equal(getActiveProfile(s).levels['u1-l2'], undefined)
})

test('catatan level: bintang terbaik, waktu terbaik, akumulasi kesalahan', () => {
  let s = createInitialState()
  s = recordLevelStart(s, 'u3-l1', NOW)
  s = recordLevelComplete(s, 'u3-l1', { stars: 1, mistakes: 6, hints: 2, durationMs: 90_000 }, 'a', NOW)
  s = recordLevelStart(s, 'u3-l1', NOW + 1)
  s = recordLevelComplete(s, 'u3-l1', { stars: 3, mistakes: 1, hints: 0, durationMs: 60_000 }, 'b', NOW + 2)
  const r = getActiveProfile(s).levels['u3-l1']!
  assert.equal(r.attempts, 2)
  assert.equal(r.completions, 2)
  assert.equal(r.bestStars, 3)
  assert.equal(r.lastStars, 3)
  assert.equal(r.totalMistakes, 7)
  assert.equal(r.bestTimeMs, 60_000)
  assert.equal(r.firstCompletedAt, NOW)
})

test('jumlah level selesai per unit tidak pernah melebihi jumlah level', () => {
  let s = createInitialState()
  for (let i = 0; i < 5; i++) s = recordLevelComplete(s, 'u2-l1', result, 'x', NOW)
  const p = getActiveProfile(s)
  assert.equal(completedCount(p, ['u2-l1', 'u2-l2', 'u2-l3']), 1)
})

test('halaman daftar isi digabung tanpa duplikat', () => {
  let s = markTocPages(createInitialState(), [7, 8, 9])
  s = markTocPages(s, [8, 9, 10])
  assert.deepEqual(getActiveProfile(s).tocPages, [7, 8, 9, 10])
})

test('reset hanya menghapus profil aktif', () => {
  let s = login(createInitialState(), 'A', NOW)
  s = addHistory(s, 'main', NOW)
  s = login(s, 'B', NOW)
  s = addHistory(s, 'main', NOW)
  s = resetActiveProfile(s, NOW)
  assert.equal(getActiveProfile(s).history.length, 0)
  assert.equal(s.profiles.a.history.length, 1)
})

test('migrasi data versi lama', () => {
  const legacy: Record<string, string> = {
    nusar_user: 'Rina',
    nusar_progress: JSON.stringify([{ id: String(NOW), moduleName: 'My Modules', timestamp: '8/12/2026, 14.30' }]),
    nusar_toc_progress: JSON.stringify([7, 8]),
    nusar_stage2_progress: '4',
  }
  const s = migrateLegacy((k) => legacy[k] ?? null, NOW)!
  assert.equal(s.activeProfile, 'rina')
  const p = getActiveProfile(s)
  assert.equal(p.history[0].label, 'My Modules')
  assert.equal(p.history[0].at, NOW)
  assert.deepEqual(p.tocPages, [7, 8])
  // Data stage lama ("4") dibatasi menjadi 3 level, dicatat sebagai dicoba (bukan selesai).
  assert.equal(p.levels['u2-l3']?.attempts, 1)
  assert.equal(p.levels['u2-l3']?.completions, 0)
  assert.equal(migrateLegacy(() => null, NOW), null)
})

test('sanitizeState menolak data rusak dan mempertahankan data valid', () => {
  assert.deepEqual(sanitizeState('rusak'), createInitialState())
  const valid = login(createInitialState(), 'Tono', NOW)
  const round = sanitizeState(JSON.parse(JSON.stringify(valid)))
  assert.equal(round.activeProfile, 'tono')
  const bad = sanitizeState({ version: 2, activeProfile: 'hilang', profiles: {}, settings: { voice: 'ya' } })
  assert.equal(bad.activeProfile, null)
  assert.equal(bad.settings.voice, true)
})

test('label waktu riwayat relatif terhadap hari ini', () => {
  assert.match(formatHistoryTime({ at: NOW - 60_000 }, NOW), /^Hari ini, pukul /)
  assert.match(formatHistoryTime({ at: NOW - 86_400_000 }, NOW), /^Kemarin, pukul /)
  assert.match(formatHistoryTime({ at: NOW - 5 * 86_400_000 }, NOW), /2026, pukul/)
  assert.equal(formatHistoryTime({ at: null, legacyTime: 'lama' }, NOW), 'lama')
})
