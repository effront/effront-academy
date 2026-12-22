// Resolve o glyph de marca (simple-icons) da tecnologia dominante de um
// lab ou challenge, caindo para um ícone de categoria (lucide) e, por fim,
// um genérico. Map.get evita o "object injection sink" do Codacy.
const TECH_ICON = new Map<string, string>([
  ['php', 'i-simple-icons-php'],
  ['nodejs', 'i-simple-icons-nodedotjs'],
  ['node', 'i-simple-icons-nodedotjs'],
  ['express', 'i-simple-icons-express'],
  ['angular', 'i-simple-icons-angular'],
  ['react', 'i-simple-icons-react'],
  ['vue', 'i-simple-icons-vuedotjs'],
  ['java', 'i-simple-icons-openjdk'],
  ['spring', 'i-simple-icons-spring'],
  ['python', 'i-simple-icons-python'],
  ['django', 'i-simple-icons-django'],
  ['flask', 'i-simple-icons-flask'],
  ['ruby', 'i-simple-icons-ruby'],
  ['rails', 'i-simple-icons-rubyonrails'],
  ['go', 'i-simple-icons-go'],
  ['golang', 'i-simple-icons-go'],
  ['mysql', 'i-simple-icons-mysql'],
  ['sqlite', 'i-simple-icons-sqlite'],
  ['postgresql', 'i-simple-icons-postgresql'],
  ['mongodb', 'i-simple-icons-mongodb'],
  ['apache', 'i-simple-icons-apache'],
  ['nginx', 'i-simple-icons-nginx'],
  ['wordpress', 'i-simple-icons-wordpress'],
  ['docker', 'i-simple-icons-docker']
])

const CATEGORY_ICON = new Map<string, string>([
  ['web', 'i-lucide-globe'],
  ['network', 'i-lucide-network'],
  ['crypto', 'i-lucide-lock-keyhole'],
  ['forensics', 'i-lucide-fingerprint'],
  ['pwn', 'i-lucide-bug'],
  ['binary', 'i-lucide-binary'],
  ['reversing', 'i-lucide-cpu'],
  ['mobile', 'i-lucide-smartphone'],
  ['cloud', 'i-lucide-cloud']
])

export function useTechIcon() {
  function techIcon(
    technologies?: string[] | null,
    category?: string | null,
    fallback = 'i-lucide-server'
  ): string {
    for (const raw of technologies ?? []) {
      const hit = TECH_ICON.get(raw.toLowerCase())
      if (hit) return hit
    }
    return CATEGORY_ICON.get((category ?? '').toLowerCase()) ?? fallback
  }

  return { techIcon }
}
