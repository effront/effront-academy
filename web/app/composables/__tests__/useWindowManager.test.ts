import { beforeEach, describe, expect, it } from 'vitest'
import { useWindowManager } from '../useWindowManager'
import type { WindowAppMeta } from '../useWindowManager'

const KEY = 'effront-weblab-desktop-test-loja-idor'

function catalog(): Map<string, WindowAppMeta> {
  return new Map<string, WindowAppMeta>([
    ['browser', { title: 'Navegador', w: 560, h: 520 }],
    ['terminal', { title: 'Terminal', w: 520, h: 360 }],
    ['objectives', { title: 'Objetivos', w: 400, h: 420 }]
  ])
}

beforeEach(() => {
  localStorage.clear()
})

describe('useWindowManager', () => {
  it('open cria uma janela com os metadados do catalogo', () => {
    const wm = useWindowManager(KEY, catalog())
    const id = wm.open('browser')
    expect(wm.windows.value).toHaveLength(1)
    const win = wm.windows.value[0]
    expect(win?.id).toBe(id)
    expect(win?.appId).toBe('browser')
    expect(win?.title).toBe('Navegador')
    expect(win?.w).toBe(560)
    expect(win?.h).toBe(520)
  })

  it('open no mesmo app foca a janela existente em vez de duplicar', () => {
    const wm = useWindowManager(KEY, catalog())
    const first = wm.open('browser')
    const again = wm.open('browser')
    expect(again).toBe(first)
    expect(wm.windows.value).toHaveLength(1)
  })

  it('focus sobe o z-index e restaura janela minimizada', () => {
    const wm = useWindowManager(KEY, catalog())
    wm.open('browser')
    const secondId = wm.open('terminal')
    const browser = wm.windows.value.find(w => w.appId === 'browser')
    const terminalZ = wm.windows.value.find(w => w.id === secondId)?.z ?? 0
    expect(browser && browser.z < terminalZ).toBe(true)
    if (browser) {
      wm.minimize(browser.id)
      expect(browser.minimized).toBe(true)
      wm.focus(browser.id)
      expect(browser.minimized).toBe(false)
      expect(browser.z).toBeGreaterThan(terminalZ)
    }
  })

  it('close remove a janela', () => {
    const wm = useWindowManager(KEY, catalog())
    const id = wm.open('browser')
    wm.open('terminal')
    wm.close(id)
    expect(wm.windows.value.map(w => w.appId)).toEqual(['terminal'])
  })

  it('move e resize atualizam geometria e persist grava', () => {
    const wm = useWindowManager(KEY, catalog())
    const id = wm.open('browser')
    wm.move(id, 120, 90)
    wm.resize(id, 640, 480)
    wm.persist()
    const win = wm.windows.value[0]
    expect(win?.x).toBe(120)
    expect(win?.y).toBe(90)
    expect(win?.w).toBe(640)
    expect(win?.h).toBe(480)
    const raw = localStorage.getItem(KEY)
    expect(raw).toBeTruthy()
    expect(raw).toContain('"x":120')
    expect(raw).toContain('"w":640')
  })

  it('restore recria o conjunto aberto a partir do localStorage', () => {
    const first = useWindowManager(KEY, catalog())
    const id = first.open('browser')
    first.move(id, 200, 150)
    first.open('objectives')
    first.persist()

    const second = useWindowManager(KEY, catalog())
    expect(second.windows.value).toHaveLength(0)
    second.restore()
    expect(second.windows.value.map(w => w.appId).sort()).toEqual(['browser', 'objectives'])
    const browser = second.windows.value.find(w => w.appId === 'browser')
    expect(browser?.x).toBe(200)
    expect(browser?.y).toBe(150)
  })

  it('restore ignora apps desconhecidos e estado corrompido', () => {
    localStorage.setItem(KEY, JSON.stringify([{ appId: 'inexistente', x: 0, y: 0, w: 10, h: 10 }]))
    const wm = useWindowManager(KEY, catalog())
    wm.restore()
    expect(wm.windows.value).toHaveLength(0)

    localStorage.setItem(KEY, 'nao e json')
    const wm2 = useWindowManager(KEY, catalog())
    wm2.restore()
    expect(wm2.windows.value).toHaveLength(0)
  })

  it('closeAll limpa tudo e grava vazio', () => {
    const wm = useWindowManager(KEY, catalog())
    wm.open('browser')
    wm.open('terminal')
    wm.closeAll()
    expect(wm.windows.value).toHaveLength(0)
    expect(localStorage.getItem(KEY)).toBe('[]')
  })
})
