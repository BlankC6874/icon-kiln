import { execFileSync } from 'node:child_process'
import { readFileSync } from 'node:fs'
import { pathToFileURL } from 'node:url'
import { parseArgs } from 'node:util'
import { checkLogs, decode, editions, parseLog } from './Changelog.mjs'

const git = (...args) => execFileSync('git', args, { encoding: 'utf8', stdio: ['ignore', 'pipe', 'pipe'] })
const repositoryName = 'BlankC6874/icon-kiln'

// A permalink to an earlier revision is valid only if that revision contains the entry.
export function prLinkResolver(pr, readRevision, file = 'development-log.md') {
  const cache = new Map()
  return (href, entry) => {
    let url
    try { url = new URL(href) } catch { return false }
    if (url.origin !== 'https://github.com' || decode(url.hash.slice(1)) !== entry.anchor) return false
    const match = /^\/([^/]+\/[^/]+)\/blob\/(.+)\/(development-log(?:_en)?\.md)$/.exec(decode(url.pathname))
    if (!match || match[3] !== file) return false
    const [, repo, ref] = match
    const sameRepo = name => repo.toLowerCase() === name?.toLowerCase()
    let revision
    if (sameRepo(pr.head.repo?.full_name) && ref === pr.head.ref) revision = pr.head.sha
    else if (sameRepo(pr.base.repo.full_name) && ref === pr.base.ref) revision = pr.base.sha
    else if ((sameRepo(pr.base.repo.full_name) || sameRepo(pr.head.repo?.full_name)) && /^[a-f\d]{7,40}$/i.test(ref)) revision = ref
    if (!revision) return false
    if (!cache.has(revision)) {
      const doc = readRevision(revision)
      cache.set(revision, new Map(parseLog(doc).entries.map(e => [e.anchor, e.title])))
    }
    return cache.get(revision).get(entry.anchor) === entry.title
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

function checkRevision(pr) {
  const head = pr?.head.sha ?? 'HEAD'
  const repository = pr?.base.repo.full_name ?? repositoryName
  const read = file => pr ? git('show', head + ':' + file) : readFileSync(file, 'utf8')
  const documents = {}
  const base = pr && {}
  const parent = pr && git('merge-base', pr.base.sha, head).trim()
  const baseFiles = pr && new Set(git('ls-tree', '--name-only', parent).split('\n'))
  const files = pr ? git('ls-tree', '-rz', '--name-only', head) : git('ls-files', '-z')
  const resolvers = new Map()
  for (const { development, releases } of editions) {
    for (const file of [development, releases]) {
      documents[file] = read(file)
    }
    if (!pr) continue
    const previous = baseFiles.has(development) ? development : releases
    base[previous] = git('show', parent + ':' + previous)
    resolvers.set(development, prLinkResolver(pr, revision => {
      try {
        // A future local commit cannot satisfy the remote PR's links.
        git('merge-base', '--is-ancestor', revision, head)
        return git('show', revision + ':' + development)
      } catch { return '' }
    }, development))
  }
  const commits = git('rev-list', head).trim().split('\n')
  return checkLogs({
    documents, base, repository,
    files: new Set(files.split('\0').filter(Boolean)),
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
    const errors = checkRevision({ ...pr, head: { ...pr.head, sha } })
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
