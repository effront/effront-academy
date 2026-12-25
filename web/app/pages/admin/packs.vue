<script setup lang="ts">
import type { ContentPack, PackKey } from '~/composables/useAdminPacks'

definePageMeta({ middleware: ['auth', 'admin'], layout: 'admin' })

const toast = useToast()
const {
  loadPacks, createPack, setPackStatus, uploadVersion,
  loadKeys, createKey, revokeKey,
  currentVersion, versionCount, versionStatusClass, tierLabel, apiMessage
} = useAdminPacks()

const { data: packs, refresh: refreshPacks } = useAsyncData('admin-packs', loadPacks, { server: false })
const { data: keys, refresh: refreshKeys } = useAsyncData('admin-pack-keys', loadKeys, { server: false })

const expandedId = ref<string | null>(null)
function toggleExpand(id: string) {
  expandedId.value = expandedId.value === id ? null : id
}

async function togglePublish(pack: ContentPack) {
  const next = pack.status === 'published' ? 'draft' : 'published'
  try {
    await setPackStatus(pack.hashid, next)
    toast.add({ title: next === 'published' ? 'Pack publicado' : 'Pack despublicado', color: 'success' })
    await refreshPacks()
  } catch (e) {
    toast.add({ title: apiMessage(e, 'Erro ao atualizar status'), color: 'error' })
  }
}

// Criar pack
const showPackForm = ref(false)
const savingPack = ref(false)
const packForm = reactive({ slug: '', name: '', description: '', author: '', access_level: 'free' })

async function submitPack() {
  savingPack.value = true
  try {
    await createPack({ ...packForm })
    toast.add({ title: 'Pack criado', color: 'success' })
    showPackForm.value = false
    Object.assign(packForm, { slug: '', name: '', description: '', author: '', access_level: 'free' })
    await refreshPacks()
  } catch (e) {
    toast.add({ title: apiMessage(e, 'Erro ao criar pack'), color: 'error' })
  } finally {
    savingPack.value = false
  }
}

// Upload de versao
const uploadTarget = ref<ContentPack | null>(null)
const uploadVersionText = ref('')
const uploadFile = ref<File | null>(null)
const uploading = ref(false)

function openUpload(pack: ContentPack) {
  uploadTarget.value = pack
  uploadVersionText.value = ''
  uploadFile.value = null
}

function onFileSelect(e: Event) {
  uploadFile.value = (e.target as HTMLInputElement).files?.[0] ?? null
}

async function submitUpload() {
  if (!uploadTarget.value || !uploadFile.value || !uploadVersionText.value.trim()) return
  uploading.value = true
  try {
    await uploadVersion(uploadTarget.value.hashid, uploadVersionText.value.trim(), uploadFile.value)
    toast.add({ title: 'Versao enviada, import em andamento', color: 'success' })
    uploadTarget.value = null
    await refreshPacks()
  } catch (e) {
    toast.add({ title: apiMessage(e, 'Erro ao enviar versao'), color: 'error' })
  } finally {
    uploading.value = false
  }
}

// Chaves publicas
const showKeyForm = ref(false)
const savingKey = ref(false)
const keyForm = reactive({ name: '', public_key: '', owner_email: '' })

async function submitKey() {
  savingKey.value = true
  try {
    await createKey({ ...keyForm })
    toast.add({ title: 'Chave registrada', color: 'success' })
    showKeyForm.value = false
    Object.assign(keyForm, { name: '', public_key: '', owner_email: '' })
    await refreshKeys()
  } catch (e) {
    toast.add({ title: apiMessage(e, 'Erro ao registrar chave'), color: 'error' })
  } finally {
    savingKey.value = false
  }
}

const confirmRevokeKey = ref<PackKey | null>(null)
const revoking = ref(false)

async function doRevokeKey() {
  if (!confirmRevokeKey.value) return
  revoking.value = true
  try {
    await revokeKey(confirmRevokeKey.value.hashid)
    toast.add({ title: 'Chave revogada', color: 'success' })
    confirmRevokeKey.value = null
    await refreshKeys()
  } catch (e) {
    toast.add({ title: apiMessage(e, 'Erro ao revogar chave'), color: 'error' })
  } finally {
    revoking.value = false
  }
}

