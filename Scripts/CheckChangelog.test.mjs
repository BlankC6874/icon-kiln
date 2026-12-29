import assert from 'node:assert/strict'
import { posix } from 'node:path'
import { test } from 'node:test'
import { checkLogs, editions, parseLog } from './Changelog.mjs'
import { logLayout, prLinkResolver } from './CheckChangelog.mjs'

const repo = { full_name: 'owner/project' }
const root = 'https://github.com/' + repo.full_name
const pr = { head: { repo, sha: 'abcdef012', ref: 'codex/ci' }, base: { repo, sha: '012345678', ref: 'main' } }
const [zh, en] = editions
const old = '0123456'
const current = 'abcdef0'
const extra = 'abcdef1'
const commit = id => root + '/commit/' + id.padEnd(40, '0')
const link = id => '[' + id + '](' + commit(id) + ')'

function record(lang, id) {
  const title = lang === zh ? '校验变更' : 'Check changes'
  const [changes, verification] = lang.sections
  return '## 2026-12-08 · ' + title + ' · ' + link(id) + '\n\n### ' + changes +
    '\n\n[README](../README.md)\n\n### ' + verification + '\n\nTests passed.\n\n'
}

function anchor(lang, id) {
  return '2026-12-08--' + (lang === zh ? '校验变更' : 'check-changes') + '--' + id
}

function prLinks(id, revision = pr.head.ref) {
  return editions.map(lang => '[link](' + root + '/blob/' + revision + '/' + lang.development + '#' + anchor(lang, id) + ')').join('\n')
}

function header(lang, type) {
  const other = lang === zh ? en : zh
  const language = type === 'releases' ? other.releases : posix.basename(other.development)
  const log = type === 'releases' ? lang.development : '../' + lang.releases
  return '# Icon Kiln\n\n[language](' + language + ') · [log](' + log + ')\n\n'
}

function release(lang, version, previous, date, build) {
  const target = previous ? '/compare/v' + previous + '...v' + version : '/tree/v' + version
  return '## [' + version + '](' + root + target + ') - ' + date + '\n\n' +
    (lang === zh ? '构建 ' : 'Build ') + build + ' · [release](' + root + '/releases/tag/v' + version +
    ') · [log](' + lang.development + '#' + anchor(lang, old) + ')\n\n### ' + lang.categories[0] + '\n\n- Item\n\n'
}

function documents(ids = [current, old]) {
  const docs = {}
  for (const lang of editions) {
    docs[lang.development] = header(lang, 'development') + ids.map(id => record(lang, id)).join('')
    docs[lang.releases] = header(lang, 'releases') +
      '## [' + lang.unreleased + '](' + root + '/compare/v1.0.10...main)\n\n' +
      release(lang, '1.0.10', '1.0.9', '2026-12-09', 11) +
      release(lang, '1.0.9', null, '2026-12-08', 9)
  }
  return docs
}

function validate(docs = documents(), {
  base = documents([old]), body = prLinks(current), previous = docs, candidate = { tag: 'v1.0.10', build: '11' },
  previousHead = false, readme = 'README_EN.md'
} = {}) {
  const files = new Set([...Object.keys(docs), 'README.md', readme, 'Sources/Editor.swift', 'Docs/DESIGN.md'])
  const resolvers = new Map(editions.map(({ development: file }) => [file, prLinkResolver(pr, (ref, path) => {
    if (ref === pr.head.sha) return docs[path] ?? ''
    if (ref === current) return previous[path] ?? ''
    return base?.[path] ?? ''
  }, file)]))
  return checkLogs({
    documents: docs, repository: repo.full_name, base, body, candidate,
    layout: logLayout(files, previousHead), files,
    taggedBuilds: new Map([['v1.0.9', '9'], ['v1.0.10', '11']]),
    resolveCommitUrl: id => [old, current, extra].includes(id) ? commit(id) : undefined,
    resolveAnchor: (file, href, entry) => resolvers.get(file)(href, entry)
  })
}

