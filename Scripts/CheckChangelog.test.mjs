import assert from 'node:assert/strict'
import { test } from 'node:test'
import { check, prLinkResolver } from './CheckChangelog.mjs'

function resolveCommitUrl(id) {
  if (['abcdef0', 'abcdef1', '0123456'].includes(id)) return 'https://github.com/owner/project/commit/' + id.padEnd(40, '0')
}
const link = id => '[' + id + '](' + resolveCommitUrl(id) + ')'
const title = '2026-12-08 · 校验变更 · ' + link('abcdef0')
const anchor = '2026-12-08--校验变更--abcdef0'
const entry = `## ${title}

### 工作内容

参见[说明][guide]。

### 验证

在测试仓库运行检查，通过两项断言。

[guide]: ./README.md
`
const old = '## 2026-12-07 · 原条目 · ' + link('0123456') + '\n'
const header = '# 变更日志\n\n'
const repo = { full_name: 'owner/project' }
const pr = { head: { repo, sha: 'abcdef012', ref: 'codex/ci' }, base: { repo, sha: '012345678', ref: 'main' } }
const url = 'https://github.com/owner/project/blob/codex/ci/CHANGELOG.md#' + anchor
function validate(current = entry + old, body = '[记录](' + url + ')', english = current, base = old) {
  const resolveAnchor = prLinkResolver(pr, ref => ref === pr.head.sha || ref === 'abcdef0' ? current : old)
  return check({
    base: header + base, current: header + current, english, body,
    files: new Set(['README.md']), resolveAnchor, resolveCommitUrl
  })
}
test('接受相对链接、中文锚点和已有记录的提交链接', () => {
  assert.deepEqual(validate(), [])
  assert.deepEqual(validate(undefined, '<' + url.replace('codex/ci', 'abcdef0') + '>'), [])
  assert.deepEqual(validate(entry + '\n### 兼容与迁移\n\n旧配置仍可读取。\n' + old), [])
})
test('要求顶部新增条目和有效日期', () => {
  for (const doc of [old, old + entry, entry.replace('12-08', '02-30') + old, entry.replace(' · 校验变更', '') + old]) {
    assert.ok(validate(doc).length)
  }
})
test('要求有序且非空的章节，忽略注释和代码块里的伪标题', () => {
  for (const doc of [entry.replace('### 工作内容', '### 验证'), entry.replace('在测试仓库运行检查，通过两项断言。', '<!-- todo -->'), entry.replace('### 验证', '```\n### 验证\n```')]) {
    assert.ok(validate(doc + old).length)
  }
})
test('工作内容需链接仓库内文件，PR 需链接包含本条记录的版本', () => {
  for (const path of ['missing.md', '../README.md', 'https://example.org']) {
    assert.ok(validate(entry.replace('./README.md', path) + old).length)
  }
  for (const target of [url.replace('CHANGELOG.md', 'changelog.md'), url.replace('codex/ci', 'main'), url.replace('owner/project', 'other/project'), url + '旧', '`' + url + '`']) {
    assert.ok(validate(undefined, target).length)
  }
})

test('补齐旧标题的提交 ID 或链接不会把历史条目当作新增', () => {
  for (const base of [old.replace(' · ' + link('0123456'), ''), old.replace(link('0123456'), '0123456')]) {
    assert.deepEqual(validate(entry + old, undefined, entry + old, base), [])
  }
})
test('双语标题末尾的 ID 必须链接到本仓库的完整提交，保留原锚点', () => {
  const target = resolveCommitUrl('abcdef0')
  const current = entry + old
  for (const broken of [
    entry.replace(link('abcdef0'), 'abcdef0'),
    entry.replace(title, '[2026-12-08 · 校验变更 · abcdef0](' + target + ')'),
    entry.replace(target, target.replace('owner/project', 'other/project')),
    entry.replace(target, 'https://github.com/owner/project/commit/abcdef0'),
    entry.replace(target, target.slice(0, -1) + '1')
  ]) {
    assert.deepEqual(validate(broken + old, undefined, current).map(e => e.file), ['CHANGELOG.md'])
    assert.deepEqual(validate(current, undefined, broken + old).map(e => e.file), ['CHANGELOG_en.md'])
  }
})
test('要求中英文标题包含同一日期和可追溯的提交 ID', () => {
  const translation = (entry + old).replace('校验变更', 'Check changes')
  assert.deepEqual(validate(entry + old, undefined, translation), [])
  for (const english of [translation.replace(' · ' + link('abcdef0'), ''), translation.replace(link('abcdef0'), link('0123456')),
    translation.replace('12-08', '12-07'), translation.replace(old, '')]) {
    assert.ok(validate(entry + old, undefined, english).some(e => e.file === 'CHANGELOG_en.md'))
  }
  assert.ok(validate(entry.replace('abcdef0', '1234567') + old).some(e => e.message.includes('未能唯一定位')))
})

test('追加条目时先保留旧链接并补新链接，编辑描述和推送提交都能通过', () => {
  const next = entry.replace('校验变更', '更新预览').replace(link('abcdef0'), link('abcdef1'))
  const previous = entry + old
  const updated = next + previous
  const original = '[旧条目](' + url.replace('codex/ci', 'abcdef0') + ')'
  const extra = '[新条目](' + url.replace(anchor, '2026-12-08--更新预览--abcdef1') + ')'
  const both = original + ' ' + extra
  function verify(doc, body) {
    return check({
      base: old, current: doc, english: doc, files: new Set(['README.md']), body,
      resolveAnchor: prLinkResolver(pr, ref => ref === pr.head.sha ? doc : previous),
      resolveCommitUrl
    })
  }
  assert.deepEqual(verify(previous, original), [])
  assert.deepEqual(verify(updated, original).map(e => e.message),
    ['请在 PR 描述中链接 CHANGELOG.md#2026-12-08--更新预览--abcdef1。'])
  assert.ok(verify(previous, extra).some(e => e.message.includes(anchor)))
  assert.deepEqual(verify(previous, both), [])
  assert.deepEqual(verify(updated, both), [])
})

test('推送前按英文标题和文件名核对英文链接', () => {
  const current = entry + old
  const english = current.replace('校验变更', 'Check changes')
  const target = url.replace('CHANGELOG.md', 'CHANGELOG_en.md').replace('校验变更', 'check-changes')
  function verify(link) {
    return check({
      base: old, current, english, files: new Set(['README.md']), body: '[中文](' + url + ') ' + link,
      resolveAnchor: prLinkResolver(pr, () => current),
      resolveEnglishAnchor: prLinkResolver(pr, () => english, 'CHANGELOG_en.md'),
      resolveCommitUrl
    })
  }
  assert.deepEqual(verify('[English](' + target + ')'), [])
  for (const link of ['', target.replace('_en.md', '.md'), target.replace('check-changes', '校验变更')]) {
    assert.deepEqual(verify(link).map(e => e.file), ['CHANGELOG_en.md'])
  }
})
