#!/usr/bin/env bash
set -euo pipefail

PROJECT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
cd "$PROJECT_DIR"
: "${CAPTURE_URL:?Set CAPTURE_URL to the exact preview URL}"
: "${CAPTURE_DIR:?Set CAPTURE_DIR to the evidence output directory}"
run_timed() { /usr/bin/time -p "$@"; }
run_timed mkdir -p "$CAPTURE_DIR"
run_timed node --input-type=module <<'NODE'
import { createRequire } from 'node:module'
import { readFileSync } from 'node:fs'
import { join } from 'node:path'

const runtime = join(process.env.HOME, '.local/share/omgithub-playwright')
const require = createRequire(join(runtime, 'package.json'))
const { chromium } = require('playwright')
const config = JSON.parse(readFileSync(join(runtime, process.platform === 'darwin' ? 'metal.json' : 'linux.json'), 'utf8'))
const url = process.env.CAPTURE_URL
const output = process.env.CAPTURE_DIR
let browser
let exitCode = 0
const temporary = error => Object.assign(error, { exitCode: 75 })
try {
  browser = await chromium.launch({ ...config.browser.launchOptions, headless: true, timeout: 30000 }).catch(error => { throw temporary(error) })
  for (const [name, width, height, isMobile] of [['desktop', 1280, 900, false], ['mobile', 390, 844, true]]) {
    const page = await browser.newPage({ viewport: { width, height }, deviceScaleFactor: 1, isMobile }).catch(error => { throw temporary(error) })
    const defects = []
    page.on('pageerror', error => defects.push(`JavaScript error: ${error.message}`))
    page.on('response', response => {
      if (response.status() >= 400 && new URL(response.url()).origin === new URL(url).origin) defects.push(`HTTP ${response.status()}: ${response.url()}`)
    })
    let response
    try { response = await page.goto(url, { waitUntil: 'networkidle', timeout: 45000 }) }
    catch (error) { await page.close().catch(() => {}); throw temporary(error) }
    if (!response?.ok()) {
      const status = response?.status()
      await page.close()
      throw Object.assign(new Error(`Preview returned HTTP ${status ?? 'no response'} for ${url}`), { exitCode: !status || [408, 429, 500, 502, 503, 504].includes(status) ? 75 : 1 })
    }
    try {
      await page.locator('body').waitFor({ state: 'visible', timeout: 10000 })
      await page.waitForFunction(() => document.readyState === 'complete' && document.body.innerText.trim().length > 20, { timeout: 10000 })
    } catch (error) {
      await page.close().catch(() => {})
      throw new Error(`Page loaded but rendered content is missing (${name}): ${error.message}`)
    }
    await page.screenshot({ path: join(output, `final-${name}.png`), fullPage: true, timeout: 30000 }).catch(error => { throw temporary(error) })
    await page.close()
    if (defects.length) throw new Error(`Page rendering defects (${name}): ${defects.join('; ')}`)
    console.log(`Captured ${name} at ${url}`)
  }
} catch (error) {
  console.error(error)
  exitCode = error.exitCode || 1
} finally {
  if (browser) await browser.close().catch(error => { console.error(error); exitCode ||= 75 })
  process.exitCode = exitCode
}
NODE