function rejects(file, from, to, message) {
  const docs = documents()
  assert.ok(docs[file].includes(from), from)
  docs[file] = docs[file].replace(from, to)
  const errors = validate(docs)
  assert.ok(errors.some(e => e.file === file && e.line > 0 && message.test(e.message)), JSON.stringify(errors))
}

test('纯维护 PR 保留空的未发布区，工作区检查无需 PR 或新增记录', () => {
  assert.deepEqual(validate(), [])
  assert.deepEqual(validate(documents([old]), { base: null, body: '' }), [])
  assert.deepEqual(validate(documents(), { body: prLinks(current, current) }), [])
})

test('迁移从原双语 CHANGELOG 读取历史，保留正文和原锚点，仅为新增记录要求 PR 链接', () => {
  const docs = documents()
  const base = {}
  for (const lang of editions) {
    base[lang.releases] = '# Previous log\n\n' + record(lang, old)
    assert.equal(parseLog(docs[lang.development]).entries[1].anchor, anchor(lang, old))
  }
  assert.deepEqual(validate(docs, { base }), [])
  for (const lang of editions) {
    const copy = { ...docs }
    copy[lang.development] = copy[lang.development].replace(record(lang, old), record(lang, old).replace('Tests passed.', ''))
    assert.ok(validate(copy, { base }).some(e => e.file === lang.development && e.message.includes('保留已有')))
  }
})

test('迁入 Docs 时只允许重定位旧记录中的相对链接，保留锚点、代码和历史 PR 索引', () => {
  const docs = documents()
  const base = {}
  const index = '[#2](' + root + '/pull/2)\n\n'
  const unchanged = '[Design](DESIGN.md#原生操作) [Top](#top) [External](https://example.org)\n\n' +
    '`[README](README.md)`\n\n~~~\n[README](README.md)\n~~~\n\n'
  for (const lang of editions) {
    const { development, legacy } = lang
    const before = '[README](README.md) [Sources](Sources/) [Log](' + legacy + '#entry)'
    const after = '[README](../README.md) [Sources](../Sources/) [Log](' + posix.basename(development) + '#entry)'
    const entry = record(lang, old).replace('[README](../README.md)', before) + unchanged
    base[legacy] = index + entry
    docs[development] = docs[development].replace('## ', index + '## ').replace(record(lang, old), entry.replace(before, after))
  }
  assert.deepEqual(validate(docs, { base }), [])
  for (const { development: file } of editions) {
    for (const [from, to] of [
      ['../Sources/', '../Tests/'], ['[Sources]', '[Files]'], ['#entry', '#edited'],
      ['DESIGN.md', '../DESIGN.md'], ['https://example.org', 'https://example.com'],
      ['`[README](README.md)`', '`[README](../README.md)`'], ['~~~\n[README](README.md)', '~~~\n[README](../README.md)']
    ]) {
      const changed = { ...docs, [file]: docs[file].replace(from, to) }
      assert.ok(validate(changed, { base }).some(e => e.file === file && e.message.includes('保留已有')), from)
    }
    const noIndex = { ...docs, [file]: docs[file].replace(index, '') }
    assert.ok(validate(noIndex, { base }).some(e => e.file === file && e.message.includes('历史 PR')))
  }
})

test('迁移后仍接受旧提交中实际存在的同语言工程记录永久链接，拒绝旧分支路径', () => {
  const previous = {}
  let links = prLinks(current, current)
  for (const lang of editions) {
    previous[lang.legacy] = record(lang, current)
    links = links.replace(lang.development, lang.legacy)
  }
  const docs = documents([extra, current, old])
  const body = links + '\n' + prLinks(extra)
  assert.deepEqual(validate(docs, { previous, body }), [])
  assert.deepEqual(validate(docs, { previous, body: prLinks(current, current) + '\n' + body }), [])
  for (const wrong of [
    links.replaceAll('/blob/' + current + '/', '/blob/' + pr.head.ref + '/'),
    links.replace(en.legacy, zh.legacy), links.replace(zh.legacy, zh.development),
    links.replaceAll('/blob/' + current + '/', '/blob/' + old + '/')
  ]) {
    assert.ok(validate(docs, { previous, body: wrong + '\n' + prLinks(extra) }).some(e => e.message.includes('PR 描述')))
  }
})

