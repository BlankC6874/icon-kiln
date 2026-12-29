import { posix } from 'node:path'
import { isDeepStrictEqual } from 'node:util'
import GitHubSlugger from 'github-slugger'
import MarkdownIt from 'markdown-it'

const markdown = new MarkdownIt({ html: true, linkify: true })
export const editions = [
  {
    releases: 'CHANGELOG.md', development: 'Docs/DEVELOPMENT_LOG.md', legacy: 'development-log.md',
    unreleased: '未发布', build: /^构建 ([1-9]\d*) · /,
    categories: ['新增', '变更', '弃用', '移除', '修复', '安全', '兼容与迁移'],
    sections: ['工作内容', '验证', '兼容与迁移']
  },
  {
    releases: 'CHANGELOG_EN.md', legacyReleases: 'CHANGELOG_en.md',
    development: 'Docs/DEVELOPMENT_LOG_EN.md', legacy: 'development-log_en.md',
    unreleased: 'Unreleased', build: /^Build ([1-9]\d*) · /,
    categories: ['Added', 'Changed', 'Deprecated', 'Removed', 'Fixed', 'Security', 'Compatibility and migration'],
    sections: ['Changes', 'Verification', 'Compatibility and migration']
  }
]

export function decode(value) {
  try { return decodeURIComponent(value) } catch { return '' }
}

function visibleText(tokens) {
  return tokens.filter(t => ['text', 'code_inline', 'code_block', 'fence', 'image'].includes(t.type))
    .map(t => t.content).join('').trim()
}

function content(blocks) {
  return blocks.flatMap(t => t.children ?? [t])
}

function links(blocks) {
  return content(blocks).filter(t => t.type === 'link_open').map(t => t.attrGet('href'))
}

// Split only at top-level headings. Preserve the original lines for migration checks.
export function parseLog(text) {
  const blocks = markdown.parse(text, {})
  const slugger = new GitHubSlugger()
  const log = { header: [], entries: [] }
  let body = log.header
  for (let i = 0; i < blocks.length; i++) {
    const block = blocks[i]
    if (block.type !== 'heading_open' || block.level !== 0) {
      body.push(block)
      continue
    }
    const tokens = blocks[i + 1].children
    const title = visibleText(tokens)
    const heading = { title, tokens, line: block.map[0] + 1, anchor: slugger.slug(title), body: [] }
    if (block.tag === 'h2') {
      log.entries.push({ ...heading, sections: [] })
    } else if (block.tag === 'h3' && log.entries.length) {
      log.entries.at(-1).sections.push(heading)
    } else {
      if (block.tag !== 'h1' || i !== 0) log.unexpectedHeading ??= heading.line
      continue
    }
    body = heading.body
    i += 2
  }
  return log
}

function validDate(date) {
  const parsed = new Date(date + 'T00:00:00Z')
  return Number.isFinite(+parsed) && parsed.toISOString().slice(0, 10) === date
}

function hasLink(tokens, label, url) {
  const [open, text, close] = tokens
  return open?.type === 'link_open' && open.attrGet('href') === url &&
    ['text', 'code_inline'].includes(text?.type) && text.content === label && close?.type === 'link_close'
}

