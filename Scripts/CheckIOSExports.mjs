import assert from 'node:assert/strict'
import { execFileSync } from 'node:child_process'
import { existsSync, mkdirSync, readFileSync, writeFileSync } from 'node:fs'
import { dirname, join, resolve } from 'node:path'
import { PNG } from 'pngjs'

// Read only the files named by the export contract. Never unpack arbitrary ZIP
// entries (or links) into the synchronized source folder of an Xcode target.
function archive(path, destination) {
  const list = execFileSync('/usr/bin/unzip', ['-Z1', path], { encoding: 'utf8', maxBuffer: 8192 })
  const names = list.trimEnd().split('\n').filter(name => !name.endsWith('/'))
  return {
    read(name) {
      const index = names.indexOf(name)
      assert.notEqual(index, -1, 'Missing ' + name)
      names.splice(index, 1)
      const data = execFileSync('/usr/bin/unzip', ['-p', path, name], { maxBuffer: 8 << 20 })
      if (destination) {
        const file = join(destination, name)
        mkdirSync(dirname(file), { recursive: true })
        writeFileSync(file, data, { flag: 'wx' })
      }
      return data
    },
    finish() { assert.deepEqual(names, [], 'Unexpected or duplicate files in ' + path) },
  }
}

function checkPNG(bytes, name, colorType) {
  const image = PNG.sync.read(bytes)
  assert.deepEqual([image.width, image.height, image.depth], [1024, 1024, 8], name)
  // Checking the file format also rejects a fully opaque RGBA image in the Any slot.
  assert.deepEqual([image.colorType, image.alpha], [colorType, colorType === 6], name)
  let min = 255
  let max = 0
  for (let i = 0; i < image.data.length; i += 4) {
    const alpha = image.data[i + 3]
    min = Math.min(min, alpha)
    max = Math.max(max, alpha)
  }
  console.log(name + ' 1024 × 1024, PNG color type ' + colorType + ', alpha ' + min + '–' + max)
  return image.data
}

function checkExports(input, run) {
  const icon = archive(join(input, 'app-icon.zip'), run && join(run, 'composer/IOSProbe'))
  const manifest = JSON.parse(icon.read('AppIcon.icon/icon.json'))
  assert.equal(manifest['supported-platforms'].squares, 'shared')
  assert.equal(manifest.groups.length, 1)
  const layers = manifest.groups[0].layers
  assert.ok(layers.length >= 1 && layers.length <= 16)
  for (const layer of layers) {
    const file = layer['image-name']
    assert.match(file, /^layer-\d{2}\.(svg|png)$/)
    assert.ok(icon.read('AppIcon.icon/Assets/' + file).length > 0, file)
  }
  icon.finish()

  const catalog = run && join(run, 'catalog/IOSProbe/Assets.xcassets')
  const set = archive(join(input, 'app-icon-set.zip'), catalog)
  const root = 'AppIcon.appiconset/'
  const { images, info } = JSON.parse(set.read(root + 'Contents.json'))
  assert.deepEqual(info, { author: 'xcode', version: 1 })
  assert.equal(images.length, 3)
  let any
  for (const [filename, appearance, colorType] of [
    ['AppIcon.png', null, 2], ['AppIcon-Dark.png', 'dark', 6], ['AppIcon-Tinted.png', 'tinted', 0],
  ]) {
    const entry = images.find(image => image.filename === filename)
    const expected = { filename, platform: 'ios', idiom: 'universal', size: '1024x1024' }
    if (appearance) expected.appearances = [{ appearance: 'luminosity', value: appearance }]
    assert.deepEqual(entry, expected, filename)
    const data = checkPNG(set.read(root + filename), filename, colorType)
    if (!appearance) any = data
  }
  set.finish()
  if (catalog) writeFileSync(join(catalog, 'Contents.json'), JSON.stringify({ info }), { flag: 'wx' })
  const standalone = join(input, 'app-icon.png')
  if (existsSync(standalone)) {
    const pixels = checkPNG(readFileSync(standalone), 'app-icon.png', 2)
    assert.ok(any.equals(pixels), 'Standalone PNG must match Any pixel for pixel')
  }
}

function checkCompiled(run) {
  for (const kind of ['composer', 'catalog']) {
    const read = file => JSON.parse(readFileSync(join(run, kind, file)))
    const info = read('info.json')
    assert.equal(info.DTPlatformName, 'iphoneos')
    assert.deepEqual(info.UIDeviceFamily, [1, 2])
    for (const key of ['CFBundleIcons', 'CFBundleIcons~ipad']) {
      assert.equal(info[key]?.CFBundlePrimaryIcon?.CFBundleIconName, 'AppIcon', kind + ' ' + key)
    }
    const icons = read('assets.json').filter(asset => asset.Name === 'AppIcon')
    for (const appearance of ['UIAppearanceLight', 'UIAppearanceDark', 'ISAppearanceTintable']) {
      const entries = icons.filter(asset => (asset.Appearance ?? 'UIAppearanceLight') === appearance)
      for (const idiom of ['phone', 'pad']) {
        assert.ok(entries.some(asset => asset.AssetType === 'Icon Image' && asset.Idiom === idiom &&
          asset.PixelWidth === 1024 && asset.PixelHeight === 1024), [kind, idiom, appearance].join(' '))
      }
      if (kind === 'composer') {
        assert.ok(entries.some(asset => asset.AssetType === 'IconImageStack'), 'Missing stack ' + appearance)
      }
    }
    console.log(kind + ' verified iPhone and iPad primary icons and all three appearances in Assets.car')
  }
}

const [source, run] = process.argv.slice(2)
assert.ok(source, 'Pass the directory containing app-icon.zip and app-icon-set.zip.')
if (source === '--compiled') checkCompiled(run)
else checkExports(resolve(source), run)
