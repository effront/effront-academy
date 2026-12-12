interface LearningPath {
  hashid: string
  title: string
  slug: string
  description: string
  difficulty: string
  estimated_hours: number
  lessons?: Array<{ hashid: string }>
}

interface InterestOption {
  key: string
  label: string
  icon: string
  description: string
}

const INTEREST_OPTIONS: InterestOption[] = [
  { key: 'fundamentos', label: 'Fundamentos', icon: 'i-lucide-book-open', description: 'Bases de TI e segurança' },
  { key: 'redes', label: 'Redes', icon: 'i-lucide-network', description: 'Protocolos e infraestrutura' },
  { key: 'web-hacking', label: 'Web Hacking', icon: 'i-lucide-globe', description: 'Vulnerabilidades web' },
  { key: 'criptografia', label: 'Criptografia', icon: 'i-lucide-lock', description: 'Cifras, TLS e PKI' },
  { key: 'forense', label: 'Forense Digital', icon: 'i-lucide-search', description: 'Análise e investigação' },
  { key: 'red-team', label: 'Red Team', icon: 'i-lucide-target', description: 'Simulação de ataques' }
]

const INTEREST_TO_PATH = new Map([
  ['fundamentos', ['fundamentos-ti-seguranca']],
  ['redes', ['fundamentos-ti-seguranca', 'seguranca-ofensiva-essencial']],
  ['web-hacking', ['pentest-web', 'do-zero-ao-pentest']],
  ['criptografia', ['criptografia-tls-pqc']],
  ['forense', ['seguranca-ofensiva-essencial']],
  ['red-team', ['red-team-fundamentals', 'do-zero-ao-pentest']]
])

const DEFAULT_DIFFICULTY = { label: 'Iniciante', color: 'text-green-400', bg: 'bg-green-500/10 border-green-500/20' }

const DIFFICULTY_CONFIG = new Map([
  ['beginner', DEFAULT_DIFFICULTY],
  ['intermediate', { label: 'Intermediário', color: 'text-yellow-400', bg: 'bg-yellow-500/10 border-yellow-500/20' }],
  ['advanced', { label: 'Avançado', color: 'text-red-400', bg: 'bg-red-500/10 border-red-500/20' }]
])

export function useOnboarding() {
  const { $api } = useApi()
  const toast = useToast()

  const interests = ref<string[]>([])
  const allPaths = ref<LearningPath[]>([])
  const pathsLoading = ref(false)
  const pathsError = ref('')
  const enrollingSlug = ref<string | null>(null)
  const enrolledSlugs = ref<Set<string>>(new Set())

  function toggleInterest(key: string) {
    const idx = interests.value.indexOf(key)
    if (idx >= 0) {
      interests.value.splice(idx, 1)
    } else {
      interests.value.push(key)
    }
  }

  function isInterestSelected(key: string): boolean {
    return interests.value.includes(key)
  }

  function getDifficulty(level: string) {
    return DIFFICULTY_CONFIG.get(level) ?? DEFAULT_DIFFICULTY
  }

  const recommendedPaths = computed(() => {
    if (!allPaths.value.length) return []
    if (!interests.value.length) return allPaths.value.slice(0, 3)

    const scores = new Map<string, number>()
    for (const interest of interests.value) {
      for (const slug of (INTEREST_TO_PATH.get(interest) ?? [])) {
        scores.set(slug, (scores.get(slug) || 0) + 1)
      }
    }

    return [...allPaths.value]
      .filter(p => (scores.get(p.slug) || 0) > 0)
      .sort((a, b) => (scores.get(b.slug) || 0) - (scores.get(a.slug) || 0))
      .slice(0, 3)
  })

  function fetchPaths(): void {
    pathsLoading.value = true
    pathsError.value = ''
    const emptyEnrollments: Array<{ learning_path: { slug: string } }> = []
    Promise.all([
      $api<LearningPath[]>('/v1/learning_paths'),
      $api<Array<{ learning_path: { slug: string } }>>('/v1/enrollments')
        .catch(() => emptyEnrollments)
    ])
      .then(([pathsResult, enrollmentsResult]) => {
        allPaths.value = pathsResult
        const enrolled = new Set(enrolledSlugs.value)
        for (const enrollment of enrollmentsResult) {
          enrolled.add(enrollment.learning_path.slug)
        }
        enrolledSlugs.value = enrolled
      })
      .catch(() => {
        pathsError.value = 'Erro ao carregar trilhas disponíveis'
      })
      .finally(() => {
        pathsLoading.value = false
      })
  }

  async function enrollInPath(slug: string) {
    enrollingSlug.value = slug
    try {
      await $api(`/v1/learning_paths/${slug}/enroll`, { method: 'POST' })
      enrolledSlugs.value = new Set([...enrolledSlugs.value, slug])
    } catch (e: unknown) {
      const err = e as { status: number, statusCode: number, data: { error: { message: string } } }
      const status = err.status || err.statusCode || 0
      const message = err.data.error.message.toLowerCase()
      if (status === 409 || message.includes('already') || message.includes('enrolled')) {
        enrolledSlugs.value = new Set([...enrolledSlugs.value, slug])
      } else {
        toast.add({ title: 'Erro ao se inscrever na trilha', color: 'error' })
      }
    } finally {
      enrollingSlug.value = null
    }
  }

  return {
    interests,
    interestOptions: INTEREST_OPTIONS,
    allPaths,
    pathsLoading,
    pathsError,
    enrollingSlug,
    enrolledSlugs,
    toggleInterest,
    isInterestSelected,
    getDifficulty,
    recommendedPaths,
    fetchPaths,
    enrollInPath
  }
}
