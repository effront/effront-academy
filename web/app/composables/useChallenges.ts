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

export type ChallengeSessionStatus = 'provisioning' | 'running' | 'stopped' | 'expired' | 'error'

export interface ChallengeSession {
  id: string
  status: ChallengeSessionStatus
  subdomain: string | null
  url: string | null
  expires_at: string | null
}

export interface SubmitResult {
  correct: boolean
  already_solved: boolean
  xp_awarded: number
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

  function startChallenge(slug: string): Promise<ChallengeSession> {
    return $api<{ session: ChallengeSession }>(`/v1/challenges/${slug}/start`, { method: 'POST' })
      .then(res => res.session)
  }

  function getChallengeSession(slug: string): Promise<ChallengeSession | null> {
    return $api<{ session: ChallengeSession | null }>(`/v1/challenges/${slug}/session`)
      .then(res => res.session)
  }

  function stopChallenge(slug: string): Promise<void> {
    return $api(`/v1/challenges/${slug}/stop`, { method: 'POST' }).then(() => undefined)
  }

  function submitFlag(slug: string, flag: string): Promise<SubmitResult> {
    return $api<SubmitResult>(`/v1/challenges/${slug}/submit`, { method: 'POST', body: { flag } })
  }

  return { fetchChallenges, startChallenge, getChallengeSession, stopChallenge, submitFlag }
}
