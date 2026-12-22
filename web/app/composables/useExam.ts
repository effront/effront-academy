export interface ExamFlag {
  hashid: string
  label: string
  points: number
  submitted: boolean
  submitted_at: string | null
  order_position: number
}

export interface ExamAttempt {
  hashid: string
  attempt_number: number
  status: string
  score: number | null
  started_at: string
  lab_expires_at: string
  report_deadline: string
  report_submitted_at: string | null
  graded_at: string | null
  engagement_letter: string | null
  instructor_feedback: string | null
  current_score: number
  max_score: number
  flags_total: number
  flags_submitted: number
  certification: { hashid: string, title: string, abbreviation: string }
  // Presente apenas na view :detail (ex.: /v1/exam/current). Ausente na
  // listagem (#history) - use flags_total / flags_submitted em listas.
  flags?: ExamFlag[]
}

export interface FlagResult {
  correct: boolean
  points: number
  current_score: number
  max_score: number
}

export function useExam() {
  const { $api } = useApi()

  async function fetchCurrent() {
    return $api<ExamAttempt>('/v1/exam/current')
  }

  async function fetchHistory() {
    return $api<ExamAttempt[]>('/v1/exam/history')
  }

  async function startExam(voucherCode: string) {
    return $api<ExamAttempt>('/v1/exam/start', {
      method: 'POST',
      body: { voucher_code: voucherCode }
    })
  }

  async function submitFlag(flagId: string, value: string) {
    return $api<FlagResult>('/v1/exam/submit_flag', {
      method: 'POST',
      body: { flag_id: flagId, value }
    })
  }

  async function uploadReport(file: File) {
    const formData = new FormData()
    formData.append('report', file)
    return $api<{ url: string, submitted_at: string }>('/v1/exam/upload_report', {
      method: 'POST',
      body: formData
    })
  }

  async function fetchFlags() {
    return $api<ExamFlag[]>('/v1/exam/flags')
  }

  async function startRetake(voucherCode: string) {
    return $api<ExamAttempt>('/v1/exam/retake', {
      method: 'POST',
      body: { voucher_code: voucherCode }
    })
  }

  async function fetchLabStatus() {
    return $api<{ status: string, target_ips: Record<string, string>, resets_count: number, max_resets: number }>('/v1/exam/lab_status')
  }

  async function resetLab() {
    return $api<{ status: string, resets_count: number }>('/v1/exam/lab_reset', { method: 'POST' })
  }

  return { fetchCurrent, fetchHistory, startExam, submitFlag, uploadReport, fetchFlags, startRetake, fetchLabStatus, resetLab }
}
