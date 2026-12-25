// Proxy WebSocket (caminho A): browser -> Nitro -> agente lab-orchestrator.
// O browser NAO pode setar header Authorization em WebSocket; este proxy roda no
// servidor, valida a sessao Devise no Rails (pelo cookie encaminhado) e so entao
// abre o upstream pro agente setando o Bearer (que nunca chega ao cliente).
// Protocolo no fio e repassado cru: binario = stdin/stdout do PTY; texto = resize.
import { WebSocket as UpstreamSocket } from 'ws'

interface Bridge {
  upstream: UpstreamSocket
  ready: boolean
  queue: Uint8Array[]
}

interface TerminalGrant {
  user_id: number
  box: string
  user?: string
}

// Estado por conexao (peer.id -> ponte pro upstream). Map, nao objeto, pra evitar
// acesso por indice dinamico (Codacy object-injection).
const bridges = new Map<string, Bridge>()

function parseLabId(url: string): string | null {
  const match = url.match(/\/labs\/([^/?#]+)\/terminal/)
  return match ? match[1] ?? null : null
}

function normalizeBox(value: string): string {
  if (value === 'target') return 'target'
  if (value === 'attacker') return 'attacker'
  return 'auto'
}

export default defineWebSocketHandler({
  async open(peer) {
    const config = useRuntimeConfig()
    const requestUrl = peer.request?.url ?? ''
    const labId = parseLabId(requestUrl)
    if (!labId) {
      peer.send('\r\nID de lab invalido\r\n')
      peer.close()
      return
    }

    const cookie = peer.request?.headers.get('cookie') ?? ''
    let grant: TerminalGrant
    try {
      grant = await $fetch<TerminalGrant>(`${config.apiInternal}/v1/labs/sessions/${labId}/terminal`, {
        headers: { cookie }
      })
    } catch {
      peer.send('\r\nnao autorizado ou sessao inativa\r\n')
      peer.close()
      return
    }

    const box = normalizeBox(grant.box)
    // user do exec (labs de exploracao: "student"). Sanitiza [a-z0-9_-] 1-32; o
    // agente revalida. Vazio/invalido = default da imagem (sem param user).
    const rawUser = grant.user ?? ''
    const safeUser = /^[a-z0-9_-]{1,32}$/.test(rawUser) ? rawUser : ''
    const userParam = safeUser ? `&user=${safeUser}` : ''
    const upstreamUrl = `${config.labAgentWsUrl}/api/sessions/${grant.user_id}/shell?box=${box}${userParam}`
    const upstream = new UpstreamSocket(upstreamUrl, {
      headers: { Authorization: `Bearer ${config.labAgentToken}` }
    })
    const bridge: Bridge = { upstream, ready: false, queue: [] }
    bridges.set(peer.id, bridge)

    upstream.on('open', () => {
      bridge.ready = true
      for (const item of bridge.queue) {
        upstream.send(item)
      }
      bridge.queue = []
    })
    upstream.on('message', (data: Buffer, isBinary: boolean) => {
      peer.send(isBinary ? new Uint8Array(data) : data.toString('utf8'))
    })
    upstream.on('close', () => {
      peer.close()
    })
    upstream.on('error', () => {
      peer.close()
    })
  },

  message(peer, message) {
    const bridge = bridges.get(peer.id)
    if (!bridge) return
    // Tudo cru em binario: o cliente ja prefixa 1 byte de tipo (0x00 stdin /
    // 0x01 controle), porque o crossws nao preserva texto-vs-binario. O proxy so
    // repassa os bytes, sem interpretar.
    const payload = message.uint8Array()
    if (bridge.ready) {
      bridge.upstream.send(payload)
    } else {
      bridge.queue.push(payload)
    }
  },

  close(peer) {
    const bridge = bridges.get(peer.id)
    if (!bridge) return
    bridge.upstream.close()
    bridges.delete(peer.id)
  }
})
