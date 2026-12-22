export function useExamVoucher() {
  const { $api } = useApi()

  interface ExamVoucher {
    hashid: string
    code: string
    status: string
    max_attempts: number
    attempts_used: number
    attempts_remaining: number
    available: boolean
    source: string
    purchased_at: string
    expires_at: string
    redeemed_at: string | null
    certification: { hashid: string, title: string, abbreviation: string }
  }

  async function fetchVouchers() {
    return $api<ExamVoucher[]>('/v1/exam_vouchers')
  }

  async function fetchVoucher(code: string) {
    return $api<ExamVoucher>(`/v1/exam_vouchers/${code}`)
  }

  return { fetchVouchers, fetchVoucher }
}
