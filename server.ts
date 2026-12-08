import express from 'express'
import type { ErrorRequestHandler } from 'express'
import { randomBytes, randomUUID } from 'node:crypto'
import { fileURLToPath } from 'node:url'
import sharp from 'sharp'

const app = express()
const maxBytes = 8 * 1024 * 1024
const maxPixels = 16_000_000
const sizes = [64, 128, 256, 512, 1024]
const ttlSeconds = Number(process.env.FILE_TTL_SECONDS ?? 3600)
if (!Number.isSafeInteger(ttlSeconds) || ttlSeconds < 1 || ttlSeconds > 86400) {
  throw new Error('FILE_TTL_SECONDS must be an integer between 1 and 86400')
}

interface Result {
  png: Buffer
  owner: string
  size: number
  expiresAt: number
}
const results = new Map<string, Result>()
let processing = 0
function sweep() {
  for (const [id, result] of results) {
    if (result.expiresAt <= Date.now()) results.delete(id)
  }
}
setInterval(sweep, 1000).unref()
sharp.cache(false)
sharp.concurrency(2)
app.disable('x-powered-by')
app.use('/api', (_req, res, next) => {
  res.set({ 'Cache-Control': 'private, no-store', 'X-Content-Type-Options': 'nosniff' })
  next()
})
app.get('/api/health', (_req, res) => {
  res.json({ status: 'ok', revision: process.env.RENDER_GIT_COMMIT ?? null })
})
app.get('/api/config', (_req, res) => {
  res.json({ maxBytes, maxPixels, sizes, ttlSeconds })
})

// Reserve capacity before the body parser buffers the image. Keep the slot until
// native rendering ends, even if the client disconnects during rendering.
app.post('/api/images', (req, res, next) => {
  const size = Number(req.query.size)
  if (!sizes.includes(size)) return res.status(400).json({ error: '请选择列表中的输出尺寸。' })
  if (!req.is('image/png')) return res.status(415).json({ error: '请选择 PNG 图片。' })
  sweep()
  if (processing >= 2 || results.size + processing >= 32) {
    return res.status(429).json({ error: '服务容量已满，请稍后重试。' })
  }

  processing++
  express.raw({ type: 'image/png', limit: maxBytes, inflate: false })(req, res, async (err) => {
    try {
      if (err) return next(err)
      const input = req.body
      const signature = Buffer.from('89504e470d0a1a0a', 'hex')
      if (!Buffer.isBuffer(input) || !input.subarray(0, 8).equals(signature)) {
        return res.status(415).json({ error: '文件内容不是 PNG，请重新选择图片。' })
      }
      if (input.length >= 24 && input.readUInt32BE(16) * input.readUInt32BE(20) > maxPixels) {
        return res.status(413).json({ error: '图片超过 1600 万像素，请缩小原图后重试。' })
      }
      const image = sharp(input, { limitInputPixels: maxPixels, failOn: 'warning' })
      const png = await image.resize(size, size, {
        fit: 'contain', background: { r: 0, g: 0, b: 0, alpha: 0 }
      }).ensureAlpha().png().toBuffer()
      if (res.destroyed) return
      const id = randomUUID()
      const owner = randomBytes(32).toString('hex')
      const expiresAt = Date.now() + ttlSeconds * 1000
      const path = '/api/images/' + id
      results.set(id, { png, owner, size, expiresAt })
      res.cookie('owner', owner, { path, httpOnly: true, sameSite: 'strict', secure: process.env.RENDER === 'true' || req.secure, maxAge: ttlSeconds * 1000 })
      res.status(201).json({ path, size, expiresAt })
    } catch {
      res.status(422).json({ error: 'PNG 解码失败，请重新导出完整的 PNG 图片。' })
    } finally {
      processing--
    }
  })
})

app.all('/api/images/:id', (req, res) => {
  const result = results.get(req.params.id)
  const cookies = (req.headers.cookie ?? '').split(/;\s*/)
  if (!result || result.expiresAt <= Date.now() || !cookies.includes('owner=' + result.owner)) {
    return res.status(404).json({ error: '文件已失效或属于其他会话，请重新上传。' })
  }
  if (req.method === 'DELETE') {
    results.delete(req.params.id)
    res.clearCookie('owner', { path: req.path })
    return res.sendStatus(204)
  }
  if (req.method !== 'GET' && req.method !== 'HEAD') return res.sendStatus(405)
  if (req.query.download === '1') res.attachment('icon-' + result.size + '.png')
  res.type('png').send(result.png)
})
const onError: ErrorRequestHandler = (err, _req, res, _next) => {
  if (err.type === 'entity.too.large') return res.status(413).json({ error: '文件超过 8 MiB，请选择较小的 PNG。' })
  res.status(400).json({ error: '上传未完成，请重新选择 PNG 并重试。' })
}
app.use(onError)
app.use(express.static(fileURLToPath(new URL('./dist', import.meta.url))))
const host = process.env.HOST ?? '127.0.0.1'
const port = Number(process.env.PORT ?? 3000)
app.listen(port, host, () => console.log('Icon Kiln listening on http://' + host + ':' + port))