test('迁移时只更新英文变更日志的相对链接，旧远端提交仍按原文件名预检', () => {
  const base = {}
  const docs = documents()
  const snapshot = root + '/blob/' + 'a'.repeat(40) + '/CHANGELOG_en.md'
  const original = '[log](CHANGELOG_en.md#entry) · [snapshot](' + snapshot + ') · `CHANGELOG_en.md`'
  for (const lang of editions) {
    const entry = record(lang, old).replace('[README](../README.md)', original)
    base[lang.legacy] = entry
    const moved = entry.replace('(CHANGELOG_en.md#', '(../CHANGELOG_EN.md#')
    docs[lang.development] = docs[lang.development].replace(record(lang, old), moved)
  }
  assert.deepEqual(validate(docs, { base }), [])
  const previous = Object.fromEntries(Object.entries(docs).map(([file, text]) => [
    file.replace('CHANGELOG_EN.md', 'CHANGELOG_en.md'), text.replaceAll('CHANGELOG_EN.md', 'CHANGELOG_en.md')
  ]))
  assert.deepEqual(validate(previous, { base, previousHead: true }), [])
  assert.throws(() => validate(previous, { base }), /CHANGELOG_EN\.md/)
  rejects(zh.releases, 'CHANGELOG_EN.md', 'CHANGELOG_en.md', /页首/)
  rejects(en.development, '../CHANGELOG_EN.md', '../CHANGELOG_en.md', /页首/)
  for (const { development: file } of editions) {
    for (const [from, to] of [
      ['../CHANGELOG_EN.md#entry', '../CHANGELOG_en.md#entry'],
      [snapshot, snapshot.replace('_en', '_EN')], ['`CHANGELOG_en.md`', '`CHANGELOG_EN.md`']
    ]) {
      const changed = { ...docs, [file]: docs[file].replace(from, to) }
      assert.ok(validate(changed, { base }).some(e => e.file === file && e.message.includes('保留已有')))
    }
  }
})

test('旧 README 链接按原语种和章节迁移，留在首页的章节仍指向根目录', () => {
  const docs = documents()
  const base = {}
  const targets = [
    ['README.md', '仓库结构', 'README.md'],
    ['README_en.md', 'repository-structure', 'README_EN.md'],
    ['README.md', 'm1-分层图标实验', 'BUILDING.md'],
    ['README_en.md', 'm1-layered-icon-experiments', 'BUILDING_EN.md'],
    ['README.md', '从-web-原型迁移', 'USER_GUIDE.md'],
    ['README_en.md', 'editing-and-previewing', 'USER_GUIDE_EN.md'],
    ['README.md', '编辑与保存', '../README.md'],
    ['README_en.md', 'build-from-source', '../README_EN.md']
  ]
  for (const lang of editions) {
    const entry = moved => record(lang, old).replace('[README](../README.md)', targets.map(
      ([from, anchor, to]) => '[link](' + (moved ? to : from) + '#' + anchor + ')'
    ).join(' '))
    base[lang.legacy] = entry(false)
    docs[lang.development] = docs[lang.development].replace(record(lang, old), entry(true))
  }
  assert.deepEqual(validate(docs, { base }), [])
  const previous = Object.fromEntries(Object.entries(docs).map(([file, text]) => [
    file, text.replaceAll('../README_EN.md', '../README_en.md')
  ]))
  assert.deepEqual(validate(previous, { base, previousHead: true, readme: 'README_en.md' }), [])
  assert.throws(() => validate(previous, { base, readme: 'README_en.md' }), /README_EN\.md/)
  assert.ok(validate(previous, { base }).some(e => e.message.includes('保留已有')))
  for (const { development: file } of editions) {
    const changed = { ...docs, [file]: docs[file].replace('USER_GUIDE.md#', '../README.md#') }
    assert.ok(validate(changed, { base }).some(e => e.file === file && e.message.includes('保留已有')))
  }
})

