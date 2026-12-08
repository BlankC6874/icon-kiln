import { mkdir, mkdtemp } from 'node:fs/promises'
import { join } from 'node:path'
import { fileURLToPath, pathToFileURL } from 'node:url'

// Advance after a release. Runs from the same release cycle share this directory.
const targetVersion = '1.0.1'
const results = fileURLToPath(new URL('../test-results/', import.meta.url))

export async function newTestRun(name) {
  if (!/^[a-z0-9]+(?:-[a-z0-9]+)*$/.test(name ?? '')) {
    throw new Error('Use a kebab-case run name, e.g. toolbar.')
  }
  const archive = join(results, 'test-results-' + targetVersion)
  await mkdir(archive, { recursive: true })
  return mkdtemp(join(archive, name + '-'))
}

if (process.argv[1] && import.meta.url === pathToFileURL(process.argv[1]).href) {
  console.log(await newTestRun(process.argv[2]))
}
