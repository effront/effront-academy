export interface RecommendedHero {
  slug: string
  title: string
  reason: string
  eta: string | null
  focus: string | null
  xp_reward: number | null
}

export interface RecommendedItem {
  slug: string
  title?: string
  reason: string
  eta: string | null
  difficulty: string | null
  focus: string | null
  tag_role: string | null
  xp_reward: number | null
}

export interface RecommendationStats {
  rank: string | null
  next_rank: string | null
  total_xp: number
  solve_streak: number
}

export interface RecommendationsPayload {
  hero: RecommendedHero | null
  recommended: RecommendedItem[]
  stats: RecommendationStats | null
}

const EMPTY: RecommendationsPayload = { hero: null, recommended: [], stats: null }

export function useRecommendations() {
  const { $api } = useApi()

  const recommendations = useState<RecommendationsPayload>('recommendations', () => ({ ...EMPTY }))

  function fetchRecommendations(): Promise<RecommendationsPayload> {
    return $api<RecommendationsPayload>('/v1/recommendations')
      .then((data) => {
        recommendations.value = {
          hero: data.hero ?? null,
          recommended: data.recommended ?? [],
          stats: data.stats ?? null
        }
        return recommendations.value
      })
      .catch(() => {
        // Fallback gracioso: endpoint ainda não disponível ou servidor fora
        recommendations.value = { ...EMPTY }
        return recommendations.value
      })
  }

  return { recommendations, fetchRecommendations }
}
