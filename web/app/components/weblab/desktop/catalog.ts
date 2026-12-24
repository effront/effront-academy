// Catalogo dos apps do desktop retro do WebLab. So dados (titulo, icone lucide e
// geometria inicial da janela). Compartilhado por RetroDesktop (icones), pela
// taskbar (menu Iniciar) e pelo useWindowManager (tamanho padrao ao abrir).
// Nao vive em lib/weblab (nao e varrido pelo guard anti-execucao) por ser
// apenas UI.

export interface DesktopAppMeta {
  id: string
  title: string
  icon: string
  // Icone em imagem (servido de /public). Quando presente, a UI mostra a imagem
  // no lugar do icone lucide (que fica de fallback). Arte propria da HotBunny.
  iconImg?: string
  w: number
  h: number
}

// Ordem dos apps na grade de icones e no menu Iniciar. O Proxy reune as
// ferramentas estilo Burp (Repeater, Intruder, Decoder, Comparer, Sitemap,
// Collaborator) num app so, com abas - como o Burp real, nao espalhado.
export const DESKTOP_APPS: DesktopAppMeta[] = [
  { id: 'browser', title: 'Navegador', icon: 'i-lucide-globe', iconImg: '/weblab/icons/firefox.svg', w: 560, h: 520 },
  { id: 'proxy', title: 'Proxy', icon: 'i-lucide-bug', iconImg: '/weblab/icons/caido.webp', w: 620, h: 540 },
  { id: 'fuzzer', title: 'Fuzzer', icon: 'i-lucide-radar', iconImg: '/weblab/icons/gobuster.svg', w: 560, h: 480 },
  { id: 'scanner', title: 'Scanner', icon: 'i-lucide-server', iconImg: '/weblab/icons/nmap.png', w: 580, h: 440 },
  { id: 'terminal', title: 'Terminal', icon: 'i-lucide-terminal', iconImg: '/weblab/icons/terminal.png', w: 520, h: 360 },
  { id: 'objectives', title: 'Objetivos', icon: 'i-lucide-target', iconImg: '/weblab/icons/objetivos.png', w: 400, h: 420 }
]

// Mapa id -> metadados, consumido pelo window manager (sem acesso por colchete).
export function appCatalog(): Map<string, DesktopAppMeta> {
  return new Map(DESKTOP_APPS.map(app => [app.id, app]))
}

export function appMeta(id: string): DesktopAppMeta | undefined {
  return appCatalog().get(id)
}
