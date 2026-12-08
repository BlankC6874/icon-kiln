// Run from the repository root. Each run has fresh, independently editable outputs.
import { cp, mkdir, readFile, writeFile } from 'node:fs/promises'
import { join, resolve } from 'node:path'
import { execFileSync } from 'node:child_process'
import { newTestRun } from '../../Scripts/NewTestRun.mjs'

const experiment = resolve('Experiments/AppleIcon')
const run = await newTestRun('apple-icon')
const baseline = JSON.parse(await readFile(join(experiment, 'Reference/ComposerBaseline.icon/icon.json'), 'utf8'))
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
    await cp(join(experiment, 'Samples', file), join(icon, 'Assets', file))
    layers.push({ name: file.split('.')[0], 'image-name': file })
  }
  const manifest = { ...baseline, groups: [{ ...baseline.groups[0], layers }] }
  await writeFile(join(icon, 'icon.json'), JSON.stringify(manifest, null, 2) + '\n')
  execFileSync('zip', ['-qr', 'AppIcon.zip', 'AppIcon.icon'], { cwd: dir })
  const project = join(dir, 'project')
  await mkdir(project)
  for (const entry of ['IconProbe', 'IconProbe.xcodeproj']) {
    await cp(join(experiment, entry), join(project, entry), { recursive: true })
  }
  execFileSync('unzip', ['-q', join(dir, 'AppIcon.zip'), '-d', join(project, 'IconProbe')])
}
console.log(run)
