import assert from 'node:assert/strict'
import { readFile } from 'node:fs/promises'
import { join } from 'node:path'
import { PNG } from 'pngjs'

const run = process.argv[2]
for (const sample of ['layered', 'logo', 'photo']) {
  for (const appearance of ['Default', 'Dark', 'Mono']) {
    let previous
    for (const generation of [26, 27]) {
      const path = join(run, sample, 'renders', generation + '-' + appearance + '.png')
      const png = PNG.sync.read(await readFile(path))
      assert.deepEqual([png.width, png.height, png.alpha], [256, 256, true], path)
      const pixel = (x, y) => png.data.subarray(4 * (256 * y + x), 4 * (256 * y + x + 1))
      assert.equal(pixel(0, 0)[3], 0, path + ' mask corner')
      assert.equal(pixel(128, 128)[3], 255, path + ' center')
      if (sample === 'layered' && appearance === 'Default') {
        const front = pixel(146, 144)
        const back = pixel(80, 100)
        assert.ok(front[0] > front[2] && back[0] < back[2], path + ' layer order')
      }
      if (previous) assert.ok(!png.data.equals(previous), path + ' identical generations')
      previous = png.data
    }
  }
}
console.log('18 PNGs decoded; dimensions, alpha, generation differences and layer order verified.')
