import { ref } from 'vue'
import type { TranscriptEntry, VirtualRequest, VirtualResponse } from '~/lib/weblab/types'

// Requisicao do navegador retida pelo intercept, aguardando Encaminhar/Descartar.
export interface PendingIntercept {
  id: string
  req: VirtualRequest
}

// Ferramentas do proxy estilo Burp ("Borp"), separadas do nucleo do WebLab para
// manter useWebLab enxuto. Nada aqui fala com a rede real: o `deliver` recebido e
// o proprio navigate do runner (envia pelo VirtualServer em memoria e atualiza a
// view do navegador). Esta camada so decide SE/QUANDO a requisicao e entregue e
// mantem o historico, a fila de intercept e as evidencias.
export function useProxyTools(deliver: (req: VirtualRequest) => void) {
  // Historico do proxy (toda requisicao que passou pelo motor, se a captura
  // estiver ligada).
  const history = ref<TranscriptEntry[]>([])
  // Captura ligada (Proxy on). Desligada: a navegacao ainda funciona, mas a
  // requisicao nao entra no historico.
  const recording = ref(true)
  // Intercept: quando ligado, requisicoes do NAVEGADOR ficam retidas na fila em
  // vez de ir direto ao motor. Repeater/Intruder/Fuzzer nunca passam por aqui.
  const interceptOn = ref(false)
  const pendingIntercepts = ref<PendingIntercept[]>([])
  // Evidencias marcadas pelo aluno (copias de entradas do historico).
  const evidence = ref<TranscriptEntry[]>([])
  let seq = 0
  let interceptSeq = 0

  // Registra uma requisicao/resposta no historico, carimbando a origem. Com a
  // captura (Proxy on) desligada, nada e registrado.
  function record(
    method: string,
    path: string,
    body: Record<string, string> | undefined,
    res: VirtualResponse,
    source: string
  ): void {
    if (!recording.value) return
    const entry: TranscriptEntry = {
      id: `req-${++seq}`,
      method,
      path,
      status: res.status,
      request_body: body,
      response_headers: res.headers,
      response_body: res.body,
      source,
      timestamp: Date.now()
    }
    history.value = [...history.value, entry]
  }

  function clearHistory(): void {
    history.value = []
  }

  // Enfileira uma requisicao do navegador quando o intercept esta ligado.
  // Devolve true quando reteve (o chamador deve abortar o envio direto).
  function queueIntercept(req: VirtualRequest): boolean {
    if (!interceptOn.value) return false
    pendingIntercepts.value = [...pendingIntercepts.value, { id: `int-${++interceptSeq}`, req }]
    return true
  }

  function takePending(id: string): VirtualRequest | null {
    const found = pendingIntercepts.value.find(item => item.id === id)
    pendingIntercepts.value = pendingIntercepts.value.filter(item => item.id !== id)
    return found ? found.req : null
  }

  // Encaminha uma requisicao retida: tira da fila e envia de fato pelo motor
  // (mesmo caminho do navigate), opcionalmente com a versao editada.
  function forwardIntercept(id: string, editedReq?: VirtualRequest): void {
    const original = takePending(id)
    const req = editedReq ?? original
    if (req) deliver(req)
  }

  function dropIntercept(id: string): void {
    takePending(id)
  }

  function addEvidence(entry: TranscriptEntry): void {
    if (evidence.value.some(item => item.id === entry.id)) return
    evidence.value = [...evidence.value, entry]
  }

  function removeEvidence(id: string): void {
    evidence.value = evidence.value.filter(item => item.id !== id)
  }

  // Limpa a fila de intercept (requisicoes em voo nao fazem sentido apos um reset
  // do lab). As evidencias marcadas sao mantidas de proposito.
  function clearPending(): void {
    pendingIntercepts.value = []
  }

  return {
    history,
    recording,
    interceptOn,
    pendingIntercepts,
    evidence,
    record,
    clearHistory,
    queueIntercept,
    forwardIntercept,
    dropIntercept,
    addEvidence,
    removeEvidence,
    clearPending
  }
}