test('新增工程记录必须连续置顶，不能删除、重排或改写旧记录', () => {
  for (const ids of [[old], [old, current], [current], [current, old, extra]]) {
    assert.ok(validate(documents(ids), { body: prLinks(current) + '\n' + prLinks(extra) }).length)
  }
  rejects(zh.development, record(zh, old), record(zh, old).replace('Tests passed.', 'Changed.'), /保留已有/)
})

test('拆分后继续保留历史 PR 索引及早期分支的替代链接', () => {
  const base = documents([old])
  const docs = documents()
  for (const lang of editions) {
    const file = lang.development
    const index = '[#2](' + root + '/pull/2) · [snapshot](' + root + '/blob/' + 'a'.repeat(40) + '/changelog.md#old)\n\n'
    for (const fixture of [docs, base]) fixture[file] = fixture[file].replace('## ', index + '## ')
  }
  assert.deepEqual(validate(docs, { base }), [])
  const file = en.development
  for (const path of ['/pull/2', '/changelog.md#old']) {
    const changed = { ...docs, [file]: docs[file].replace(path, path + '0') }
    assert.ok(validate(changed, { base }).some(e => e.file === file && e.message.includes('历史 PR')))
  }
})

test('两种语言均校验日期、标题、章节顺序和非空正文，忽略代码块内的伪标题和注释', () => {
  for (const lang of editions) {
    const [changes, verification] = lang.sections
    rejects(lang.development, '12-08', '02-30', /日期须有效/)
    rejects(lang.development, '### ' + changes, '### ' + verification, /顺序/)
    rejects(lang.development, '### ' + changes, 'Outside section\n\n### ' + changes, /三级标题下/)
    rejects(lang.development, 'Tests passed.', '<!-- TODO -->', /需要正文/)
    rejects(lang.development, '### ' + verification, '~~~\n### ' + verification + '\n~~~', /顺序/)
  }
  rejects(en.development, 'Check changes · ', '', /标题/)
  rejects(en.development, '12-08', '12-07', /提交 ID 和章节/)
  rejects(en.development, link(current), link(extra), /提交 ID 和章节/)
  rejects(en.development, record(en, current), '', /条目数量/)
})

test('工程记录可带双语迁移说明并使用引用式相对链接或目录链接', () => {
  const docs = documents()
  for (const lang of editions) {
    docs[lang.development] = docs[lang.development].replace('Tests passed.',
      'Tests passed.\n\n### ' + lang.sections[2] + '\n\nv1')
  }
  docs[zh.development] = docs[zh.development].replace('[README](../README.md)',
    '[文档][guide] · [设计](DESIGN.md#原生操作)\n\n[guide]: ../README.md#guide')
  docs[en.development] = docs[en.development].replace('../README.md', '../Sources/')
  assert.deepEqual(validate(docs), [])
  rejects(en.development, 'Tests passed.', 'Tests passed.\n\n### Compatibility and migration\n\nv1', /章节/)
})

test('两种语言的新增工作内容须链接已跟踪的仓库路径', () => {
  for (const lang of editions) {
    for (const path of ['README.md', '../../README.md', '../readme.md', 'Docs/DESIGN.md', 'https://example.org', '#anchor']) {
      rejects(lang.development, '../README.md', path, /仓库/)
    }
  }
})

test('标题仅链接短 ID，目标须为本仓库可追溯的完整提交', () => {
  for (const lang of editions) {
    const url = commit(current)
    rejects(lang.development, link(current), current, /请将标题/)
    rejects(lang.development, url, url.replace('owner/project', 'other/project'), /请将标题/)
    rejects(lang.development, url, root + '/commit/' + current, /请将标题/)
    rejects(lang.development, url, url.slice(0, -1) + '1', /请将标题/)
    rejects(lang.development, link(current), link('1234567'), /未能唯一定位/)
  }
})

