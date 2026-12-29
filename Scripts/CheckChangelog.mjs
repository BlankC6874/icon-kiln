import { execFileSync } from 'node:child_process'
import { readFileSync } from 'node:fs'
import { pathToFileURL } from 'node:url'
import { parseArgs } from 'node:util'
import { checkLogs, decode, editions, parseLog } from './Changelog.mjs'

const git = (...args) => execFileSync('git', args, { encoding: 'utf8', stdio: ['ignore', 'pipe', 'pipe'] })
const repositoryName = 'BlankC6874/icon-kiln'

// A permalink to an earlier revision is valid only if that revision contains the entry.
export function prLinkResolver(pr, readRevision, file = editions[0].development) {
  const cache = new Map()
  const legacy = editions.find(edition => edition.development === file)?.legacy
  return (href, entry) => {
    let url
    try { url = new URL(href) } catch { return false }
    if (url.origin !== 'https://github.com' || decode(url.hash.slice(1)) !== entry.anchor) return false
    const match = /^\/([^/]+\/[^/]+)\/blob\/(.+)$/.exec(decode(url.pathname))
    if (!match) return false
    const [, repo, target] = match
    const path = [file, legacy].find(name => name && target.endsWith('/' + name))
    if (!path) return false
    const ref = target.slice(0, -path.length - 1)
    const permalink = /^[a-f\d]{7,40}$/i.test(ref)
    if (path !== file && !permalink) return false
    const sameRepo = name => repo.toLowerCase() === name?.toLowerCase()
    let revision
    if (sameRepo(pr.head.repo?.full_name) && ref === pr.head.ref) revision = pr.head.sha
    else if (sameRepo(pr.base.repo.full_name) && ref === pr.base.ref) revision = pr.base.sha
    else if ((sameRepo(pr.base.repo.full_name) || sameRepo(pr.head.repo?.full_name)) && permalink) revision = ref
    if (!revision) return false
    const key = revision + ':' + path
    if (!cache.has(key)) {
      const doc = readRevision(revision, path)
      cache.set(key, new Map(parseLog(doc).entries.map(e => [e.anchor, e.title])))
    }
    return cache.get(key).get(entry.anchor) === entry.title
  }
}

function appVersion(plist) {
  const version = /<key>CFBundleShortVersionString<\/key>\s*<string>(\d+\.\d+\.\d+)<\/string>/.exec(plist)?.[1]
  const build = /<key>CFBundleVersion<\/key>\s*<string>(\d+)<\/string>/.exec(plist)?.[1]
  if (!version || !build) throw new Error('无法读取 macos/Info.plist 中的版本号或构建号。')
  return { tag: 'v' + version, build }
}

// Only tags reachable from this revision count. A release PR may precede its tag.
function releaseBuilds(head) {
  const builds = new Map()
  for (const tag of git('tag', '--merged', head, '--list', 'v*').split('\n')) {
    if (!/^v\d+\.\d+\.\d+$/.test(tag)) continue
    const app = appVersion(git('show', tag + ':macos/Info.plist'))
    if (app.tag !== tag) throw new Error(tag + ' 与 macos/Info.plist 中的版本号不符。')
    builds.set(tag, app.build)
  }
  return builds
}

// Only a PR update may read an older layout for the remote head. Check the Git
// spelling explicitly even on a case-insensitive working volume.
export function logLayout(files, previousHead = false) {
  if (!files.has('README_EN.md') && !(previousHead && files.has('README_en.md'))) {
    throw new Error('Git 中缺少英文首页或文件名大小写不符：README_EN.md')
  }
  const atRoot = previousHead && editions.every(e => !files.has(e.development) && files.has(e.legacy))
  return editions.map(edition => {
    const development = atRoot ? edition.legacy : edition.development
    const releases = previousHead && !files.has(edition.releases) && files.has(edition.legacyReleases)
      ? edition.legacyReleases : edition.releases
    for (const file of [development, releases]) {
      if (!files.has(file)) throw new Error('Git 中缺少日志文件或文件名大小写不符：' + file)
    }
    return { ...edition, development, releases }
  })
}

