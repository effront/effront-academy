import { ref } from 'vue'

// Gerenciador de janelas do desktop retro do WebLab. Estado reativo puro: nao
// renderiza nada, nao sabe sobre drag/CSS. Os componentes (RetroDesktop /
// RetroWindow) chamam estes metodos e desenham. Persiste posicoes, tamanhos e o
// conjunto aberto em localStorage, por aula+slug. O motor/seguranca do WebLab
// ficam intactos - isto e so a casca (window manager).

export interface DesktopWindow {
  id: string
  appId: string
  title: string
  x: number
  y: number
  w: number
  h: number
  z: number
  minimized: boolean
  maximized: boolean
}

export interface WindowAppMeta {
  title: string
  w: number
  h: number
}

interface PersistedWindow {
  appId: string
  x: number
  y: number
  w: number
  h: number
  minimized: boolean
  maximized: boolean
}

// localStorage pode estar indisponivel (SSR, modo privado). Nunca lanca.
function storage(): Storage | null {
  try {
    if (typeof window === 'undefined' || !window.localStorage) return null
    return window.localStorage
  } catch {
    return null
  }
}

export function useWindowManager(storageKey: string, catalog: Map<string, WindowAppMeta>) {
  const windows = ref<DesktopWindow[]>([])
  let topZ = 10
  let seq = 0

  function find(id: string): DesktopWindow | undefined {
    return windows.value.find(win => win.id === id)
  }

  function persist(): void {
    const store = storage()
    if (!store) return
    const data: PersistedWindow[] = windows.value.map(win => ({
      appId: win.appId,
      x: win.x,
      y: win.y,
      w: win.w,
      h: win.h,
      minimized: win.minimized,
      maximized: win.maximized
    }))
    store.setItem(storageKey, JSON.stringify(data))
  }

  function focus(id: string): void {
    const win = find(id)
    if (!win) return
    topZ += 1
    win.z = topZ
    win.minimized = false
  }

  // Coage um numero vindo do localStorage: descarta NaN/Infinity/nao-numero
  // (defesa em profundidade contra estado corrompido) e cai no fallback.
  function finiteOr(value: unknown, fallback: number): number {
    return typeof value === 'number' && Number.isFinite(value) ? value : fallback
  }

  function spawn(appId: string, geo: Partial<PersistedWindow>): string {
    const meta = catalog.get(appId)
    const index = windows.value.length
    seq += 1
    topZ += 1
    const win: DesktopWindow = {
      id: `win-${seq}`,
      appId,
      title: meta?.title ?? appId,
      x: finiteOr(geo.x, 48 + index * 26),
      y: finiteOr(geo.y, 36 + index * 26),
      w: finiteOr(geo.w, meta?.w ?? 420),
      h: finiteOr(geo.h, meta?.h ?? 320),
      z: topZ,
      minimized: geo.minimized ?? false,
      maximized: geo.maximized ?? false
    }
    windows.value = [...windows.value, win]
    return win.id
  }

  function open(appId: string): string {
    const existing = windows.value.find(win => win.appId === appId)
    if (existing) {
      focus(existing.id)
      persist()
      return existing.id
    }
    const id = spawn(appId, {})
    persist()
    return id
  }

  function close(id: string): void {
    windows.value = windows.value.filter(win => win.id !== id)
    persist()
  }

  function minimize(id: string): void {
    const win = find(id)
    if (!win) return
    win.minimized = true
    persist()
  }

  function toggleMaximize(id: string): void {
    const win = find(id)
    if (!win) return
    win.maximized = !win.maximized
    focus(id)
    persist()
  }

  function move(id: string, x: number, y: number): void {
    const win = find(id)
    if (!win) return
    win.x = x
    win.y = y
  }

  function resize(id: string, w: number, h: number): void {
    const win = find(id)
    if (!win) return
    win.w = w
    win.h = h
  }

  // Restaura o estado salvo. Ignora apps desconhecidos e estado corrompido.
  // So reconstroi num gerenciador vazio (primeiro boot): se ja ha janelas vivas
  // (ex.: religar o monitor sem destruir a sessao), re-spawnar duplicaria tudo.
  function restore(): void {
    if (windows.value.length) return
    const store = storage()
    if (!store) return
    const raw = store.getItem(storageKey)
    if (!raw) return
    try {
      const parsed = JSON.parse(raw) as unknown
      if (!Array.isArray(parsed)) return
      for (const item of parsed as PersistedWindow[]) {
        if (item && catalog.has(item.appId)) spawn(item.appId, item)
      }
    } catch {
      // estado corrompido: comeca limpo
    }
  }

  function closeAll(): void {
    windows.value = []
    persist()
  }

  return {
    windows,
    open,
    close,
    focus,
    minimize,
    toggleMaximize,
    move,
    resize,
    restore,
    persist,
    closeAll
  }
}
