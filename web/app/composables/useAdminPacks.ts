export interface PackVersion {
  hashid: string
  version: string
  status: string
  signature_algo: string | null
  min_platform_version: string | null
  api_version: number | null
  files_digest: string | null
  error_message: string | null
  verified_at: string | null
  imported_at: string | null
  created_at: string
  updated_at: string
  manifest: Record<string, unknown>
  key_fingerprint: string | null
}

export interface ContentPack {
  hashid: string
  slug: string
  name: string
  description: string | null
  author: string | null
  access_level: 'free' | 'essential' | 'complete'
  status: 'draft' | 'published' | 'archived'
  created_at: string
  updated_at: string
  metadata?: Record<string, unknown>
  content_pack_versions?: PackVersion[]
}

export interface PackKey {
  hashid: string
  name: string
  fingerprint: string
  owner_email: string | null
  revoked_at: string | null
  created_at: string
  revoked: boolean
}

export interface NewPackInput {
  slug: string
  name: string
  description: string
  author: string
  access_level: string
}

export interface NewKeyInput {
  name: string
  public_key: string
  owner_email: string
}

export function useAdminPacks() {
  const { $api } = useApi()

  async function loadPacks(): Promise<ContentPack[]> {
    const list = await $api<ContentPack[]>('/v1/admin/content_packs')
    return Promise.all(list.map(pack =>
      $api<ContentPack>(`/v1/admin/content_packs/${pack.hashid}`)
    ))
  }

  function createPack(input: NewPackInput): Promise<ContentPack> {
    return $api<ContentPack>('/v1/admin/content_packs', {
      method: 'POST',
      body: { content_pack: input }
    })
  }

  function setPackStatus(id: string, status: string): Promise<ContentPack> {
    return $api<ContentPack>(`/v1/admin/content_packs/${id}`, {
      method: 'PATCH',
      body: { content_pack: { status } }
    })
  }

  function uploadVersion(packId: string, version: string, file: File): Promise<PackVersion> {
    const form = new FormData()
    form.append('version', version)
    form.append('file', file)
    return $api<PackVersion>(`/v1/admin/content_packs/${packId}/content_pack_versions`, {
      method: 'POST',
      body: form
    })
  }

  function loadKeys(): Promise<PackKey[]> {
    return $api<PackKey[]>('/v1/admin/content_pack_keys')
  }

  function createKey(input: NewKeyInput): Promise<PackKey> {
    return $api<PackKey>('/v1/admin/content_pack_keys', {
      method: 'POST',
      body: { content_pack_key: input }
    })
  }

  function revokeKey(id: string): Promise<PackKey> {
    return $api<PackKey>(`/v1/admin/content_pack_keys/${id}/revoke`, { method: 'PATCH' })
  }

  function currentVersion(pack: ContentPack): PackVersion | null {
    const imported = (pack.content_pack_versions ?? []).filter(v => v.status === 'imported')
    if (imported.length === 0) return null
    return imported.reduce((a, b) => ((a.imported_at ?? '') >= (b.imported_at ?? '') ? a : b))
  }

  function versionCount(pack: ContentPack): number {
    return (pack.content_pack_versions ?? []).length
  }

  function versionStatusClass(status: string): string {
    switch (status) {
      case 'imported': return 'text-green-400'
      case 'verified': return 'text-emerald-400'
      case 'pending': return 'text-yellow-400'
      case 'failed': return 'text-red-400'
      case 'superseded': return 'text-white/40'
      default: return 'text-white/45'
    }
  }

  function tierLabel(level: string): string {
    switch (level) {
      case 'free': return 'Gratuito'
      case 'essential': return 'Essencial'
      case 'complete': return 'Completo'
      default: return level
    }
  }

  function apiMessage(e: unknown, fallback: string): string {
    const err = e as { data?: { error?: { message?: string } } }
    const message = err.data?.error?.message
    if (!message) return fallback
    if (/taken|ja existe/i.test(message)) return 'Essa versao ja existe neste pack.'
    return message
  }

  return {
    loadPacks,
    createPack,
    setPackStatus,
    uploadVersion,
    loadKeys,
    createKey,
    revokeKey,
    currentVersion,
    versionCount,
    versionStatusClass,
    tierLabel,
    apiMessage
  }
}