function checkRevision(pr, previousHead = false) {
  const head = pr?.head.sha ?? 'HEAD'
  const repository = pr?.base.repo.full_name ?? repositoryName
  const read = file => pr ? git('show', head + ':' + file) : readFileSync(file, 'utf8')
  const documents = {}
  const base = pr && {}
  const parent = pr && git('merge-base', pr.base.sha, head).trim()
  const tree = revision => git('ls-tree', '-rz', '--name-only', revision)
  const baseFiles = pr && new Set(tree(parent).split('\0'))
  const files = new Set((pr ? tree(head) : git('ls-files', '-z')).split('\0').filter(Boolean))
  const layout = logLayout(files, previousHead)
  const resolvers = new Map()
  for (const { development, legacy, releases, legacyReleases } of layout) {
    for (const file of [development, releases]) {
      documents[file] = read(file)
    }
    if (!pr) continue
    const previous = [development, legacy, releases, legacyReleases].find(path => baseFiles.has(path))
    if (!previous) throw new Error('无法从合并基准读取工程记录：' + development)
    base[previous === legacyReleases ? releases : previous] = git('show', parent + ':' + previous)
    resolvers.set(development, prLinkResolver(pr, (revision, path) => {
      try {
        // A future local commit cannot satisfy the remote PR's links.
        git('merge-base', '--is-ancestor', revision, head)
        return git('show', revision + ':' + path)
      } catch { return '' }
    }, development))
  }
  const commits = git('rev-list', head).trim().split('\n')
  return checkLogs({
    documents, base, repository, files, layout,
    taggedBuilds: releaseBuilds(head),
    candidate: appVersion(read('macos/Info.plist')),
    body: pr?.body,
    resolveCommitUrl: id => {
      const matches = commits.filter(sha => sha.startsWith(id))
      if (matches.length === 1) return 'https://github.com/' + repository + '/commit/' + matches[0]
    },
    resolveAnchor: (file, href, entry) => resolvers.get(file)(href, entry)
  })
}

function preflightUpdate(number, draft) {
  if (!/^[1-9]\d*$/.test(number)) throw new Error('请用 --pr 指定要更新的 PR 编号。')
  const pr = JSON.parse(execFileSync('gh', ['api', 'repos/{owner}/{repo}/pulls/' + number], { encoding: 'utf8' }))
  if (pr.state !== 'open' || pr.head.ref !== git('branch', '--show-current').trim()) {
    throw new Error('请在该开放 PR 的功能分支上运行预检。')
  }
  if (draft !== undefined) pr.body = readFileSync(draft, 'utf8')
  const head = git('rev-parse', 'HEAD').trim()
  const revisions = new Set([pr.head.sha, head])
  for (const sha of revisions) {
    const errors = checkRevision({ ...pr, head: { ...pr.head, sha } }, sha !== head)
    for (const { file, line, message } of errors) {
      console.error(sha.slice(0, 7) + ' ' + file + ':' + line + ' ' + message)
    }
    if (errors.length) process.exitCode = 1
  }
  if (!process.exitCode) console.log(draft === undefined
    ? 'GitHub 上的 PR 描述已通过远端和本地提交的双语日志检查。'
    : '候选描述通过双语日志检查。更新 GitHub 描述后，去掉 --draft 参数重新检查。')
}

function checkEvent({ local, draft }) {
  let pr
  if (draft !== undefined) {
    const repo = { full_name: repositoryName }
    pr = {
      base: { repo, ref: 'main', sha: git('rev-parse', 'origin/main').trim() },
      head: { repo, ref: git('branch', '--show-current').trim(), sha: git('rev-parse', 'HEAD').trim() },
      body: readFileSync(draft, 'utf8')
    }
  } else if (!local) {
    pr = JSON.parse(readFileSync(process.env.GITHUB_EVENT_PATH, 'utf8')).pull_request
    if (!pr) throw new Error('缺少 PR 事件。检查工作区请使用 --local。')
  }
  const errors = checkRevision(pr)
  for (const { file, line, message } of errors) {
    console.error('::error file=' + file + ',line=' + line + '::' + message.replaceAll('%', '%25').replaceAll('\n', '%0A').replaceAll('\r', '%0D'))
  }
  if (errors.length) process.exitCode = 1
  else console.log(local ? 'Bilingual release and development logs verified.'
    : 'Bilingual release and development logs, repository paths and PR links verified.')
}

if (process.argv[1] && import.meta.url === pathToFileURL(process.argv[1]).href) {
  const { values } = parseArgs({ options: {
    local: { type: 'boolean' }, pr: { type: 'string' }, draft: { type: 'string' }
  } })
  if (values.local && (values.pr !== undefined || values.draft !== undefined)) {
    throw new Error('--local 只检查工作区，不能与 --pr 或 --draft 一起使用。')
  }
  if (values.pr !== undefined) preflightUpdate(values.pr, values.draft)
  else checkEvent(values)
}
