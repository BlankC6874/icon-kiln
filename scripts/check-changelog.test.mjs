import assert from 'node:assert/strict'
import { test } from 'node:test'
import { check, prLinkResolver } from './check-changelog.mjs'

const title = '2026-12-08 · 校验变更'
const anchor = '2026-12-08--校验变更'
const entry = `## ${title}

### 工作内容

参见[说明][guide]。

### 验证

在测试仓库运行检查，通过两项断言。

[guide]: ./README.md
`
const old = '## 2026-12-07 · 原条目\n'
const header = '# 变更日志\n\n'
const repo = { full_name: 'owner/project' }
const pr = { head: { repo, sha: 'abcdef012', ref: 'codex/ci' }, base: { repo, sha: '012345678', ref: 'main' } }
const url = 'https://github.com/owner/project/blob/codex/ci/CHANGELOG.md#' + anchor
function validate(current = entry + old, body = '[记录](' + url + ')') {
  const resolveAnchor = prLinkResolver(pr, ref => ref === pr.head.sha || ref === 'abcdef0' ? current : old)
  return check({ base: header + old, current: header + current, body, files: new Set(['README.md']), resolveAnchor })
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