test('两份工程记录的 PR 链接校验仓库、文件、版本和实际标题', () => {
  const links = prLinks(current).split('\n')
  for (const [i, lang] of editions.entries()) {
    const target = links[i]
    for (const wrong of ['', target.replace(lang.development, lang.releases), target.replace('codex/ci', 'main'),
      target.replace('owner/project', 'another/project'), target.replace(current, old), '`' + target + '`']) {
      const body = prLinks(current).replace(target, wrong)
      assert.ok(validate(documents(), { body }).some(e => e.file === lang.development && e.message.includes('PR 描述')))
    }
  }
  const body = prLinks(current).replace(anchor(zh, current), encodeURIComponent(anchor(zh, current)))
  assert.deepEqual(validate(documents(), { body }), [])
})

test('更新 PR 时先保留旧链接并补上新链接，远端与本地均可通过', () => {
  const previous = documents()
  const updated = documents([extra, current, old])
  const original = prLinks(current, current)
  const both = original + '\n' + prLinks(extra)
  assert.deepEqual(validate(previous, { body: original }), [])
  assert.equal(validate(updated, { body: original, previous }).length, 2)
  assert.deepEqual(validate(previous, { body: both }), [])
  assert.deepEqual(validate(updated, { body: both, previous }), [])
  assert.equal(validate(updated, { body: both.replaceAll('codex/ci', current), previous }).length, 2)
})

test('四份日志的页首需能切换语言和记录层次', () => {
  for (const lang of editions) {
    const other = lang === zh ? en : zh
    rejects(lang.releases, other.releases, other.development, /页首/)
    rejects(lang.development, posix.basename(other.development), other.development, /页首/)
    rejects(lang.releases, lang.development, other.development, /页首/)
    rejects(lang.development, '../' + lang.releases, lang.releases, /页首/)
  }
})

test('版本按数值倒序，可以在打标签前把未发布内容整理成新版', () => {
  const docs = documents()
  for (const lang of editions) {
    const file = lang.releases
    docs[file] = docs[file].replace('v1.0.10...main)\n\n', 'v1.0.11...main)\n\n' +
      release(lang, '1.0.11', '1.0.10', '2026-12-09', 12))
  }
  assert.ok(validate(docs).some(e => e.message.includes('构建号')))
  assert.deepEqual(validate(docs, { candidate: { tag: 'v1.0.11', build: '12' } }), [])
  rejects(zh.releases, '[1.0.10]', '[1.0.8]', /严格递减/)
  rejects(en.releases, '[1.0.10]', '[1.0.9]', /严格递减/)
  rejects(zh.releases, '12-09', '12-07', /发布日期/)
  rejects(en.releases, '12-09', '02-29', /日期须有效/)
  rejects(zh.releases, '2026-12-09', '2026/12/09', /正式版本标题/)
})

test('同版本重发须匹配待发布的更高构建，准备重发期间原记录仍然有效', () => {
  const candidate = { tag: 'v1.0.10', build: '12' }
  const docs = documents()
  assert.deepEqual(validate(docs, { candidate }), [])
  for (const { releases } of editions) docs[releases] = docs[releases].replace(' 11 · ', ' 12 · ')
  assert.deepEqual(validate(docs, { candidate }), [])
  assert.ok(validate(docs).some(e => e.message.includes('构建号')))
  for (const { releases } of editions) docs[releases] = docs[releases].replace(' 12 · ', ' 10 · ')
  assert.ok(validate(docs, { candidate: { ...candidate, build: '10' } }).some(e => e.message.includes('构建号')))
})

test('拒绝在两种语言中同时漏掉已打标签的版本或冒用测试包构建号', () => {
  const docs = documents()
  for (const lang of editions) {
    docs[lang.releases] = docs[lang.releases].replace(release(lang, '1.0.10', '1.0.9', '2026-12-09', 11), '')
      .replace('v1.0.10...main', 'v1.0.9...main')
  }
  assert.equal(validate(docs).filter(e => e.message.includes('缺少已发布版本 v1.0.10')).length, 2)
  rejects(en.releases, 'Build 11', 'Build 10', /构建号/)
  rejects(zh.releases, '构建 11', '构建 0', /构建号/)
})

