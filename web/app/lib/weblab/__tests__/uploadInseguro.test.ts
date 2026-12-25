import { describe, expect, it } from 'vitest'
import { VirtualServer } from '../engine'
import { completedObjectiveIds } from '../objectives'
import uploadRaw from '../fixtures/upload-inseguro.json'
import type { TranscriptEntry, VirtualRequest, WebLabSpec } from '../types'

const spec = uploadRaw as unknown as WebLabSpec

// Webshell que, ao ser executado pelo servidor, imprime o marcador de RCE.
const WEBSHELL = '<?php echo \'UPLOAD-RCE-9C2B executado via webshell\'; ?>'

// Dirige uma sequencia de requisicoes pelo mesmo servidor (cookie jar
// compartilhado) e devolve o historico no formato que objectives.ts consome.
function drive(reqs: VirtualRequest[]): TranscriptEntry[] {
  const server = new VirtualServer(spec)
  const history: TranscriptEntry[] = []
  reqs.forEach((req, i) => {
    const res = server.handle(req)
    history.push({
      id: `req-${i}`,
      method: req.method,
      path: req.path,
      status: res.status,
      request_body: req.body,
      response_headers: res.headers,
      response_body: res.body,
      timestamp: i
    })
  })
  return history
}

describe('upload-inseguro WebLab', () => {
  it('dupla extensao burla a validacao e conclui o objetivo de bypass', () => {
    const history = drive([
      { method: 'POST', path: '/upload', body: { filename: 'shell.php.jpg', content: WEBSHELL } }
    ])
    expect(history[0]?.status).toBe(200)
    expect(history[0]?.response_body).toContain('UPLOAD-BYPASS-4F21')
    expect(completedObjectiveIds(spec.objectives, history).has('upload-bypass-extensao')).toBe(true)
  })

  it('acessar o webshell enviado executa o payload e conclui o objetivo de RCE', () => {
    const history = drive([
      { method: 'POST', path: '/upload', body: { filename: 'shell.php.jpg', content: WEBSHELL } },
      { method: 'GET', path: '/uploads/shell.php.jpg' }
    ])
    expect(history[1]?.status).toBe(200)
    expect(history[1]?.response_body).toContain('UPLOAD-RCE-9C2B')
    expect(completedObjectiveIds(spec.objectives, history).has('upload-rce-webshell')).toBe(true)
  })

  it('upload legitimo de .jpg nao conclui nenhum objetivo', () => {
    const history = drive([
      { method: 'POST', path: '/upload', body: { filename: 'avatar.jpg', content: 'conteudo benigno de imagem' } },
      { method: 'GET', path: '/uploads/avatar.jpg' }
    ])
    expect(history[0]?.status).toBe(200)
    expect(history[0]?.response_body).not.toContain('UPLOAD-BYPASS-4F21')
    expect(history[1]?.status).toBe(200)
    expect(history[1]?.response_body).not.toContain('UPLOAD-RCE-9C2B')
    expect(completedObjectiveIds(spec.objectives, history).size).toBe(0)
  })

  it('arquivo executavel direto (.php) e recusado pela validacao', () => {
    const history = drive([
      { method: 'POST', path: '/upload', body: { filename: 'shell.php', content: WEBSHELL } }
    ])
    expect(history[0]?.status).toBe(400)
    expect(history[0]?.response_body).toContain('Extensao nao permitida')
    expect(completedObjectiveIds(spec.objectives, history).size).toBe(0)
  })
})
