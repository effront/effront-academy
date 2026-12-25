// Tipos e constantes compartilhados do ciclo de vida de um lab real, extraidos do
// useLabSession para que ele e seus sub-composables (timer, provisionamento,
// liveness) fiquem abaixo do limite de linhas do projeto sem import circular.

export interface LabSession {
  id: string
  template: { id: string, name: string, exposed_ports: number[] }
  target_ip: string
  status: 'provisioning' | 'running' | 'expired' | 'terminated' | 'failed'
  started_at: string
  expires_at: string
  extendable?: boolean
  max_duration_hours?: number
}

export interface VpnStatus {
  configured: boolean
  active: boolean
  assigned_ip: string | null
}

export interface UseLabSessionOptions {
  lessonHashid: string
  templateId?: string
  labType?: string
}

// Busca o estado de uma sessao no servidor. Injetado nos sub-composables para
// desacopla-los do tipo concreto do $api.
export type FetchSession = (id: string) => Promise<{ session: LabSession }>

export const PROVISION_MESSAGES = [
  'Preparando seu ambiente...',
  'Configurando rede isolada...',
  'Iniciando container...',
  'Quase pronto...'
]
