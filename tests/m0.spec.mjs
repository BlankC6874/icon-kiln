import { test, expect } from '@playwright/test'
import { readFile } from 'node:fs/promises'
import { PNG } from 'pngjs'

// Original 256 × 128 sample. Transparent left, translucent middle, opaque right.
function sample() {
  const png = new PNG({ width: 256, height: 128 })
  for (let y = 0; y < png.height; y++) {
    for (let x = 0; x < png.width; x++) {
      const i = (y * png.width + x) * 4
      png.data.set([42, 128, 92, x < 64 ? 0 : x < 160 ? 128 : 255], i)
    }
  }
  return PNG.sync.write(png)
}

test('网页上传、下载、会话隔离和立即删除', async ({ page, browser, baseURL }, testInfo) => {
  const png = sample()
  await page.goto('/')
  await page.getByLabel('选择 PNG 图片').setInputFiles({ name: 'sample.png', mimeType: 'image/png', buffer: png })
  await page.getByLabel('输出尺寸').selectOption('128')
  await page.getByRole('button', { name: '上传并缩放' }).click()
  const preview = page.getByRole('img')
  await expect.poll(() => preview.evaluate(img => img.naturalWidth)).toBe(128)
  const path = await preview.getAttribute('src')
  const link = page.getByRole('link', { name: '下载 PNG' })
  const url = await link.getAttribute('href')
  const downloaded = page.waitForEvent('download')
  await link.click()
  const file = await downloaded
  expect(file.suggestedFilename()).toBe('icon-128.png')
  const destination = testInfo.outputPath('icon-128.png')
  await file.saveAs(destination)
  const bytes = await readFile(destination)
  expect(bytes.equals(await (await page.request.get(path)).body())).toBe(true)
  const decoded = PNG.sync.read(bytes)
  expect([decoded.width, decoded.height, decoded.alpha]).toEqual([128, 128, true])
  const alpha = (x, y) => decoded.data[(y * decoded.width + x) * 4 + 3]
  expect([alpha(64, 8), alpha(8, 64), alpha(64, 64), alpha(100, 64)]).toEqual([0, 0, 128, 255])
  expect(await page.evaluate(() => document.documentElement.scrollWidth <= innerWidth)).toBe(true)

  const other = await browser.newContext({ baseURL })
  try {
    const own = await other.request.post('/api/images?size=64', { data: png, headers: { 'Content-Type': 'image/png' } })
    expect(own.status()).toBe(201)
    const { path: ownPath } = await own.json()
    expect((await other.request.get(ownPath)).status()).toBe(200)
    expect((await other.request.get(path)).status()).toBe(404)
    expect((await other.request.get(url)).status()).toBe(404)
    expect((await other.request.delete(path)).status()).toBe(404)
    expect((await other.request.delete(ownPath)).status()).toBe(204)
  } finally {
    await other.close()
  }

  // Replay the original credential after deletion to check server-side revocation.
  const [cookie] = await page.context().cookies(new URL(url, baseURL).href)
  await page.reload()
  await page.getByRole('button', { name: '立即删除' }).click()
  await expect(page.getByRole('status')).toHaveText('文件已删除。')
  for (const target of [path, url]) {
    expect((await page.request.get(target, { headers: { Cookie: cookie.name + '=' + cookie.value } })).status()).toBe(404)
  }
})

test('界面显示伪装 PNG 和损坏 PNG 的服务端错误', async ({ page }) => {
  await page.goto('/')
  for (const [buffer, status, message] of [
    [Buffer.from('invalid'), 415, '文件内容不是 PNG，请重新选择图片。'],
    [sample().subarray(0, 40), 422, 'PNG 解码失败，请重新导出完整的 PNG 图片。']
  ]) {
    await page.getByLabel('选择 PNG 图片').setInputFiles({ name: 'broken.png', mimeType: 'image/png', buffer })
    const reply = page.waitForResponse(r => r.url().includes('/api/images?size='))
    await page.getByRole('button', { name: '上传并缩放' }).click()
    expect((await reply).status()).toBe(status)
    await expect(page.getByRole('status')).toHaveText(message)
    await expect(page.getByRole('link', { name: '下载 PNG' })).toHaveCount(0)
  }
})