function checkPaths(section, file, files, report) {
  const paths = links(section.body).filter(href => !/^(?:[a-z][a-z\d+.-]*:|\/|#)/i.test(href))
    .map(href => decode(href.split(/[?#]/)[0])).filter(Boolean)
  if (!paths.length) report(section.line, '工作内容需包含仓库相对链接。')
  for (const href of paths) {
    const path = posix.join(posix.dirname(file), href)
    const prefix = path.replace(/\/$/, '') + '/'
    if (!files.has(path) && ![...files].some(file => file.startsWith(prefix))) {
      report(section.line, '链接目标未纳入仓库：' + path)
    }
  }
}

// Only the root-to-Docs transition changes historical lines. Derive the exact
// expected text from the merge base, preserving labels, anchors and examples.
function relocateHistory(text, { layout, files }) {
  const moved = new Map(editions.map(({ legacy, development }) => [legacy, posix.basename(development)]))
  moved.set('DESIGN.md', 'DESIGN.md')
  // The PR's previous head can already use Docs but still have older root filenames.
  if (files.has('README_EN.md')) moved.set('README_en.md', '../README_EN.md')
  for (const { releases, legacyReleases } of layout) {
    if (legacyReleases) moved.set(legacyReleases, '../' + releases)
  }
  // The home pages kept their main sections. Only these anchors moved.
  const sections = new Map([
    ['README.md#仓库结构', 'README.md'],
    ['README_en.md#repository-structure', 'README_EN.md'],
    ['README.md#m1-分层图标实验', 'BUILDING.md'],
    ['README_en.md#m1-layered-icon-experiments', 'BUILDING_EN.md']
  ])
  for (const anchor of ['从-web-原型迁移', '保存项目与使用图标', '分层应用图标', '手动导出自适应文档图标106',
    '批量导出', '素材语言与帮助', '编辑与预览']) {
    sections.set('README.md#' + anchor, 'USER_GUIDE.md')
  }
  for (const anchor of ['moving-from-the-web-prototype', 'saving-projects-and-using-icons', 'layered-app-icons',
    'export-an-adaptive-document-icon-106', 'batch-export', 'inputs-language-and-help', 'editing-and-previewing']) {
    sections.set('README_en.md#' + anchor, 'USER_GUIDE_EN.md')
  }
  // Mark the inline destinations used in the old records. Only rewrite those
  // parsed as Markdown links, never lookalikes in code spans or fenced blocks.
  const pattern = /\]\((?![a-z][a-z\d+.-]*:|\/)([^\s()?#]+)([?#][^\s()]*)?\)/gi
  const marked = text.replace(pattern, (_, path, suffix, offset) => '](migration-' + offset + ')')
  const targets = new Set(links(markdown.parse(marked, {})))
  return text.replace(pattern, (source, path, suffix = '', offset) => {
    if (!targets.has('migration-' + offset)) return source
    return '](' + (sections.get(path + suffix) ?? moved.get(path) ?? '../' + path) + suffix + ')'
  })
}

function checkDevelopment(log, edition, options, report) {
  const { base, documents, files, resolveCommitUrl, resolveAnchor, targets } = options
  const { development: file, legacy, releases, sections } = edition
  let added = 0
  if (base) {
    const migrating = base[file] === undefined && base[legacy] !== undefined
    const previous = migrating ? relocateHistory(base[legacy], options) : base[file] ?? base[releases]
    const { entries: old, header } = parseLog(previous)
    if (base[file] || migrating) {
      const retained = new Set(links(log.header))
      for (const href of links(header)) {
        if (/\/(?:pull\/\d+|blob\/[a-f\d]{40}\/)/.test(href) && !retained.has(href)) {
          report(1, '请保留历史 PR 索引中的链接 ' + href)
        }
      }
    }
    added = log.entries.length - old.length
    if (added < 1) report(1, '请在工程记录顶部新增本次改动的条目。')
    if (old.length) {
      const first = log.entries[added]
      const before = previous.split('\n').slice(old[0].line - 1)
      const after = first ? documents[file].split('\n').slice(first.line - 1) : []
      const difference = before.findIndex((line, i) => line !== after[i])
      if (difference !== -1 || before.length !== after.length) {
        const offset = difference === -1 ? before.length : difference
        report((first?.line ?? 1) + offset, '请保留已有工程记录的顺序、标题和正文，只在顶部追加。')
      }
    }
  }
  if (!log.entries.length) report(1, '缺少工程记录。')
  const seen = new Set()
  return log.entries.map((entry, i) => {
    const { title, tokens, line } = entry
    const ref = /^(\d{4}-\d{2}-\d{2}) · \S(?:.*\S)? · ([0-9a-f]{7,40})$/.exec(title)
    if (!ref || !validDate(ref[1])) {
      report(line, '标题应为 YYYY-MM-DD · 具体变化 · 提交 ID，日期须有效。')
      return
    }
    if (seen.has(title)) report(line, '工程记录标题重复。')
    seen.add(title)
    const [, date, id] = ref
    const url = resolveCommitUrl(id)
    if (!url) report(line, '提交 ID 未能唯一定位到本分支历史中的提交：' + id)
    else if (!hasLink(tokens.slice(-3), id, url) || tokens.slice(0, -3).some(t => t.type === 'link_open')) {
      report(line, '请将标题末尾的提交 ID 链接到 ' + url + '，标题其他部分不加链接。')
    }

    if (entry.sections.length < 2 || entry.sections.some((s, n) => s.title !== sections[n])) {
      report(line, '请按顺序填写三级标题，最后一项可选。' + sections.join(' → '))
    }
    for (const section of entry.sections) {
      if (!visibleText(content(section.body))) report(section.line, '「' + section.title + '」需要正文。')
    }
    if (i < added) {
      if (entry.body.length) report(line, '请将工程记录正文写在对应的三级标题下。')
      if (entry.sections[0]) checkPaths(entry.sections[0], file, files, report)
      if (!targets.some(href => resolveAnchor(file, href, entry))) {
        report(line, '请在 PR 描述中链接 ' + file + '#' + entry.anchor + '。')
      }
    }
    return [date, id, entry.sections.length]
  })
}

const releaseTitle = /^((?:0|[1-9]\d*)\.(?:0|[1-9]\d*)\.(?:0|[1-9]\d*)) - (\d{4}-\d{2}-\d{2})$/

function checkCategories(entry, edition, report) {
  let last = -1
  return entry.sections.map(section => {
    const index = edition.categories.indexOf(section.title)
    if (index <= last) report(section.line, '变更分类须使用以下顺序，跳过空分类。' + edition.categories.join(' → '))
    last = index
    let count = 0
    let start
    for (const [i, block] of section.body.entries()) {
      if (block.level !== 1) continue
      if (block.type === 'list_item_open') start = i
      if (block.type === 'list_item_close') {
        count++
        if (!visibleText(content(section.body.slice(start, i)))) {
          report(section.body[start].map[0] + 1, '变更条目不能为空。')
        }
      }
    }
    if (!count || section.body.some(t => t.level === 0 && t.tag !== 'ul')) {
      report(section.line, '每个分类都应包含非空的无序列表。')
    }
    return [index, count]
  })
}

function checkReleases(log, development, edition, { repository, taggedBuilds, candidate }, report) {
  const root = 'https://github.com/' + repository
  const versions = log.entries.map(entry => releaseTitle.exec(entry.title))
  const known = new Set()
  const records = new Map(development.entries.map((entry, index) => [entry.anchor, index]))
  if (versions.length < 2) report(1, '变更日志需要未发布区和正式版本。')
  const result = log.entries.map((entry, i) => {
    const { tokens, title, line, body, sections } = entry
    const next = versions[i + 1]?.[1]
    const groups = checkCategories(entry, edition, report)
    if (i === 0) {
      if (title !== edition.unreleased || !hasLink(tokens, title, root + '/compare/v' + next + '...main')) {
        report(line, '首个二级标题应为 ' + edition.unreleased + '，链接到最新正式版与 main 的比较页。')
      }
      if (body.length) report(line, '未发布的变化应写在对应分类下。')
      return [title === edition.unreleased, groups]
    }
    if (!versions[i] || !validDate(versions[i][2])) {
      report(line, '正式版本标题应为 [X.Y.Z](链接) - YYYY-MM-DD，日期须有效。')
      return
    }
    const [, version, date] = versions[i]
    const tag = 'v' + version
    known.add(tag)
    if (next && (version.localeCompare(next, 'en', { numeric: true }) <= 0 || date < versions[i + 1][2])) {
      report(line, '版本号须严格递减，发布日期从新到旧。')
    }
    const target = next ? '/compare/v' + next + '...' + tag : '/tree/' + tag
    if (!hasLink(tokens, version, root + target)) report(line, '版本号应链接到 ' + root + target)
    const build = edition.build.exec(visibleText(content(body)))?.[1]
    const [download, ...recordLinks] = links(body)
    const path = posix.relative(posix.dirname(edition.releases), edition.development) + '#'
    // The release commit and the later download checks may have separate entries.
    const indices = recordLinks.map(href => href.startsWith(path) ? records.get(decode(href.slice(path.length))) : undefined)
    const released = taggedBuilds.get(tag)
    // Only the newest entry can describe a pending release or a higher replacement build.
    const pending = i === 1 && candidate.tag === tag && candidate.build === build &&
      (!released || Number(build) > Number(released))
    if (!build || (build !== released && !pending)) {
      report(line, '版本与构建号须匹配发布标签或待发布版本的 macos/Info.plist。')
    }
    if (body.length !== 3 || body[0].type !== 'paragraph_open' ||
        download !== root + '/releases/tag/' + tag || indices.length < 1 || indices.length > 2 ||
        indices.includes(undefined) || new Set(indices).size !== indices.length) {
      report(line, '构建号后应依次链接本版本发布页和对应语言的工程记录标题，发布后复核可另附一条记录。')
    }
    if (!sections.length) report(line, '正式版本需要至少一项分类变更。')
    return [version, date, build, indices, groups]
  })
  for (const tag of taggedBuilds.keys()) {
    if (!known.has(tag)) report(1, '缺少已发布版本 ' + tag + '。')
  }
  return result
}

// Compare the shape of each pair. Reviewers still check the meaning of translations.
export function checkLogs(options) {
  const layout = options.layout ?? editions
  const errors = []
  const targets = links(markdown.parse(options.body ?? '', {}))
  const first = {}
  for (const [i, edition] of layout.entries()) {
    const development = parseLog(options.documents[edition.development])
    const releases = parseLog(options.documents[edition.releases])
    for (const [type, log] of Object.entries({ development, releases })) {
      const file = edition[type]
      const report = (line, message) => errors.push({ file, line, message })
      if (log.unexpectedHeading) report(log.unexpectedHeading, '请按约定使用二级和三级标题。')
      const navigation = links(log.header)
      for (const target of [layout[1 - i][type], type === 'development' ? edition.releases : edition.development]) {
        const href = posix.relative(posix.dirname(file), target)
        if (!navigation.includes(href)) report(1, '页首缺少链接 ' + href + '。')
      }
      const rows = type === 'development'
        ? checkDevelopment(log, edition, { ...options, layout, targets }, report)
        : checkReleases(log, development, edition, options, report)
      if (i === 0) first[type] = rows
      else {
        if (rows.length !== first[type].length) report(1, '中英文条目数量应一致。')
        for (const [n, row] of rows.entries()) {
          if (!isDeepStrictEqual(row, first[type][n])) {
            report(log.entries[n].line, type === 'development'
              ? '请核对中英文工程记录的日期、提交 ID 和章节。'
              : '请核对中英文版本、日期、构建号、工程记录、分类和条目数。')
          }
        }
      }
    }
  }
  return errors
}
