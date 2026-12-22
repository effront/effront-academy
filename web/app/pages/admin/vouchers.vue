<script setup lang="ts">
definePageMeta({ middleware: ['auth', 'admin'], layout: 'admin' })

const { $api } = useApi()
const toast = useToast()

interface AdminVoucher {
  hashid: string
  code: string
  status: string
  max_attempts: number
  attempts_used: number
  source: string
  purchased_at: string
  expires_at: string
  redeemed_at: string | null
  user: { id: string, name: string, email: string } | null
  certification: { hashid: string, title: string, abbreviation: string }
}

interface AdminCertification {
  hashid: string
  slug: string
  title: string
  abbreviation: string
}

const { data: vouchers, refresh } = useAsyncData('admin-vouchers', () =>
  $api<AdminVoucher[]>('/v1/admin/exam_vouchers'),
{ server: false }
)

const { data: certifications } = useAsyncData('admin-voucher-certs', () =>
  $api<AdminCertification[]>('/v1/admin/certifications'),
{ server: false }
)

const statusColor = new Map<string, string>([
  ['unused', 'text-green-400'],
  ['active', 'text-blue-400'],
  ['redeemed', 'text-yellow-400'],
  ['exhausted', 'text-neutral-400'],
  ['expired', 'text-red-400']
])

const stats = computed(() => {
  const list = vouchers.value ?? []
  return {
    total: list.length,
    unused: list.filter(v => v.status === 'unused').length,
    redeemed: list.filter(v => v.status === 'redeemed' || v.status === 'active').length,
    expired: list.filter(v => v.status === 'expired' || v.status === 'exhausted').length
  }
})

const showForm = ref(false)
const saving = ref(false)

const form = reactive({
  user_email: '',
  certification_slug: '',
  source: 'manual'
})

function openCreate() {
  form.user_email = ''
  form.certification_slug = certifications.value?.[0]?.slug ?? ''
  form.source = 'manual'
  showForm.value = true
}

async function save() {
  saving.value = true
  try {
    await $api('/v1/admin/exam_vouchers', {
      method: 'POST',
      body: {
        exam_voucher: {
          user_email: form.user_email,
          certification_slug: form.certification_slug,
          source: form.source || 'manual'
        }
      }
    })
    toast.add({ title: 'Voucher concedido', color: 'success' })
    showForm.value = false
    await refresh()
  } catch (e: unknown) {
    const err = e as Record<string, Record<string, Record<string, string> | string>>
    const errData = err?.data?.error
    const msg = (typeof errData === 'object' ? errData?.message : errData) || 'Erro ao conceder voucher'
    toast.add({ title: msg, color: 'error' })
  } finally {
    saving.value = false
  }
}
</script>

