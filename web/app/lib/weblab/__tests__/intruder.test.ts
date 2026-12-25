import { describe, expect, it } from 'vitest'
import { runIntruder, INTRUDER_MAX_PAYLOADS } from '../intruder'
import type { VirtualRequest, VirtualResponse } from '../types'

// send falso: registra as requisicoes e devolve respostas conforme o payload.
function fakeSend(impl: (req: VirtualRequest) => VirtualResponse) {
  const seen: VirtualRequest[] = []
  const send = (req: VirtualRequest): VirtualResponse => {
    seen.push(req)
    return impl(req)
  }
  return { send, seen }
}

function res(status: number, body: string): VirtualResponse {
  return { status, headers: {}, body }
}

describe('runIntruder', () => {
  it('troca o marcador no path para cada payload', () => {
    const { send, seen } = fakeSend(() => res(200, 'ok'))
    runIntruder({ method: 'GET', path: '/docs/§', marker: '§', payloads: ['a', 'b'] }, send)
    expect(seen.map(r => r.path)).toEqual(['/docs/a', '/docs/b'])
    expect(seen.every(r => r.method === 'GET')).toBe(true)
  })

  it('troca o marcador nos valores do corpo', () => {
    const { send, seen } = fakeSend(() => res(200, 'ok'))
    runIntruder(
      { method: 'POST', path: '/login', body: { email: 'a@x', password: '§' }, marker: '§', payloads: ['p1', 'p2'] },
      send
    )
    expect(seen.map(r => r.body?.password)).toEqual(['p1', 'p2'])
    expect(seen.every(r => r.body?.email === 'a@x')).toBe(true)
  })

  it('marca como anomalia a resposta que destoa da maioria', () => {
    const { send } = fakeSend((req) => {
      if (req.path.endsWith('/admin')) return res(200, 'painel secreto longo')
      return res(401, 'nao')
    })
    const out = runIntruder({ method: 'GET', path: '/u/§', marker: '§', payloads: ['ana', 'bruno', 'carol', 'admin'] }, send)
    const admin = out.find(r => r.payload === 'admin')
    expect(admin?.status).toBe(200)
    expect(admin?.match).toBe(true)
    expect(out.filter(r => r.match)).toHaveLength(1)
  })

  it('sem anomalia nenhuma linha fica marcada', () => {
    const { send } = fakeSend(() => res(401, 'nao'))
    const out = runIntruder({ method: 'GET', path: '/u/§', marker: '§', payloads: ['a', 'b', 'c'] }, send)
    expect(out.every(r => !r.match)).toBe(true)
  })

  it('payload unico nunca vira anomalia', () => {
    const { send } = fakeSend(() => res(200, 'ok'))
    const out = runIntruder({ method: 'GET', path: '/u/§', marker: '§', payloads: ['so-um'] }, send)
    expect(out).toHaveLength(1)
    expect(out[0]?.match).toBe(false)
  })

  it('send nulo vira status 0 e tamanho 0', () => {
    const out = runIntruder({ method: 'GET', path: '/x', marker: '§', payloads: ['a'] }, () => null)
    expect(out[0]?.status).toBe(0)
    expect(out[0]?.length).toBe(0)
  })

  it('corta a lista no teto de payloads (nao dispara mais que o maximo)', () => {
    const { send, seen } = fakeSend(() => res(200, 'ok'))
    const payloads = Array.from({ length: INTRUDER_MAX_PAYLOADS + 50 }, (_, i) => String(i))
    const out = runIntruder({ method: 'GET', path: '/u/§', marker: '§', payloads }, send)
    expect(out).toHaveLength(INTRUDER_MAX_PAYLOADS)
    expect(seen).toHaveLength(INTRUDER_MAX_PAYLOADS)
  })
})
