// Contrato do GET /v1/progress/summary.
// Fonte da verdade: api/app/services/learning/progress_summary.rb (#call).
// Mudou o payload no backend? Atualize estes tipos junto.

export type ProgressPeriod = 'week' | 'month' | 'total'

export interface ProgressRange {
  from: string | null // nulo quando period = 'total'
  to: string
  tz: string
}

export interface ProgressStreak {
  current: number
  longest: number
  freezes_available: number
  last_activity_date: string | null
  status: 'active' | 'frozen' | 'pending' | 'inactive'
}

// Mapa esparso data(local, YYYY-MM-DD) -> contagem. So dias com atividade.
export type ProgressActivity = Record<string, number>

export interface ProgressLessons {
  completed_total: number
  completed_in_period: number
}

export interface ProgressXp {
  total: number
  in_period: number
  previous_period: number
  delta_pct: number | null // nulo quando o periodo anterior teve 0 XP
}

export interface ProgressQuizByPath {
  slug: string
  title: string
  attempts: number
  pass_rate: number | null // 0..1
}

export interface ProgressQuizzes {
  attempts_in_period: number
  pass_rate: number | null // 0..1
  by_path: ProgressQuizByPath[]
}

export interface ProgressNextLesson {
  hashid: string
  title: string
}

export interface ProgressPath {
  slug: string
  title: string
  total: number
  completed: number
  percentage: number
  next_lesson: ProgressNextLesson | null
}

export interface ProgressCertification {
  slug: string
  title: string
  percentage: number
  missing_count: number
  eligible: boolean
}

export interface ProgressRanking {
  rank: number | null // nulo quando o usuario ainda nao tem XP
  total_xp: number
  level: number
  total_users: number
  percentile: number
  top_percent: number
}

export interface ProgressNextStep {
  type: 'lesson' | 'path'
  slug: string // slug da trilha-heroi
  title: string
  reason: string
  lesson_hashid: string | null
  lesson_title: string | null
}

export interface ProgressSummary {
  period: ProgressPeriod
  range: ProgressRange
  streak: ProgressStreak
  activity: ProgressActivity
  lessons: ProgressLessons
  xp: ProgressXp
  quizzes: ProgressQuizzes
  paths: ProgressPath[]
  certifications: ProgressCertification[]
  ranking: ProgressRanking
  next_step: ProgressNextStep | null
}
