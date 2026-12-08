import React, { useEffect, useState } from 'react'
import { createRoot } from 'react-dom/client'
import './style.css'

interface Config { maxBytes: number; maxPixels: number; ttlSeconds: number; sizes: number[] }
interface Result { path: string; size: number; expiresAt: number }

function upload(file: File, size: number, progress: (message: string) => void): Promise<Result> {
  return new Promise((resolve, reject) => {
    const xhr = new XMLHttpRequest()
    xhr.open('POST', '/api/images?size=' + size)
    xhr.responseType = 'json'
    xhr.setRequestHeader('Content-Type', 'image/png')
    xhr.upload.onprogress = event => {
      progress('正在上传 ' + event.loaded.toLocaleString() + ' / ' + file.size.toLocaleString() + ' 字节')
    }
    xhr.upload.onload = () => progress('已上传，等待服务端生成 PNG…')
    xhr.onload = () => xhr.status === 201 ? resolve(xhr.response) : reject(new Error(xhr.response?.error ?? '上传失败，请重试。'))
    xhr.onerror = () => reject(new Error('连接中断，请检查网络后重试。'))
    xhr.send(file)
  })
}

function App() {
  const [config, setConfig] = useState<Config>()
  const [file, setFile] = useState<File>()
  const [size, setSize] = useState(256)
  const [result, setResult] = useState<Result>()
  const [busy, setBusy] = useState(false)
  const [message, setMessage] = useState('')

  useEffect(() => {
    fetch('/api/config').then(r => r.json()).then(setConfig).catch(() => setMessage('无法读取上传限额，请刷新页面重试。'))
    const saved = sessionStorage.getItem('result')
    if (saved) setResult(JSON.parse(saved))
  }, [])

  function clearResult(message: string) {
    sessionStorage.removeItem('result')
    setResult(undefined)
    setFile(undefined)
    setMessage(message)
  }

  useEffect(() => {
    if (!result) return
    const timer = window.setTimeout(() => clearResult('文件已到期，请重新上传。'), Math.max(0, result.expiresAt - Date.now()))
    return () => clearTimeout(timer)
  }, [result])

  async function generate() {
    if (!file || !config || busy) return
    if (file.size > config.maxBytes) return setMessage('文件超过上传限额，请选择较小的 PNG。')
    setBusy(true)
    setMessage('正在上传…')
    try {
      const created = await upload(file, size, setMessage)
      setResult(created)
      sessionStorage.setItem('result', JSON.stringify(created))
      setMessage('PNG 已生成。')
    } catch (error) {
      setMessage((error as Error).message)
    } finally {
      setBusy(false)
    }
  }

  async function remove() {
    if (!result) return
    setBusy(true)
    try {
      const response = await fetch(result.path, { method: 'DELETE' })
      if (response.status === 404) clearResult('文件已失效，请重新上传。')
      else if (response.ok) clearResult('文件已删除。')
      else setMessage('删除失败，请重试。')
    } catch {
      setMessage('连接中断，请重试删除。')
    } finally {
      setBusy(false)
    }
  }

  return <main>
    <header><span lang="en">Icon Kiln</span><h1>PNG 缩放</h1></header>
    {!result ? <form onSubmit={e => { e.preventDefault(); void generate() }}>
      <p>{config ? `图片将上传到本站，最多 ${config.maxBytes / 1048576} MiB、${config.maxPixels / 10000} 万像素。成品保留 ${config.ttlSeconds >= 60 ? config.ttlSeconds / 60 + ' 分钟' : config.ttlSeconds + ' 秒'}，可提前删除。` : '正在读取上传限额…'}</p>
      <fieldset disabled={!config || busy}>
        <label>选择 PNG 图片<input type="file" accept="image/png,.png" required onChange={e => { setFile(e.target.files?.[0]); setMessage('') }} /></label>
        <label>输出尺寸<select value={size} onChange={e => setSize(Number(e.target.value))}>{config?.sizes.map(n => <option value={n} key={n}>{n} × {n} 像素</option>)}</select></label>
        <p>保留原图比例，空白处填充透明像素。</p>
        <button disabled={!file} className="primary">上传并缩放</button>
      </fieldset>
    </form> : <section>
      <h2>成品预览</h2>
      <figure><img src={result.path} alt="缩放后的 PNG，棋盘格表示透明区域" onError={() => setMessage('预览读取失败，请刷新重试，或删除后重新上传。')} /></figure>
      <p>{result.size} × {result.size} 像素 · PNG<br/>保留至 {new Date(result.expiresAt).toLocaleTimeString()}</p>
      <div className="actions"><a className="primary" href={result.path + '?download=1'} download>下载 PNG</a><button disabled={busy} onClick={remove}>立即删除</button></div>
    </section>}
    <p role="status">{message}</p>
  </main>
}

createRoot(document.getElementById('root')!).render(<App />)