function formatDate(iso: string | null) {
  if (!iso) return '-'
  return new Date(iso).toLocaleString('pt-BR', {
    day: '2-digit', month: '2-digit', year: 'numeric', hour: '2-digit', minute: '2-digit'
  })
}
</script>

<template>
  <div>
    <div class="flex items-center justify-between mb-6">
      <div>
        <h1 class="text-xl font-bold text-white">
          Content Packs
        </h1>
        <p class="text-xs text-white/35 mt-1">
          Pacotes de conteúdo assinados, versões e chaves públicas
        </p>
      </div>
      <button
        class="flex items-center gap-2 px-4 py-2 rounded-lg text-xs font-semibold bg-white text-black hover:bg-white/90 transition-all"
        @click="showPackForm = true"
      >
        <UIcon
          name="i-lucide-plus"
          class="w-4 h-4"
        />
        Novo pack
      </button>
    </div>

    <!-- Lista de packs -->
    <div class="rounded-xl border border-white/[0.06] overflow-hidden mb-10">
      <table class="w-full text-xs">
        <thead>
          <tr class="border-b border-white/[0.06] text-left text-white/30 uppercase tracking-widest">
            <th class="px-4 py-3 font-semibold">
              Pack
            </th>
            <th class="px-4 py-3 font-semibold hidden sm:table-cell">
              Nível
            </th>
            <th class="px-4 py-3 font-semibold">
              Status
            </th>
            <th class="px-4 py-3 font-semibold hidden md:table-cell">
              Versão atual
            </th>
            <th class="px-4 py-3 font-semibold hidden md:table-cell tabular-nums">
              Versões
            </th>
            <th class="px-4 py-3 font-semibold text-right">
              Ações
            </th>
          </tr>
        </thead>
        <tbody>
          <template
            v-for="pack in packs"
            :key="pack.hashid"
          >
            <tr class="border-b border-white/[0.04] hover:bg-white/[0.02] transition-colors">
              <td class="px-4 py-3">
                <button
                  class="flex items-center gap-2 text-left"
                  @click="toggleExpand(pack.hashid)"
                >
                  <UIcon
                    :name="expandedId === pack.hashid ? 'i-lucide-chevron-down' : 'i-lucide-chevron-right'"
                    class="w-3.5 h-3.5 text-white/40"
                  />
                  <span>
                    <span class="block text-white/80 font-medium">{{ pack.name }}</span>
                    <span class="block font-mono text-[10px] text-white/30">{{ pack.slug }}</span>
                  </span>
                </button>
              </td>
              <td class="px-4 py-3 text-white/50 hidden sm:table-cell">
                {{ tierLabel(pack.access_level) }}
              </td>
              <td class="px-4 py-3">
                <span
                  class="inline-flex items-center px-2 py-0.5 rounded-full text-[10px] font-semibold"
                  :class="pack.status === 'published'
                    ? 'bg-green-500/10 text-green-400'
                    : pack.status === 'archived'
                      ? 'bg-red-500/10 text-red-400'
                      : 'bg-yellow-500/10 text-yellow-400'"
                >
                  {{ pack.status }}
                </span>
              </td>
              <td class="px-4 py-3 text-white/50 hidden md:table-cell font-mono">
                {{ currentVersion(pack)?.version ?? '-' }}
              </td>
              <td class="px-4 py-3 text-white/50 hidden md:table-cell tabular-nums">
                {{ versionCount(pack) }}
              </td>
              <td class="px-4 py-3 text-right">
                <div class="flex items-center justify-end gap-2">
                  <button
                    class="p-1.5 rounded-lg text-white/25 hover:text-white hover:bg-white/[0.05] transition-all"
                    title="Enviar versão"
                    @click="openUpload(pack)"
                  >
                    <UIcon
                      name="i-lucide-upload"
                      class="w-3.5 h-3.5"
                    />
                  </button>
                  <button
                    class="px-2 py-1 rounded-lg text-[10px] font-semibold text-white/50 hover:text-white hover:bg-white/[0.05] transition-all"
                    @click="togglePublish(pack)"
                  >
                    {{ pack.status === 'published' ? 'Despublicar' : 'Publicar' }}
                  </button>
                </div>
              </td>
            </tr>
            <tr
              v-if="expandedId === pack.hashid"
              class="border-b border-white/[0.04] bg-white/[0.015]"
            >
              <td
                colspan="6"
                class="px-4 py-4"
              >
                <p
                  v-if="pack.description"
                  class="text-white/50 mb-4"
                >
                  {{ pack.description }}
                </p>
                <p class="text-[10px] font-bold tracking-widest uppercase text-white/30 mb-2">
                  Versões
                </p>
                <div
                  v-if="(pack.content_pack_versions?.length ?? 0) === 0"
                  class="text-white/25"
                >
                  Nenhuma versão enviada.
                </div>
                <div
                  v-for="v in pack.content_pack_versions"
                  v-else
                  :key="v.hashid"
                  class="rounded-lg border border-white/[0.06] bg-white/[0.02] p-3 mb-2"
                >
                  <div class="flex flex-wrap items-center gap-x-6 gap-y-1">
                    <span class="font-mono text-white/80">v{{ v.version }}</span>
                    <span
                      class="text-[10px] font-bold tracking-widest uppercase"
                      :class="versionStatusClass(v.status)"
                    >
                      {{ v.status }}
                    </span>
                    <span class="text-white/35">api_version: <span class="text-white/55 tabular-nums">{{ v.api_version ?? '-' }}</span></span>
                    <span class="text-white/35">min_platform: <span class="text-white/55">{{ v.min_platform_version ?? '-' }}</span></span>
                    <span class="text-white/35">{{ formatDate(v.created_at) }}</span>
                  </div>
                  <div class="mt-2 flex flex-wrap items-center gap-x-6 gap-y-1">
                    <span
                      class="text-white/35"
                      title="Fingerprint da chave que assinou"
                    >
                      chave:
                      <span class="font-mono text-[10px] text-white/55 break-all">{{ v.key_fingerprint ?? 'nao assinada' }}</span>
                    </span>
                  </div>
                  <p
                    v-if="v.error_message"
                    class="mt-2 text-red-400/80 whitespace-pre-wrap"
                  >
                    {{ v.error_message }}
                  </p>
                </div>
                <p class="text-[10px] text-white/20 mt-1">
                  Logs detalhados do import não são expostos pela API.
                </p>
              </td>
            </tr>
          </template>
          <tr v-if="!packs?.length">
            <td
              colspan="6"
              class="px-4 py-8 text-center text-white/25"
            >
              Nenhum pack cadastrado.
            </td>
          </tr>
        </tbody>
      </table>
    </div>

    <!-- Chaves publicas -->
    <div class="flex items-center justify-between mb-4">
      <div>
        <h2 class="text-sm font-bold text-white">
          Chaves públicas
        </h2>
        <p class="text-xs text-white/35 mt-1">
          Chaves Ed25519 que assinam os packs (somente material público)
        </p>
      </div>
      <button
        class="flex items-center gap-2 px-4 py-2 rounded-lg text-xs font-semibold bg-white text-black hover:bg-white/90 transition-all"
        @click="showKeyForm = true"
      >
        <UIcon
          name="i-lucide-key-round"
          class="w-4 h-4"
        />
        Registrar chave
      </button>
    </div>

    <div class="rounded-xl border border-white/[0.06] overflow-hidden">
      <table class="w-full text-xs">
        <thead>
          <tr class="border-b border-white/[0.06] text-left text-white/30 uppercase tracking-widest">
            <th class="px-4 py-3 font-semibold">
              Nome
            </th>
            <th class="px-4 py-3 font-semibold">
              Fingerprint
            </th>
            <th class="px-4 py-3 font-semibold hidden sm:table-cell">
              Owner
            </th>
            <th class="px-4 py-3 font-semibold">
              Status
            </th>
            <th class="px-4 py-3 font-semibold text-right">
              Ações
            </th>
          </tr>
        </thead>
        <tbody>
          <tr
            v-for="key in keys"
            :key="key.hashid"
            class="border-b border-white/[0.04] hover:bg-white/[0.02] transition-colors"
          >
            <td class="px-4 py-3 text-white/70">
              {{ key.name }}
            </td>
            <td class="px-4 py-3">
              <span class="font-mono text-[10px] text-white/50 break-all">{{ key.fingerprint }}</span>
            </td>
            <td class="px-4 py-3 text-white/50 hidden sm:table-cell">
              {{ key.owner_email || '-' }}
            </td>
            <td class="px-4 py-3">
              <span
                v-if="key.revoked"
                class="inline-flex items-center px-2 py-0.5 rounded-full text-[10px] font-semibold bg-red-500/10 text-red-400"
              >
                Revogada
              </span>
              <span
                v-else
                class="inline-flex items-center px-2 py-0.5 rounded-full text-[10px] font-semibold bg-green-500/10 text-green-400"
              >
                Ativa
              </span>
            </td>
            <td class="px-4 py-3 text-right">
              <button
                v-if="!key.revoked"
                class="p-1.5 rounded-lg text-white/25 hover:text-red-400 hover:bg-red-500/10 transition-all"
                title="Revogar"
                @click="confirmRevokeKey = key"
              >
                <UIcon
                  name="i-lucide-ban"
                  class="w-3.5 h-3.5"
                />
              </button>
            </td>
          </tr>
          <tr v-if="!keys?.length">
            <td
              colspan="5"
              class="px-4 py-8 text-center text-white/25"
            >
              Nenhuma chave registrada.
            </td>
          </tr>
        </tbody>
      </table>
    </div>

    <!-- Modal: novo pack -->
    <Teleport to="body">
      <Transition name="fade">
        <div
          v-if="showPackForm"
          class="fixed inset-0 z-50 flex items-center justify-center bg-black/70 backdrop-blur-sm p-4"
          @click.self="showPackForm = false"
        >
          <div
            class="w-full max-w-md rounded-2xl p-6 shadow-2xl"
            style="background: linear-gradient(150deg, rgba(20,20,20,0.98), rgba(10,10,10,0.98)); border: 1px solid rgba(255,255,255,0.08);"
          >
            <h2 class="text-sm font-bold text-white mb-4">
              Novo content pack
            </h2>
            <div class="space-y-4">
              <UInput
                v-model="packForm.slug"
                placeholder="slug (ex: crypto-101)"
                size="sm"
                class="w-full font-mono"
              />
              <UInput
                v-model="packForm.name"
                placeholder="Título"
                size="sm"
                class="w-full"
              />
              <UTextarea
                v-model="packForm.description"
                placeholder="Descrição"
                size="sm"
                class="w-full"
              />
              <UInput
                v-model="packForm.author"
                placeholder="Autor"
                size="sm"
                class="w-full"
              />
              <select
                v-model="packForm.access_level"
                class="w-full bg-[#18181b] border border-white/[0.08] rounded-lg px-3 py-2 text-xs text-white/70"
              >
                <option value="free">
                  Gratuito
                </option>
                <option value="essential">
                  Essencial
                </option>
                <option value="complete">
                  Completo
                </option>
              </select>
            </div>
            <div class="flex items-center justify-end gap-3 mt-6">
              <button
                class="px-4 py-2 rounded-lg text-xs text-white/50 hover:text-white transition-colors"
                @click="showPackForm = false"
              >
                Cancelar
              </button>
              <button
                class="px-4 py-2 rounded-lg text-xs font-semibold bg-white text-black hover:bg-white/90 transition-all disabled:opacity-50"
                :disabled="savingPack || !packForm.slug.trim() || !packForm.name.trim()"
                @click="submitPack"
              >
                {{ savingPack ? 'Salvando...' : 'Criar' }}
              </button>
            </div>
          </div>
        </div>
      </Transition>
    </Teleport>

    <!-- Modal: upload de versao -->
    <Teleport to="body">
      <Transition name="fade">
        <div
          v-if="uploadTarget"
          class="fixed inset-0 z-50 flex items-center justify-center bg-black/70 backdrop-blur-sm p-4"
          @click.self="uploadTarget = null"
        >
          <div
            class="w-full max-w-md rounded-2xl p-6 shadow-2xl"
            style="background: linear-gradient(150deg, rgba(20,20,20,0.98), rgba(10,10,10,0.98)); border: 1px solid rgba(255,255,255,0.08);"
          >
            <h2 class="text-sm font-bold text-white mb-1">
              Enviar versão
            </h2>
            <p class="text-xs text-white/40 mb-4">
              {{ uploadTarget.name }}
            </p>
            <div class="space-y-4">
              <UInput
                v-model="uploadVersionText"
                placeholder="Versão (ex: 1.2.0)"
                size="sm"
                class="w-full font-mono"
              />
              <input
                type="file"
                accept=".zip,application/zip"
                class="block w-full text-xs text-white/60 file:mr-3 file:rounded-lg file:border-0 file:bg-white/10 file:px-3 file:py-1.5 file:text-xs file:text-white hover:file:bg-white/20"
                @change="onFileSelect"
              >
            </div>
            <div class="flex items-center justify-end gap-3 mt-6">
              <button
                class="px-4 py-2 rounded-lg text-xs text-white/50 hover:text-white transition-colors"
                @click="uploadTarget = null"
              >
                Cancelar
              </button>
              <button
                class="px-4 py-2 rounded-lg text-xs font-semibold bg-white text-black hover:bg-white/90 transition-all disabled:opacity-50"
                :disabled="uploading || !uploadFile || !uploadVersionText.trim()"
                @click="submitUpload"
              >
                {{ uploading ? 'Enviando...' : 'Enviar' }}
              </button>
            </div>
          </div>
        </div>
      </Transition>
    </Teleport>

    <!-- Modal: registrar chave -->
    <Teleport to="body">
      <Transition name="fade">
        <div
          v-if="showKeyForm"
          class="fixed inset-0 z-50 flex items-center justify-center bg-black/70 backdrop-blur-sm p-4"
          @click.self="showKeyForm = false"
        >
          <div
            class="w-full max-w-md rounded-2xl p-6 shadow-2xl"
            style="background: linear-gradient(150deg, rgba(20,20,20,0.98), rgba(10,10,10,0.98)); border: 1px solid rgba(255,255,255,0.08);"
          >
            <h2 class="text-sm font-bold text-white mb-4">
              Registrar chave pública
            </h2>
            <div class="space-y-4">
              <UInput
                v-model="keyForm.name"
                placeholder="Nome (ex: Equipe Conteúdo)"
                size="sm"
                class="w-full"
              />
              <UInput
                v-model="keyForm.owner_email"
                placeholder="Email do responsável"
                size="sm"
                class="w-full"
              />
              <UTextarea
                v-model="keyForm.public_key"
                placeholder="Cole aqui a chave pública PEM (-----BEGIN PUBLIC KEY-----)"
                :rows="5"
                size="sm"
                class="w-full font-mono"
              />
            </div>
            <div class="flex items-center justify-end gap-3 mt-6">
              <button
                class="px-4 py-2 rounded-lg text-xs text-white/50 hover:text-white transition-colors"
                @click="showKeyForm = false"
              >
                Cancelar
              </button>
              <button
                class="px-4 py-2 rounded-lg text-xs font-semibold bg-white text-black hover:bg-white/90 transition-all disabled:opacity-50"
                :disabled="savingKey || !keyForm.name.trim() || !keyForm.public_key.trim()"
                @click="submitKey"
              >
                {{ savingKey ? 'Salvando...' : 'Registrar' }}
              </button>
            </div>
          </div>
        </div>
      </Transition>
    </Teleport>

    <!-- Modal: confirmar revogacao -->
    <Teleport to="body">
      <Transition name="fade">
        <div
          v-if="confirmRevokeKey"
          class="fixed inset-0 z-50 flex items-center justify-center bg-black/70 backdrop-blur-sm p-4"
          @click.self="confirmRevokeKey = null"
        >
          <div
            class="w-full max-w-sm rounded-2xl p-6 shadow-2xl"
            style="background: linear-gradient(150deg, rgba(20,20,20,0.98), rgba(10,10,10,0.98)); border: 1px solid rgba(255,255,255,0.08);"
          >
            <h2 class="text-sm font-bold text-white mb-2">
              Revogar chave
            </h2>
            <p class="text-xs text-white/50 mb-4">
              Revogar a chave <span class="text-white/80">{{ confirmRevokeKey.name }}</span>? Versões futuras não poderão ser assinadas por ela.
            </p>
            <div class="flex items-center justify-end gap-3">
              <button
                class="px-4 py-2 rounded-lg text-xs text-white/50 hover:text-white transition-colors"
                @click="confirmRevokeKey = null"
              >
                Cancelar
              </button>
              <button
                class="px-4 py-2 rounded-lg text-xs font-semibold bg-red-600 text-white hover:bg-red-500 transition-all disabled:opacity-50"
                :disabled="revoking"
                @click="doRevokeKey"
              >
                {{ revoking ? 'Revogando...' : 'Revogar' }}
              </button>
            </div>
          </div>
        </div>
      </Transition>
    </Teleport>
  </div>
</template>
