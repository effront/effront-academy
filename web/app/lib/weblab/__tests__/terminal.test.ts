import { describe, expect, it, vi } from 'vitest'
import { VirtualServer } from '../engine'
import { parseCommand, runCommand } from '../terminal'
import type { TerminalContext } from '../terminal'
import type { VirtualResponse, WebLabSpec } from '../types'
import lojaRaw from '../fixtures/loja-idor.json'

const loja = lojaRaw as unknown as WebLabSpec

// Contexto real: roda contra o mesmo VirtualServer do WebLab (nao um mock do
// motor), provando que o terminal executa pelo motor declarativo sem eval.
function realContext(): { ctx: TerminalContext, resetSpy: ReturnType<typeof vi.fn> } {
  const server = new VirtualServer(loja)
  const resetSpy = vi.fn(() => server.reset())
  const ctx: TerminalContext = {
    routes: loja.routes.map(route => ({
      methods: Array.isArray(route.method) ? route.method : [route.method],
      path: route.path
    })),
    history: [],
    whoami: 'hacker@loja.weblab.test',
    request: (method: string, path: string): VirtualResponse | null => server.handle({ method, path }),
    reset: resetSpy
  }
  return { ctx, resetSpy }
}

describe('parseCommand', () => {
  it('separa comando e argumentos e normaliza o comando', () => {
    expect(parseCommand('  GET  /orders/1001  ')).toEqual({ cmd: 'get', args: ['/orders/1001'] })
  })

  it('devolve comando vazio para entrada em branco', () => {
    expect(parseCommand('   ')).toEqual({ cmd: '', args: [] })
  })
})

describe('runCommand', () => {
  it('help lista os comandos', () => {
    const { ctx } = realContext()
    const res = runCommand('help', ctx)
    expect(res.lines[0]?.text).toContain('Comandos disponiveis')
    expect(res.lines.some(line => line.text.includes('get <path>'))).toBe(true)
  })

  it('ls lista as rotas do spec', () => {
    const { ctx } = realContext()
    const res = runCommand('ls', ctx)
    const text = res.lines.map(line => line.text).join('\n')
    expect(text).toContain('/login')
    expect(text).toContain('/orders/:id')
  })

  it('get roda pelo motor e mostra status e corpo cru', () => {
    const { ctx } = realContext()
    const res = runCommand('get /login', ctx)
    expect(res.lines[0]?.text).toBe('HTTP 200')
    expect(res.lines.some(line => line.text.includes('Loja WebLab'))).toBe(true)
  })

  it('curl e um alias de get', () => {
    const { ctx } = realContext()
    const res = runCommand('curl /login', ctx)
    expect(res.lines[0]?.text).toBe('HTTP 200')
  })

  it('get sem path devolve erro de uso', () => {
    const { ctx } = realContext()
    const res = runCommand('get', ctx)
    expect(res.lines[0]?.kind).toBe('err')
  })

  it('comando desconhecido devolve erro', () => {
    const { ctx } = realContext()
    const res = runCommand('rm -rf /', ctx)
    expect(res.lines[0]?.kind).toBe('err')
    expect(res.lines[0]?.text).toContain('nao encontrado')
  })

  it('whoami devolve o usuario do contexto', () => {
    const { ctx } = realContext()
    const res = runCommand('whoami', ctx)
    expect(res.lines[0]?.text).toBe('hacker@loja.weblab.test')
  })

  it('history lista os comandos passados no contexto', () => {
    const { ctx } = realContext()
    ctx.history = ['ls', 'get /login']
    const res = runCommand('history', ctx)
    const text = res.lines.map(line => line.text).join('\n')
    expect(text).toContain('1  ls')
    expect(text).toContain('2  get /login')
  })

  it('clear sinaliza limpeza de tela', () => {
    const { ctx } = realContext()
    const res = runCommand('clear', ctx)
    expect(res.clear).toBe(true)
    expect(res.lines).toEqual([])
  })

  it('reiniciar chama reset e sinaliza', () => {
    const { ctx, resetSpy } = realContext()
    const res = runCommand('reiniciar', ctx)
    expect(resetSpy).toHaveBeenCalledTimes(1)
    expect(res.reset).toBe(true)
  })
})
