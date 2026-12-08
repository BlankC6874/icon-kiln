import { defineConfig } from '@playwright/test'

const port = 4173
const baseURL = 'http://127.0.0.1:' + port

export default defineConfig({
  testDir: './tests',
  workers: 1,
  use: {
    baseURL,
    browserName: 'chromium',
    channel: process.env.PLAYWRIGHT_CHANNEL,
    viewport: { width: 390, height: 844 }
  },
  webServer: {
    command: 'node server.ts',
    env: { HOST: '127.0.0.1', PORT: String(port), FILE_TTL_SECONDS: '60' },
    url: baseURL + '/api/config',
    reuseExistingServer: false
  }
})
