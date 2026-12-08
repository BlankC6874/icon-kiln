import assert from 'node:assert/strict'
import { execFileSync } from 'node:child_process'
import { join } from 'node:path'
import { PNG } from 'pngjs'

const directory = process.argv[2]
if (!directory) throw new Error('Pass the directory containing partial.zip and complete.zip.')
function decode(archive) {
  const file = join(directory, archive)
  const members = execFileSync('/usr/bin/unzip', ['-Z1', file], { encoding: 'utf8' })
    .trim().split('\n').filter(name => !name.endsWith('/'))
  const images = new Map()
  for (const name of members) {
    const png = PNG.sync.read(execFileSync('/usr/bin/unzip', ['-p', file, name]))
    assert.equal(png.width, 256)
    assert.equal(png.height, 256)
    assert.equal(png.data[3], 0)
    images.set(name, png.data)
  }
  return images
}
const partial = decode('partial.zip')
const complete = decode('complete.zip')
assert.deepEqual([...partial.keys()].sort(), ['Icons/logo-2.png', 'Icons/logo.png'])
assert.deepEqual([...complete.keys()].sort(), [...partial.keys(), 'Icons/repair.png'].sort())
for (const [name, pixels] of partial) assert.ok(pixels.equals(complete.get(name)), name)
console.log('2 original outputs preserved pixel for pixel; 1 repaired input added. All 256 × 256.')