test('未发布置顶，版本比较、首版源码、下载与工程记录链接指向各自的目标', () => {
  rejects(zh.releases, '[未发布]', '[下一版]', /首个二级标题/)
  rejects(en.releases, 'v1.0.10...main', 'v1.0.9...main', /首个二级标题/)
  rejects(zh.releases, 'v1.0.9...v1.0.10', 'v1.0.8...v1.0.10', /版本号应链接/)
  rejects(en.releases, '/tree/v1.0.9', '/tree/main', /版本号应链接/)
  rejects(zh.releases, '/releases/tag/v1.0.10', '/releases/latest', /发布页/)
  rejects(en.releases, en.development + '#', zh.development + '#', /工程记录标题/)
  rejects(zh.releases, zh.development + '#', zh.legacy + '#', /工程记录标题/)
  rejects(zh.releases, anchor(zh, old), 'missing', /工程记录标题/)
  rejects(en.releases, anchor(en, old), anchor(en, current), /中英文版本/)
})

test('发布后复核可另附一条工程记录，两种语言须指向同一项复核', () => {
  const docs = documents([extra, current, old])
  const validateBoth = input => validate(input, { body: prLinks(extra) + '\n' + prLinks(current) })
  const withReview = (lang, id) => docs[lang.releases].replace(anchor(lang, old) + ')',
    anchor(lang, old) + ') · [Review](' + lang.development + '#' + anchor(lang, id) + ')')
  const reviewed = { ...docs, [zh.releases]: withReview(zh, current), [en.releases]: withReview(en, current) }
  assert.deepEqual(validateBoth(reviewed), [])
  for (const other of [docs[en.releases], withReview(en, extra)]) {
    assert.ok(validateBoth({ ...reviewed, [en.releases]: other }).some(e => e.message.includes('中英文版本')))
  }
  for (const other of [withReview(en, old), withReview(en, 'missing'),
    withReview(en, current).replace('[Review](' + en.development, '[Review](' + zh.development)]) {
    assert.ok(validateBoth({ ...reviewed, [en.releases]: other }).some(e => e.message.includes('发布后复核')))
  }
})

test('未发布区允许增补和整理，各版本分类按顺序列出，省略无内容的分类', () => {
  const docs = documents()
  for (const lang of editions) {
    const list = lang.categories.map(category => '### ' + category + '\n\n- Change\n\n').join('')
    docs[lang.releases] = docs[lang.releases].replace('...main)\n\n', '...main)\n\n' + list)
  }
  assert.deepEqual(validate(docs), [])
  rejects(zh.releases, '...main)\n\n', '...main)\n\n- 待分类\n\n', /对应分类/)
  rejects(zh.releases, '### 新增', '### 其他', /变更分类/)
  rejects(en.releases, '### Added', '### Fixed\n\n- Change\n\n### Added', /变更分类/)
  rejects(zh.releases, '### 新增', '### 新增\n\n- 变化\n\n### 新增', /变更分类/)
  rejects(en.releases, '- Item', 'No list', /无序列表/)
  rejects(zh.releases, '- Item', '- <!-- TODO -->', /不能为空/)
  rejects(zh.releases, '- Item', '', /无序列表/)
  rejects(en.releases, '### Added\n\n- Item', '', /至少一项/)
})

test('双语版本日期、分类及条目数量须对应', () => {
  rejects(en.releases, '2026-12-09', '2026-12-10', /中英文版本/)
  rejects(en.releases, '### Added', '### Fixed', /中英文版本/)
  rejects(en.releases, '- Item', '- Item\n- Another', /条目数/)
  rejects(en.releases, '...main)\n\n', '...main)\n\n### Fixed\n\n- Change\n\n', /条目数/)
})
