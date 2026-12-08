import { execFileSync } from 'node:child_process'
import { readFileSync } from 'node:fs'
import { posix } from 'node:path'
import { pathToFileURL } from 'node:url'
import GitHubSlugger from 'github-slugger'
import MarkdownIt from 'markdown-it'

const markdown = new MarkdownIt({ html: true, linkify: true })
const sections = ['工作内容', '验证', '兼容与迁移']

function parse(text) {
  return markdown.parse(text, {})
}

function visibleText(tokens) {
  return tokens.filter(t => ['text', 'code_inline', 'code_block', 'fence', 'image'].includes(t.type))
    .map(t => t.content).join('').trim()
}

function entries(text) {
  const blocks = parse(text)
  const slugger = new GitHubSlugger()
  const result = []
  let entry
  let section
  for (const [i, block] of blocks.entries()) {
    if (block.level === 0 && block.type === 'heading_open') {
      const title = visibleText(blocks[i + 1].children)
      const anchor = slugger.slug(title)
      if (block.tag === 'h2') {
        entry = { title, anchor, line: block.map[0] + 1, sections: [] }
        result.push(entry)
        section = undefined
      } else if (block.tag === 'h3' && entry) {
        section = { title, line: block.map[0] + 1, links: [], filled: false }
        entry.sections.push(section)
      }
    } else if (section && blocks[i - 1]?.type !== 'heading_open') {
      const tokens = block.children ?? [block]
      if (visibleText(tokens)) section.filled = true
      section.links.push(...tokens.filter(t => t.type === 'link_open').map(t => t.attrGet('href')))
    }
  }
  return result
}

function decode(value) {
  try { return decodeURIComponent(value) } catch { return '' }
}

const commitSuffix = / · ([0-9a-f]{7,40})$/

function headingRef(title) {
  const match = /^(\d{4}-\d{2}-\d{2}) · (\S(?:.*\S)?) · ([0-9a-f]{7,40})$/.exec(title)
  if (!match) return
  const [, date, , id] = match
  const parsed = new Date(date + 'T00:00:00Z')
  if (Number.isFinite(+parsed) && parsed.toISOString().slice(0, 10) === date) return { date, id }
}

