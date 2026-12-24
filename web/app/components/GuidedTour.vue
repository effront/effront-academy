<script setup lang="ts">
import { onBeforeUnmount, onMounted, nextTick, ref, computed, toRef, watch } from 'vue'
import { useGuidedTour, type GuidedTourStep } from '~/composables/useGuidedTour'

const props = defineProps<{
  lessonHashid: string
  steps: GuidedTourStep[]
}>()

const {
  active,
  currentStep,
  currentIndex,
  total,
  isFirst,
  isLast,
  start,
  next,
  prev,
  skip
} = useGuidedTour(props.lessonHashid, toRef(props, 'steps'))

interface Rect {
  top: number
  left: number
  width: number
  height: number
}

const SPOTLIGHT_PADDING = 8
const BALLOON_GAP = 14

const targetRect = ref<Rect | null>(null)
const balloonRef = ref<HTMLElement | null>(null)

function readRect(selector: string): Rect | null {
  let el: Element | null = null
  try {
    // selector vem de conteudo de aula - usado so como dado em querySelector
    el = document.querySelector(selector)
  } catch {
    el = null
  }
  if (!el) return null
  const r = el.getBoundingClientRect()
  return { top: r.top, left: r.left, width: r.width, height: r.height }
}

function updateRect(): void {
  const selector = currentStep.value?.target
  if (!selector) {
    targetRect.value = null
    return
  }
  targetRect.value = readRect(selector)
}

function locateTarget(): void {
  const selector = currentStep.value?.target
  if (!selector) {
    targetRect.value = null
    return
  }
  let el: Element | null = null
  try {
    el = document.querySelector(selector)
  } catch {
    el = null
  }
  if (el) el.scrollIntoView({ behavior: 'smooth', block: 'center' })
  void nextTick(() => {
    updateRect()
  })
}

const spotlightStyle = computed(() => {
  const r = targetRect.value
  if (!r) return undefined
  return {
    top: `${r.top - SPOTLIGHT_PADDING}px`,
    left: `${r.left - SPOTLIGHT_PADDING}px`,
    width: `${r.width + SPOTLIGHT_PADDING * 2}px`,
    height: `${r.height + SPOTLIGHT_PADDING * 2}px`
  }
})

function placementStyle(placement: string, r: Rect): Record<string, string> {
  if (placement === 'top') {
    return { top: `${r.top - BALLOON_GAP}px`, left: `${r.left}px`, transform: 'translateY(-100%)' }
  }
  if (placement === 'left') {
    return { top: `${r.top}px`, left: `${r.left - BALLOON_GAP}px`, transform: 'translateX(-100%)' }
  }
  if (placement === 'right') {
    return { top: `${r.top}px`, left: `${r.left + r.width + BALLOON_GAP}px` }
  }
  return { top: `${r.top + r.height + BALLOON_GAP}px`, left: `${r.left}px` }
}

const isCentered = computed(() => !targetRect.value)

const balloonStyle = computed(() => {
  const r = targetRect.value
  if (!r) return undefined
  return placementStyle(currentStep.value?.placement ?? 'bottom', r)
})

function trapFocus(e: KeyboardEvent): void {
  const root = balloonRef.value
  if (!root) return
  const focusables = root.querySelectorAll<HTMLElement>(
    'button, [href], input, select, textarea, [tabindex]:not([tabindex="-1"])'
  )
  const first = focusables.item(0)
  const last = focusables.item(focusables.length - 1)
  if (!first || !last) {
    e.preventDefault()
    root.focus()
    return
  }
  const here = document.activeElement
  if (e.shiftKey && (here === first || here === root)) {
    e.preventDefault()
    last.focus()
  } else if (!e.shiftKey && here === last) {
    e.preventDefault()
    first.focus()
  }
}

function onKeydown(e: KeyboardEvent): void {
  if (!active.value) return
  if (e.key === 'Escape') {
    e.preventDefault()
    skip()
    return
  }
  if (e.key === 'ArrowRight') {
    e.preventDefault()
    next()
    return
  }
  if (e.key === 'ArrowLeft') {
    e.preventDefault()
    prev()
    return
  }
  if (e.key === 'Tab') trapFocus(e)
}

watch(currentStep, () => {
  if (active.value) locateTarget()
})

watch(active, (value) => {
  if (!value) return
  locateTarget()
  nextTick(() => {
    balloonRef.value?.focus()
  })
})

onMounted(() => {
  window.addEventListener('scroll', updateRect, true)
  window.addEventListener('resize', updateRect)
  window.addEventListener('keydown', onKeydown)
  nextTick(() => {
    start()
  })
})

onBeforeUnmount(() => {
  window.removeEventListener('scroll', updateRect, true)
  window.removeEventListener('resize', updateRect)
  window.removeEventListener('keydown', onKeydown)
})
</script>

<template>
  <Teleport to="body">
    <div
      v-if="active && currentStep"
      class="fixed inset-0 z-[100]"
      role="presentation"
    >
      <!-- Overlay: modal centralizado (sem alvo) -->
      <div
        v-if="isCentered"
        class="absolute inset-0 bg-black/70"
      />
      <!-- Overlay: spotlight recortando o alvo -->
      <div
        v-else
        class="ef-tour-spotlight"
        :style="spotlightStyle"
      />

      <!-- Balao -->
      <div
        ref="balloonRef"
        role="dialog"
        aria-modal="true"
        aria-labelledby="ef-tour-title"
        aria-describedby="ef-tour-body"
        tabindex="-1"
        class="absolute w-[min(22rem,calc(100vw-2rem))] rounded-xl border border-white/[0.12] bg-[#0d0d0d] p-5 shadow-2xl outline-none"
        :class="isCentered ? 'left-1/2 top-1/2 -translate-x-1/2 -translate-y-1/2' : ''"
        :style="isCentered ? undefined : balloonStyle"
      >
        <p class="mb-3 text-[10px] font-bold uppercase tracking-widest text-white/30 tabular-nums">
          Passo {{ currentIndex + 1 }} de {{ total }}
        </p>
        <h2
          id="ef-tour-title"
          class="mb-2 text-base font-bold tracking-tight text-white"
        >
          {{ currentStep.title }}
        </h2>
        <p
          id="ef-tour-body"
          class="mb-5 text-sm leading-relaxed text-white/60"
        >
          {{ currentStep.body }}
        </p>

        <div class="flex items-center justify-between gap-3">
          <button
            type="button"
            class="text-xs font-medium text-white/35 transition-colors hover:text-white/60"
            @click="skip"
          >
            Pular
          </button>

          <div class="flex items-center gap-2">
            <UButton
              v-if="!isFirst"
              size="sm"
              color="neutral"
              variant="ghost"
              label="Voltar"
              @click="prev"
            />
            <UButton
              size="sm"
              color="neutral"
              variant="solid"
              :label="isLast ? 'Concluir' : 'Próximo'"
              @click="next"
            />
          </div>
        </div>
      </div>
    </div>
  </Teleport>
</template>

<style scoped>
.ef-tour-spotlight {
  position: absolute;
  border-radius: 8px;
  box-shadow: 0 0 0 9999px rgba(0, 0, 0, 0.7);
  transition: all 0.25s ease;
  pointer-events: none;
}
</style>