<template>
  <div>
    <h1 class="text-2xl font-bold tracking-tight text-white mb-6">
      Vouchers
    </h1>

    <!-- Stats cards -->
    <div class="grid grid-cols-2 sm:grid-cols-4 gap-4 mb-8">
      <div
        class="rounded-xl p-4"
        style="background: radial-gradient(120% 85% at 12% 0%, rgba(255,255,255,0.04), transparent 58%), rgba(255,255,255,0.015); border: 1px solid rgba(255,255,255,0.06);"
      >
        <p class="text-[10px] text-white/35 uppercase tracking-wider mb-1">
          Total
        </p>
        <p class="text-2xl font-bold text-white tabular-nums">
          {{ stats.total }}
        </p>
      </div>
      <div
        class="rounded-xl p-4"
        style="background: radial-gradient(120% 85% at 12% 0%, rgba(255,255,255,0.04), transparent 58%), rgba(255,255,255,0.015); border: 1px solid rgba(255,255,255,0.06);"
      >
        <p class="text-[10px] text-green-400/60 uppercase tracking-wider mb-1">
          Não utilizados
        </p>
        <p class="text-2xl font-bold text-green-400 tabular-nums">
          {{ stats.unused }}
        </p>
      </div>
      <div
        class="rounded-xl p-4"
        style="background: radial-gradient(120% 85% at 12% 0%, rgba(255,255,255,0.04), transparent 58%), rgba(255,255,255,0.015); border: 1px solid rgba(255,255,255,0.06);"
      >
        <p class="text-[10px] text-blue-400/60 uppercase tracking-wider mb-1">
          Resgatados
        </p>
        <p class="text-2xl font-bold text-blue-400 tabular-nums">
          {{ stats.redeemed }}
        </p>
      </div>
      <div
        class="rounded-xl p-4"
        style="background: radial-gradient(120% 85% at 12% 0%, rgba(255,255,255,0.04), transparent 58%), rgba(255,255,255,0.015); border: 1px solid rgba(255,255,255,0.06);"
      >
        <p class="text-[10px] text-red-400/60 uppercase tracking-wider mb-1">
          Expirados
        </p>
        <p class="text-2xl font-bold text-red-400 tabular-nums">
          {{ stats.expired }}
        </p>
      </div>
    </div>

    <div class="flex items-center justify-between mb-6">
      <p class="text-xs text-white/42 tabular-nums">
        {{ vouchers?.length || 0 }} vouchers
      </p>
      <UButton
        label="Conceder voucher"
        color="neutral"
        variant="outline"
        size="sm"
        @click="openCreate"
      />
    </div>

    <div class="overflow-x-auto">
      <table class="w-full text-sm">
        <thead>
          <tr class="border-b-2 border-[#27272a]">
            <th class="text-left font-semibold text-white p-3 bg-white/[0.03]">
              Código
            </th>
            <th class="text-left font-semibold text-white p-3 bg-white/[0.03]">
              Usuário
            </th>
            <th class="text-left font-semibold text-white p-3 bg-white/[0.03]">
              Certificação
            </th>
            <th class="text-left font-semibold text-white p-3 bg-white/[0.03]">
              Status
            </th>
            <th class="text-left font-semibold text-white p-3 bg-white/[0.03]">
              Tentativas
            </th>
            <th class="text-left font-semibold text-white p-3 bg-white/[0.03]">
              Expira
            </th>
          </tr>
        </thead>
        <tbody>
          <tr
            v-for="v in vouchers"
            :key="v.hashid"
            class="border-b border-white/[0.08] hover:bg-white/[0.03] transition-colors"
          >
            <td class="p-3">
              <span
                class="text-xs font-bold text-white font-mono tracking-wider"
                style="font-family: 'JetBrains Mono', monospace;"
              >
                {{ v.code }}
              </span>
            </td>
            <td class="p-3">
              <template v-if="v.user">
                <p class="text-white font-medium text-sm">
                  {{ v.user.name }}
                </p>
                <p class="text-neutral-500 text-xs font-mono">
                  {{ v.user.email }}
                </p>
              </template>
              <span
                v-else
                class="text-neutral-500 text-xs"
              >-</span>
            </td>
            <td class="p-3">
              <span
                class="text-[10.5px] font-bold tracking-widest uppercase text-white/60"
                style="font-family: 'JetBrains Mono', monospace;"
              >
                {{ v.certification.abbreviation }}
              </span>
            </td>
            <td class="p-3">
              <span
                class="text-[10.5px] font-bold tracking-widest uppercase"
                :class="statusColor.get(v.status) ?? 'text-white/45'"
              >
                {{ v.status }}
              </span>
            </td>
            <td class="p-3 text-neutral-400 text-xs tabular-nums font-mono">
              {{ v.attempts_used }}/{{ v.max_attempts }}
            </td>
            <td class="p-3 text-neutral-400 text-xs tabular-nums">
              {{ v.expires_at ? new Date(v.expires_at).toLocaleDateString('pt-BR') : '-' }}
            </td>
          </tr>
        </tbody>
      </table>
    </div>

    <p
      v-if="!vouchers?.length"
      class="text-sm text-white/42 mt-4"
    >
      Nenhum voucher encontrado.
    </p>

    <!-- Create voucher overlay -->
    <div
      v-if="showForm"
      class="fixed inset-0 z-50 flex items-center justify-center bg-black/70"
      @click.self="showForm = false"
    >
      <div class="bg-white/[0.03] border border-white/[0.08] rounded-lg p-6 w-full max-w-lg mx-4">
        <h2 class="text-lg font-bold text-white mb-6">
          Conceder voucher
        </h2>

        <form
          class="space-y-4"
          @submit.prevent="save"
        >
          <div>
            <label class="block text-xs font-bold tracking-widest uppercase text-white/42 mb-1">Email do usuário</label>
            <UInput
              v-model="form.user_email"
              placeholder="email@exemplo.com"
              size="sm"
              class="w-full"
            />
          </div>
          <div>
            <label class="block text-xs font-bold tracking-widest uppercase text-white/42 mb-1">Certificação</label>
            <select
              v-model="form.certification_slug"
              class="w-full bg-[#18181b] border border-[#27272a] rounded-md px-3 py-1.5 text-sm text-white focus:outline-none focus:border-white/40"
            >
              <option
                v-for="c in certifications"
                :key="c.hashid"
                :value="c.slug"
              >
                {{ c.abbreviation }} - {{ c.title }}
              </option>
            </select>
          </div>
          <div>
            <label class="block text-xs font-bold tracking-widest uppercase text-white/42 mb-1">Fonte</label>
            <UInput
              v-model="form.source"
              placeholder="manual, hotmart, promo..."
              size="sm"
              class="w-full"
            />
          </div>

          <div class="flex justify-end gap-3 pt-2">
            <UButton
              label="Cancelar"
              color="neutral"
              variant="ghost"
              size="sm"
              @click="showForm = false"
            />
            <UButton
              type="submit"
              label="Conceder"
              color="neutral"
              variant="outline"
              size="sm"
              :loading="saving"
            />
          </div>
        </form>
      </div>
    </div>
  </div>
</template>
