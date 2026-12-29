import assert from 'node:assert/strict'
import { execFileSync } from 'node:child_process'
import { mkdtempSync, readFileSync, readdirSync, rmSync } from 'node:fs'
import { tmpdir } from 'node:os'
import { join } from 'node:path'
import { PNG } from 'pngjs'

// Verify the outputs from the native walkthrough in Docs/BUILDING_EN.md.
const [run] = process.argv.slice(2)
assert.ok(run, 'Pass the directory containing original.png, edited.png, restored.png, edited.zip and edited.icns.')
const decode = path => PNG.sync.read(readFileSync(path))
const original = decode(join(run, 'original.png'))
const edited = decode(join(run, 'edited.png'))
const restored = decode(join(run, 'restored.png'))
for (const png of [original, edited, restored]) assert.deepEqual([png.width, png.height], [256, 256])
assert.ok(!original.data.equals(edited.data), 'Edits must change the exported pixels.')
assert.ok(edited.data.equals(restored.data), 'Reopening the project must preserve every pixel.')

const scratch = mkdtempSync(join(tmpdir(), 'icon-kiln-check-'))
try {
  const converted = join(scratch, 'converted.iconset')
  execFileSync('/usr/bin/iconutil', ['-c', 'iconset', join(run, 'edited.icns'), '-o', converted])
  const zip = join(run, 'edited.zip')
  const members = execFileSync('/usr/bin/unzip', ['-Z1', zip], { encoding: 'utf8' }).trim().split('\n')
  const names = []
  for (const base of [16, 32, 128, 256, 512]) {
    for (const scale of [1, 2]) {
      const name = 'icon_' + base + 'x' + base + (scale === 2 ? '@2x' : '') + '.png'
      names.push(name)
      const viaZip = PNG.sync.read(execFileSync('/usr/bin/unzip', ['-p', zip, 'Icon.iconset/' + name], { maxBuffer: 8 << 20 }))
      const viaICNS = decode(join(converted, name))
      const size = base * scale
      for (const png of [viaZip, viaICNS]) {
        assert.deepEqual([png.width, png.height, png.alpha], [size, size, true], name)
        assert.equal(png.data[3], 0, name + ' transparent folder corner')
        assert.equal(png.data[4 * ((size / 2) * size + size / 2) + 3], 255, name + ' opaque center')
        if (size === 256) assert.ok(png.data.equals(edited.data), name + ' must match the edited PNG')
      }
      assert.ok(viaZip.data.equals(viaICNS.data), name + ' differs across formats')
    }
  }
  assert.deepEqual(readdirSync(converted).sort(), names.sort())
  assert.deepEqual(members.filter(n => n !== 'Icon.iconset/').sort(), names.map(n => 'Icon.iconset/' + n))
  console.log('Edits changed the PNG. Restored RGBA is identical. All ten ICNS and ZIP members match in name, size and pixels.')
} finally {
  rmSync(scratch, { recursive: true, force: true })
}
