import assert from 'node:assert/strict'
import { test } from 'node:test'
import { checkDocs } from './CheckDocs.mjs'

function check(...lines) {
  const documents = {
    'README.md': '# Icon Kiln',
    'Docs/README.md': '# 使用说明',
    'Docs/项目 记录.md': '## **安装** `App`\n\n## 安装 App\n\n<a name="旧版"></a>',
    'Docs/Guide.md': lines.join('\n')
  }
  return checkDocs(documents, [...Object.keys(documents), 'Docs/Images/A #1.png', 'Sources/App.swift'])
}

test('resolves relative, root and reference links, image names, queries and directory READMEs', () => {
  assert.deepEqual(check(
    '[root](/#icon-kiln) [guide](./#使用说明) [docs](/Docs) [source](../Sources/)',
    '[project][entry] ![preview](Images/A%20%231.png?raw=true)',
    '[duplicate](<项目 记录.md#安装-app-1>) [alias](项目%20记录.md#旧版)',
    '',
    '[entry]: /Docs/%E9%A1%B9%E7%9B%AE%20记录.md?plain=1#%E5%AE%89%E8%A3%85-app'
  ), { references: 8, errors: [] })
})

test('checks block and inline HTML attributes, explicit IDs and linked images', () => {
  const { references, errors } = check(
    '<p id="top"><A HREF="../README.md"><img src="Images/A %231.png"></A></p>',
    '',
    'See <a href=#top>top</a> and <img src=missing.png>.',
    '',
    '<div><a href=missing.md><img',
    '  src=also-missing.png></a></div>'
  )
  assert.equal(references, 6)
  assert.deepEqual(errors.map(e => [e.file, e.line]), [
    ['Docs/Guide.md', 3], ['Docs/Guide.md', 5], ['Docs/Guide.md', 6]
  ])
})

test('rejects stale paths, case mismatches, escapes and folders used as images', () => {
  const { errors } = check('[old](../DESIGN.md)', '![case](images/A%20%231.png)',
    '[folder](/sources/) [outside](../../README.md)', '![folder](Images/)')
  assert.deepEqual(errors.map(e => e.line), [1, 2, 3, 3, 4])
  assert.match(errors[1].message, /Docs\/images\/A #1\.png/)
})

test('checks every anchor in the intended file, including self links and tables', () => {
  const { errors } = check('# Local', '', '[valid](#local) [typo](#Local)', '',
    '| Section |', '| --- |', '| [wrong page](../README.md#local) |',
    '', '[stale](项目%20记录.md#安装-app-2) [bad](#%FF)')
  assert.deepEqual(errors.map(e => e.line), [3, 7, 9, 9])
  assert.match(errors[1].message, /README\.md#local/)
  assert.match(errors[3].message, /encoding/)
})

test('skips external URLs, code, comments and text resembling attributes', () => {
  assert.deepEqual(check(
    '[site](https://example.org/) [mail](mailto:name@example.org) ![remote](//example.org/img)',
    '`[example](gone.md)`',
    '',
    '~~~html', '<img src="missing.png">', '~~~',
    '',
    '<!-- <a href="gone.md"> -->',
    '',
    '<p data-src="missing.png" title="button href=gone.md">Label</p>'
  ), { references: 0, errors: [] })
})
