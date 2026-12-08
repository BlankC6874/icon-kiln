// Run from the repository root. Each run has fresh, independently editable outputs.
import { cp, mkdir, mkdtemp, readFile, writeFile } from 'node:fs/promises'
import { join, resolve } from 'node:path'
import { execFileSync } from 'node:child_process'

const experiment = resolve('experiments/apple-icon')
await mkdir('test-results', { recursive: true })
const run = await mkdtemp(resolve('test-results/apple-icon-'))
const baseline = JSON.parse(await readFile(join(experiment, 'reference/ComposerBaseline.icon/icon.json'), 'utf8'))
const samples = {
  layered: ['front.svg', 'back.svg'],
  logo: ['logo.png'],
  photo: ['photo.png']
}

for (const [name, files] of Object.entries(samples)) {
  const dir = join(run, name)
  const icon = join(dir, 'AppIcon.icon')
  await mkdir(join(icon, 'Assets'), { recursive: true })
  const layers = []
  for (const file of files) {
    await cp(join(experiment, 'samples', file), join(icon, 'Assets', file))
    layers.push({ name: file.split('.')[0], 'image-name': file })
  }
  const manifest = { ...baseline, groups: [{ ...baseline.groups[0], layers }] }
  await writeFile(join(icon, 'icon.json'), JSON.stringify(manifest, null, 2) + '\n')
  execFileSync('zip', ['-qr', 'AppIcon.zip', 'AppIcon.icon'], { cwd: dir })
  await cp(join(experiment, 'probe'), join(dir, 'project'), { recursive: true })
  execFileSync('unzip', ['-q', join(dir, 'AppIcon.zip'), '-d', join(dir, 'project/IconProbe')])
}
console.log(run)
