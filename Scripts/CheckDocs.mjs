import { execFileSync } from 'node:child_process'
import { existsSync, readFileSync } from 'node:fs'
import { posix } from 'node:path'
import { pathToFileURL } from 'node:url'
import GitHubSlugger from 'github-slugger'
import MarkdownIt from 'markdown-it'

const markdown = new MarkdownIt({ html: true })

function parseDocument(source) {
  const blocks = markdown.parse(source, {})
  const slugger = new GitHubSlugger()
  const anchors = new Set()
  const links = []
  let line = 1
  for (const [i, block] of blocks.entries()) {
    if (block.map) line = block.map[0] + 1
    if (block.type === 'heading_open') {
      const title = blocks[i + 1].children.filter(t => ['text', 'code_inline', 'image'].includes(t.type))
        .map(t => t.content).join('').trim()
      anchors.add(slugger.slug(title))
    }
    for (const token of block.children ?? [block]) {
      if (token.type === 'softbreak' || token.type === 'hardbreak') line++
      if (token.type === 'link_open') links.push({ line, url: token.attrGet('href') })
      if (token.type === 'image') links.push({ line, url: token.attrGet('src'), resource: true })
      if (token.type !== 'html_block' && token.type !== 'html_inline') continue
      // Read only real attributes. Examples in fences, comments and quoted text are inert.
      const tags = /<!--[\s\S]*?-->|<[a-z](?:[^"'<>]|"[^"]*"|'[^']*')*>/gi
      for (const tag of token.content.matchAll(tags)) {
        if (tag[0].startsWith('<!--')) continue
        const attributes = /\s+([^\s"'<>/=]+)\s*=\s*(?:"([^"]*)"|'([^']*)'|([^\s"'=<>`]+))/g
        for (const attr of tag[0].matchAll(attributes)) {
          const name = attr[1].toLowerCase()
          const value = markdown.utils.unescapeAll(attr[2] ?? attr[3] ?? attr[4])
          if (name === 'id' || (name === 'name' && /^<a\s/i.test(tag[0]))) anchors.add(value)
          if (name === 'href' || name === 'src') {
            const offset = token.content.slice(0, tag.index + attr.index + 1).split('\n').length - 1
            links.push({ line: line + offset, url: value.trim(), resource: name === 'src' })
          }
        }
      }
    }
  }
  return { anchors, links }
}

export function checkDocs(documents, files) {
  const tracked = new Set(files)
  const directories = new Set(['.'])
  for (const file of tracked) {
    for (let dir = posix.dirname(file); !directories.has(dir); dir = posix.dirname(dir)) directories.add(dir)
  }
  const docs = new Map(Object.entries(documents).map(([file, text]) => [file, parseDocument(text)]))
  const errors = []
  let references = 0
  for (const [file, { links }] of docs) {
    for (const { line, url, resource } of links) {
      if (/^(?:[a-z][a-z\d+.-]*:|\/\/)/i.test(url)) continue
      references++
      const report = message => errors.push({ file, line, message })
      if (!url) {
        report('Empty link or resource path')
        continue
      }
      // Split first so encoded filename characters such as %23 stay in the path.
      let path, anchor
      try {
        const [, rawPath, hash] = /^([^?#]*)(?:\?[^#]*)?(?:#(.*))?$/s.exec(url)
        path = decodeURIComponent(rawPath)
        anchor = decodeURIComponent(hash ?? '')
      } catch {
        report('Invalid URL encoding: ' + url)
        continue
      }
      const target = !path ? file : path.startsWith('/') ? posix.normalize(path.slice(1)) : posix.join(posix.dirname(file), path)
      const dir = target.replace(/\/$/, '')
      const directory = directories.has(dir)
      if (!tracked.has(target) && (!directory || resource)) {
        report('Missing or incorrectly capitalized Git path: ' + target)
        continue
      }
      const page = directory ? posix.join(dir, 'README.md') : target
      if (anchor && (directory || docs.has(page)) && !docs.get(page)?.anchors.has(anchor)) {
        report('Missing Markdown anchor: ' + page + '#' + anchor)
      }
    }
  }
  return { errors, references }
}

if (process.argv[1] && import.meta.url === pathToFileURL(process.argv[1]).href) {
  const files = execFileSync('git', ['ls-files', '-z'], { encoding: 'utf8' }).split('\0').filter(Boolean)
  const documents = Object.fromEntries(files.filter(file => /\.(md|markdown)$/i.test(file))
    .map(file => [file, readFileSync(file, 'utf8')]))
  const { errors, references } = checkDocs(documents, files.filter(file => existsSync(file)))
  for (const { file, line, message } of errors) {
    const escaped = message.replaceAll('%', '%25').replaceAll('\r', '%0D').replaceAll('\n', '%0A')
    console.error('::error file=' + file + ',line=' + line + '::' + escaped)
  }
  if (errors.length) process.exitCode = 1
  else console.log(`Verified ${references} local references in ${Object.keys(documents).length} tracked Markdown files.`)
}
