import { test } from 'node:test'
import assert from 'node:assert/strict'
import { computeStars, numberChoices, numberWord, rubricFromStars, shuffle } from '../lib/game/scoring.ts'

test('bintang: 3 jika hampir tanpa kesalahan dan tanpa bantuan', () => {
  assert.equal(computeStars({ mistakes: 0, hints: 0 }), 3)
  assert.equal(computeStars({ mistakes: 1, hints: 0 }), 3)
})

test('bintang: 2 untuk bantuan sebagian, 1 untuk bantuan penuh', () => {
  assert.equal(computeStars({ mistakes: 2, hints: 0 }), 2)
  assert.equal(computeStars({ mistakes: 4, hints: 1 }), 2)
  assert.equal(computeStars({ mistakes: 5, hints: 1 }), 1)
  assert.equal(computeStars({ mistakes: 0, hints: 2 }), 1)
})

test('skor rubrik mengikuti skala Lembar Observasi', () => {
  assert.equal(rubricFromStars(0), 0)
  assert.equal(rubricFromStars(undefined), 0)
  assert.equal(rubricFromStars(1), 1)
  assert.equal(rubricFromStars(2), 2)
  assert.equal(rubricFromStars(3), 3)
})

test('pilihan angka memuat jawaban, unik, terurut, dalam rentang', () => {
  for (let i = 0; i < 200; i++) {
    const answer = Math.floor(Math.random() * 16)
    const choices = numberChoices(answer, 3, { min: 0, max: 15 })
    assert.equal(choices.length, 3)
    assert.ok(choices.includes(answer))
    assert.equal(new Set(choices).size, 3)
    assert.deepEqual(choices, [...choices].sort((a, b) => a - b))
    assert.ok(choices.every((c) => c >= 0 && c <= 15))
  }
})

test('shuffle tidak mengubah array asli dan mempertahankan isi', () => {
  const input = [1, 2, 3, 4, 5]
  const out = shuffle(input)
  assert.deepEqual(input, [1, 2, 3, 4, 5])
  assert.deepEqual([...out].sort(), [1, 2, 3, 4, 5])
})

test('ucapan bilangan Bahasa Indonesia', () => {
  assert.equal(numberWord(1), 'satu')
  assert.equal(numberWord(10), 'sepuluh')
  assert.equal(numberWord(11), 'sebelas')
  assert.equal(numberWord(12), 'dua belas')
  assert.equal(numberWord(15), 'lima belas')
  assert.equal(numberWord(20), 'dua puluh')
  assert.equal(numberWord(24), 'dua puluh empat')
})
