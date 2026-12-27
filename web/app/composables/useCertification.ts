export function useCertification() {
  const { $api } = useApi()

  interface Certification {
    hashid: string
    slug: string
    title: string
    abbreviation: string
    description: string
    exam_duration_days: number
    report_deadline_days: number
    passing_score: number
    voucher_price: number | null
    voucher_max_attempts: number
    voucher_validity_days: number
    status: string
    badge_image_url: string | null
    required_path: { hashid: string, title: string, slug: string } | null
  }

  interface Eligibility {
    eligible: boolean
    percentage: number
    completed_count: number
    total_count: number
    missing_lessons: Array<{ lesson_id: string, title: string }>
    certified: boolean
    certificate_code: string | null
  }

  async function fetchCertification(slug: string) {
    return $api<Certification>(`/v1/certifications/${slug}`)
  }

  async function fetchAll() {
    return $api<Certification[]>('/v1/certifications')
  }

  async function checkEligibility(slug: string) {
    return $api<Eligibility>(`/v1/certifications/${slug}/eligibility`)
  }

  return { fetchCertification, fetchAll, checkEligibility }
}
