import { describe, expect, it, vi } from 'vitest'
import { useProxyTools } from '../useProxyTools'
import type { TranscriptEntry, VirtualRequest, VirtualResponse } from '~/lib/weblab/types'

function fakeResponse(body = 'ola', status = 200): VirtualResponse {
  return { status, headers: { 'Content-Type': 'text/html' }, body }
}

function entry(id: string): TranscriptEntry {
  return {
    id,
    method: 'GET',
    path: '/',
    status: 200,
    response_headers: {},
    response_body: '',
    timestamp: 0
  }
}

describe('useProxyTools - historico/captura', () => {
  it('record carimba a origem e empilha no historico', () => {
    const tools = useProxyTools(() => {})
    tools.record('POST', '/login', { email: 'a' }, fakeResponse('x'), 'Repeater')
    expect(tools.history.value).toHaveLength(1)
    const first = tools.history.value[0]
    expect(first?.source).toBe('Repeater')
    expect(first?.method).toBe('POST')
    expect(first?.path).toBe('/login')
    expect(first?.id).toBe('req-1')
  })

  it('com a captura desligada nao registra', () => {
    const tools = useProxyTools(() => {})
    tools.recording.value = false
    tools.record('GET', '/', undefined, fakeResponse(), 'Browser')
    expect(tools.history.value).toHaveLength(0)
  })

  it('clearHistory esvazia o historico', () => {
    const tools = useProxyTools(() => {})
    tools.record('GET', '/', undefined, fakeResponse(), 'Browser')
    tools.clearHistory()
    expect(tools.history.value).toHaveLength(0)
  })
})

describe('useProxyTools - intercept', () => {
  it('nao enfileira quando o intercept esta desligado', () => {
    const tools = useProxyTools(() => {})
    const req: VirtualRequest = { method: 'GET', path: '/a' }
    expect(tools.queueIntercept(req)).toBe(false)
    expect(tools.pendingIntercepts.value).toHaveLength(0)
  })

  it('enfileira quando ligado e nao entrega direto', () => {
    const deliver = vi.fn()
    const tools = useProxyTools(deliver)
    tools.interceptOn.value = true
    expect(tools.queueIntercept({ method: 'GET', path: '/a' })).toBe(true)
    expect(tools.pendingIntercepts.value).toHaveLength(1)
    expect(deliver).not.toHaveBeenCalled()
  })

  it('forward entrega pelo motor e remove da fila', () => {
    const deliver = vi.fn()
    const tools = useProxyTools(deliver)
    tools.interceptOn.value = true
    tools.queueIntercept({ method: 'GET', path: '/a' })
    const id = tools.pendingIntercepts.value[0]?.id ?? ''
    tools.forwardIntercept(id)
    expect(deliver).toHaveBeenCalledWith({ method: 'GET', path: '/a' })
    expect(tools.pendingIntercepts.value).toHaveLength(0)
  })

  it('forward entrega a versao editada quando fornecida', () => {
    const deliver = vi.fn()
    const tools = useProxyTools(deliver)
    tools.interceptOn.value = true
    tools.queueIntercept({ method: 'GET', path: '/a' })
    const id = tools.pendingIntercepts.value[0]?.id ?? ''
    const edited: VirtualRequest = { method: 'POST', path: '/b', body: { x: '1' } }
    tools.forwardIntercept(id, edited)
    expect(deliver).toHaveBeenCalledWith(edited)
    expect(tools.pendingIntercepts.value).toHaveLength(0)
  })

  it('drop descarta sem entregar', () => {
    const deliver = vi.fn()
    const tools = useProxyTools(deliver)
    tools.interceptOn.value = true
    tools.queueIntercept({ method: 'GET', path: '/a' })
    const id = tools.pendingIntercepts.value[0]?.id ?? ''
    tools.dropIntercept(id)
    expect(deliver).not.toHaveBeenCalled()
    expect(tools.pendingIntercepts.value).toHaveLength(0)
  })

  it('clearPending esvazia a fila e mantem as evidencias', () => {
    const tools = useProxyTools(() => {})
    tools.interceptOn.value = true
    tools.queueIntercept({ method: 'GET', path: '/a' })
    tools.addEvidence(entry('req-1'))
    tools.clearPending()
    expect(tools.pendingIntercepts.value).toHaveLength(0)
    expect(tools.evidence.value).toHaveLength(1)
  })
})

describe('useProxyTools - evidencias', () => {
  it('adiciona e remove por id, com contador', () => {
    const tools = useProxyTools(() => {})
    tools.addEvidence(entry('req-1'))
    tools.addEvidence(entry('req-2'))
    expect(tools.evidence.value).toHaveLength(2)
    tools.removeEvidence('req-1')
    expect(tools.evidence.value).toHaveLength(1)
    expect(tools.evidence.value[0]?.id).toBe('req-2')
  })

  it('ignora evidencia duplicada', () => {
    const tools = useProxyTools(() => {})
    tools.addEvidence(entry('req-1'))
    tools.addEvidence(entry('req-1'))
    expect(tools.evidence.value).toHaveLength(1)
  })
})