export function check({ base, current, english, files, body, resolveAnchor, isReachableCommit }) {
  const errors = []
  const report = (line, message, file = 'CHANGELOG.md') => errors.push({ file, line, message })
  const old = new Set(entries(base).map(e => e.title))
  const all = entries(current)
  const translations = entries(english)
  const englishFile = 'CHANGELOG_en.md'
  if (translations.length !== all.length) report(1, '两版变更日志的条目数量应一致。', englishFile)
  const reachable = new Map()
  for (const [i, entry] of all.entries()) {
    const ref = headingRef(entry.title)
    if (!ref) {
      report(entry.line, '标题应为 YYYY-MM-DD · 具体变化 · 提交 ID，日期须有效。')
      continue
    }
    if (!reachable.has(ref.id)) reachable.set(ref.id, isReachableCommit(ref.id))
    if (!reachable.get(ref.id)) report(entry.line, '提交 ID 未能唯一定位到本分支历史中的提交：' + ref.id)
    const translation = translations[i]
    if (translation) {
      const other = headingRef(translation.title)
      if (!other || other.date !== ref.date || other.id !== ref.id) {
        report(translation.line, '英文标题须包含具体变化，并与对应中文条目使用相同的日期和提交 ID。', englishFile)
      }
    }
  }

  // Adding IDs to legacy headings is a migration, not a new entry in the PR.
  const added = all.filter(e => !old.has(e.title) && !old.has(e.title.replace(commitSuffix, '')))
  if (!added.length) report(1, '请在 CHANGELOG.md 顶部新增本次改动的条目。')

  const targets = parse(body).flatMap(b => (b.children ?? [])
    .filter(t => t.type === 'link_open').map(t => t.attrGet('href')))
  for (const [i, entry] of added.entries()) {
    if (all[i] !== entry) report(entry.line, '新增条目应连续放在原有条目之前。')
    if (entry.sections.length < 2 || entry.sections.some((s, n) => s.title !== sections[n])) {
      report(entry.line, '请依次填写三级标题「工作内容」「验证」，按需追加「兼容与迁移」。')
    }
    for (const section of entry.sections) {
      if (!section.filled) report(section.line, '「' + section.title + '」需要正文。')
      if (section.title !== '工作内容') continue
      const paths = section.links.filter(href => !/^(?:[a-z][a-z\d+.-]*:|\/|#)/i.test(href))
        .map(href => posix.normalize(decode(href.split(/[?#]/)[0])))
      if (!paths.length) report(section.line, '工作内容需包含仓库相对链接。')
      for (const path of paths) {
        const prefix = path.replace(/\/$/, '') + '/'
        if (!files.has(path) && ![...files].some(file => file.startsWith(prefix))) {
          report(section.line, '链接目标未纳入仓库：' + path)
        }
      }
    }
    if (!targets.some(href => resolveAnchor(href, entry))) {
      report(entry.line, '请在 PR 描述中链接 CHANGELOG.md#' + entry.anchor + '。')
    }
  }
  return errors
}

const git = (...args) => execFileSync('git', args, { encoding: 'utf8', stdio: ['ignore', 'pipe', 'pipe'] })

// A permalink to an earlier revision is valid only if that revision contains the entry.
export function prLinkResolver(pr, readRevision) {
  const cache = new Map()
  return (href, entry) => {
    let url
    try { url = new URL(href) } catch { return false }
    if (url.origin !== 'https://github.com' || decode(url.hash.slice(1)) !== entry.anchor) return false
    const match = /^\/([^/]+\/[^/]+)\/blob\/(.+)\/CHANGELOG\.md$/.exec(decode(url.pathname))
    if (!match) return false
    const [, repo, ref] = match
    const sameRepo = name => repo.toLowerCase() === name?.toLowerCase()
    let revision
    if (sameRepo(pr.head.repo?.full_name) && ref === pr.head.ref) revision = pr.head.sha
    else if (sameRepo(pr.base.repo.full_name) && ref === pr.base.ref) revision = pr.base.sha
    else if ((sameRepo(pr.base.repo.full_name) || sameRepo(pr.head.repo?.full_name)) && /^[a-f\d]{7,40}$/i.test(ref)) revision = ref
    if (!revision) return false
    if (!cache.has(revision)) {
      const doc = readRevision(revision)
      cache.set(revision, new Map(entries(doc).map(e => [e.anchor, e.title])))
    }
    return cache.get(revision).get(entry.anchor) === entry.title
  }
}

if (process.argv[1] && import.meta.url === pathToFileURL(process.argv[1]).href) {
  const { pull_request: pr } = JSON.parse(readFileSync(process.env.GITHUB_EVENT_PATH, 'utf8'))
  // A PR that renames the changelog still compares against the previous entries.
  const basePath = git('ls-tree', '--name-only', pr.base.sha, '--', 'CHANGELOG.md').trim() || 'changelog.md'
  const errors = check({
    base: git('show', pr.base.sha + ':' + basePath),
    current: readFileSync('CHANGELOG.md', 'utf8'),
    english: readFileSync('CHANGELOG_en.md', 'utf8'),
    isReachableCommit: id => {
      try {
        const sha = git('rev-parse', '--verify', id + '^{commit}').trim()
        if (!sha.startsWith(id)) return false
        git('merge-base', '--is-ancestor', sha, pr.head.sha)
        return true
      } catch { return false }
    },
    files: new Set(git('ls-files', '-z').split('\0').filter(Boolean)),
    body: pr.body ?? '',
    resolveAnchor: prLinkResolver(pr, revision => {
      try { return git('show', revision + ':CHANGELOG.md') } catch { return '' }
    })
  })
  for (const { file, line, message } of errors) {
    console.error('::error file=' + file + ',line=' + line + '::' + message.replaceAll('%', '%25').replaceAll('\n', '%0A').replaceAll('\r', '%0D'))
  }
  if (errors.length) process.exitCode = 1
  else console.log('Changelog entries, repository paths and PR links verified.')
}
