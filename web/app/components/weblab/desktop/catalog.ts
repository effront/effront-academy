// Catalogo dos apps do desktop retro do WebLab. So dados (titulo, icone lucide e
// geometria inicial da janela). Compartilhado por RetroDesktop (icones), pela
// taskbar (menu Iniciar) e pelo useWindowManager (tamanho padrao ao abrir).
// Nao vive em lib/weblab (nao e varrido pelo guard anti-execucao) por ser
// apenas UI.

export interface DesktopAppMeta {
  id: string
  title: string
  icon: string
  w: number
  h: number
}

// Ordem dos apps na grade de icones e no menu Iniciar. O Proxy reune as
// ferramentas estilo Burp (Repeater, Intruder, Decoder, Comparer, Sitemap,
// Collaborator) num app so, com abas - como o Burp real, nao espalhado.
export const DESKTOP_APPS: DesktopAppMeta[] = [
  { id: 'browser', title: 'Navegador', icon: 'i-lucide-globe', w: 560, h: 520 },
  { id: 'proxy', title: 'Proxy', icon: 'i-lucide-bug', w: 620, h: 540 },
  { id: 'terminal', title: 'Terminal', icon: 'i-lucide-terminal', w: 520, h: 360 },
  { id: 'objectives', title: 'Objetivos', icon: 'i-lucide-target', w: 400, h: 420 }
]

// Mapa id -> metadados, consumido pelo window manager (sem acesso por colchete).
export function appCatalog(): Map<string, DesktopAppMeta> {
  return new Map(DESKTOP_APPS.map(app => [app.id, app]))
}

export function appMeta(id: string): DesktopAppMeta | undefined {
  return appCatalog().get(id)
}
