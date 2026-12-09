import assert from 'node:assert/strict'
import { readFileSync } from 'node:fs'
import { PNG } from 'pngjs'

// Open Tests/fixtures/alpha-bands-v1.iconkiln in the packaged app and export at 128 px.
const image = PNG.sync.read(readFileSync(process.argv[2]))
assert.deepEqual([image.width, image.height, image.alpha], [128, 128, true])
const alpha = (x, y) => image.data[4 * (y * image.width + x) + 3]
assert.deepEqual([alpha(64, 8), alpha(8, 64), alpha(64, 64), alpha(100, 64)], [0, 0, 128, 255])
console.log('128 × 128 PNG，Alpha 采样 0 / 0 / 128 / 255。')
