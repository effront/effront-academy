export interface Challenge {
  slug: string
  name: string
  category: string
  difficulty: string
  xp_reward: number | null
  is_free: boolean
  image_url: string | null
  total_solves?: number | null
}

export function useChallenges() {
  const { $api } = useApi()

  function fetchChallenges(): Promise<Challenge[]> {
    return $api<Challenge[] | { challenges: Challenge[] }>('/v1/challenges')
      .then((data) => {
        if (Array.isArray(data)) return data
        return data.challenges ?? []
      })
      .catch(() => [])
  }

  return { fetchChallenges }
}
