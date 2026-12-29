import { execFileSync } from 'node:child_process'
import { readFileSync } from 'node:fs'
import { pathToFileURL } from 'node:url'
import MarkdownIt from 'markdown-it'
import stringWidth from 'string-width'

const markdown = new MarkdownIt({ html: true })
const readmes = [
  ['Docs/README.md', '仓库结构'],
  ['Docs/README_EN.md', 'Repository structure']
]

function treeFence(source, heading) {
  const tokens = markdown.parse(source, {})
  const start = tokens.findIndex((t, i) => t.type === 'heading_open' && t.level === 0 &&
    t.tag === 'h2' && tokens[i + 1].content === heading)
  if (start < 0) return { line: 1, message: 'Missing section: ' + heading }
  const fences = []
  for (const token of tokens.slice(start + 1)) {
    if (token.level !== 0) continue
    if (token.type === 'heading_open' && ['h1', 'h2'].includes(token.tag)) break
    if (token.type === 'fence' && token.info.trim() === 'text') fences.push(token)
  }
  if (fences.length !== 1) return { line: tokens[start].map[0] + 1, message: 'Expected one text tree in ' + heading }
  return { fence: fences[0] }
}

function trackedEntries(files) {
  const entries = new Set(files)
  for (const file of files) {
    for (let i = file.indexOf('/'); i >= 0; i = file.indexOf('/', i + 1)) {
      entries.add(file.slice(0, i + 1))
    }
  }
  return entries
}

export function checkReadmeTrees(documents, files) {
  const expected = trackedEntries(files)
  const errors = []
  const markers = []
  const columnCounts = new Map()
  for (const [file, heading] of readmes) {
    const report = (line, message) => errors.push({ file, line, message })
    const { fence, line, message } = treeFence(documents[file], heading)
    if (!fence) {
      report(line, message)
      continue
    }
    const firstLine = fence.map[0] + 2
    const seen = new Set()
    const parents = []
    const rows = fence.content.replace(/\n$/, '').split('\n')
    for (const [i, row] of rows.entries()) {
      const line = firstLine + i
      const delimiter = / +#(?=\s|$)/.exec(row)
      const label = delimiter ? row.slice(0, delimiter.index) : row.trimEnd()
      if (!delimiter || !row.slice(delimiter.index + delimiter[0].length).trim()) {
        report(line, 'Expected a space-padded # followed by a resource description')
      }
      if (delimiter) {
        const prefix = row.slice(0, delimiter.index + delimiter[0].length - 1)
        const column = stringWidth(prefix) + 1
        if (prefix.includes('\t')) report(line, 'Use spaces to align the description')
        markers.push({ file, line, column })
        columnCounts.set(column, (columnCounts.get(column) ?? 0) + 1)
      }
      if (i === 0) {
        if (label !== 'icon-kiln/') report(line, 'Expected repository root icon-kiln/')
        continue
      }
      const branch = /^((?:│   |    )*)[├└]── ([^/]+\/?)$/u.exec(label)
      if (!branch) {
        report(line, 'Expected an indented tree branch with one file or directory name')
        continue
      }
      const depth = branch[1].length / 4
      if (depth > parents.length) {
        report(line, 'No parent directory at this depth for ' + branch[2])
        continue
      }
      parents.length = depth
      const name = branch[2]
      const path = parents.join('') + name
      if (!expected.has(path)) report(line, 'Path is not in the Git tree: ' + path)
      if (seen.has(path)) report(line, 'Duplicate path: ' + path)
      seen.add(path)
      if (name.endsWith('/')) parents.push(name)
    }
    for (const path of expected) {
      if (!seen.has(path)) report(firstLine, 'Missing path: ' + path)
    }
  }
  // Use the predominant column so one misplaced root label is reported on its own line.
  const [sharedColumn] = [...columnCounts.keys()].sort((a, b) => columnCounts.get(b) - columnCounts.get(a))
  for (const { file, line, column } of markers) {
    if (column !== sharedColumn) errors.push({ file, line, message: 'Expected # at column ' + sharedColumn + ', found ' + column })
  }
  return errors
}

if (process.argv[1] && import.meta.url === pathToFileURL(process.argv[1]).href) {
  const files = execFileSync('git', ['ls-files', '-z'], { encoding: 'utf8' }).split('\0').filter(Boolean)
  const documents = Object.fromEntries(readmes.map(([file]) => [file, readFileSync(file, 'utf8')]))
  const errors = checkReadmeTrees(documents, files)
  for (const { file, line, message } of errors) {
    const escaped = message.replaceAll('%', '%25').replaceAll('\r', '%0D').replaceAll('\n', '%0A')
    console.error('::error file=' + file + ',line=' + line + '::' + escaped)
  }
  if (errors.length) process.exitCode = 1
  else console.log('Both README trees cover all ' + files.length + ' tracked files and their directories with aligned descriptions.')
}
