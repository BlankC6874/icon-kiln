import assert from 'node:assert/strict'
import { test } from 'node:test'
import { checkReadmeTrees } from './CheckReadmeTree.mjs'

const files = ['README.md', 'Docs/README.md', 'Docs/资料.txt']
const rows = [
  'icon-kiln/             # Project',
  '├── Docs/              # Documents',
  '│   ├── README.md      # Guide',
  '│   └── 资料.txt       # Sample #1',
  '└── README.md          # Overview'
]
function document(heading, lines) {
  return ['# Icon Kiln', '', '## ' + heading, '', '```text', ...lines, '```', '', '## Other',
    '', '```text', 'A separate example', '```'].join('\n')
}
function check(englishRows = rows, tracked = files) {
  return checkReadmeTrees({
    'Docs/README.md': document('仓库结构', rows),
    'Docs/README_EN.md': document('Repository structure', englishRows)
  }, tracked)
}

test('checks scoped fences, nested names and display columns including wide characters', () => {
  assert.deepEqual(check(), [])
})

test('reports a new Git path and its missing parent in both READMEs', () => {
  const errors = check(rows, [...files, 'Extra/input.svg'])
  for (const file of ['Docs/README.md', 'Docs/README_EN.md']) {
    assert.deepEqual(errors.filter(e => e.file === file).map(e => e.message).sort(),
      ['Missing path: Extra/', 'Missing path: Extra/input.svg'])
  }
})

test('reports a missing row, wrong case, wrong parent, duplicate and file/directory mismatch', () => {
  for (const [changed, message] of [
    [rows.slice(0, -1), 'Missing path: README.md'],
    [rows.map(s => s.replace('── Docs/', '── docs/')), 'Path is not in the Git tree: docs/'],
    [rows.map(s => s.replace('│   └── 资料', '└── 资料')), 'Path is not in the Git tree: 资料.txt'],
    [[...rows, rows.at(-1)], 'Duplicate path: README.md'],
    [rows.map(s => s.replace('── Docs/', '── Docs ')), 'Path is not in the Git tree: Docs'],
    [rows.filter((_, i) => i !== 1), 'No parent directory at this depth for README.md']
  ]) {
    const errors = check(changed)
    assert.ok(errors.some(e => e.file === 'Docs/README_EN.md' && e.message === message), message)
  }
})

test('rejects absent descriptions including whitespace-only text and a missing delimiter', () => {
  for (const suffix of ['', '#', '#   ']) {
    const changed = rows.map(s => s.replace('# Guide', suffix))
    assert.ok(check(changed).some(e => e.file === 'Docs/README_EN.md' && e.line === 8 && e.message.includes('description')))
  }
})

test('pinpoints a misplaced # even on the root row and rejects inconsistent editions', () => {
  assert.deepEqual(check(rows.map(s => s.replace('# Project', ' # Project'))), [
    { file: 'Docs/README_EN.md', line: 6, message: 'Expected # at column 24, found 25' }
  ])
  assert.equal(check(rows.map(s => s.replace(' #', '  #'))).length, rows.length)
})

test('requires the named section, its own tree, and the repository root', () => {
  const zh = document('仓库结构', rows)
  const en = document('Repository structure', rows)
  for (const [changed, message] of [
    [en.replace('## Repository structure', '## Missing'), 'Missing section'],
    [en.replace('```text', '```sh'), 'Expected one text tree'],
    [en.replace('icon-kiln/', 'wrong-dir/'), 'Expected repository root']
  ]) {
    assert.ok(checkReadmeTrees({ 'Docs/README.md': zh, 'Docs/README_EN.md': changed }, files)
      .some(e => e.file === 'Docs/README_EN.md' && e.message.includes(message)))
  }
})
