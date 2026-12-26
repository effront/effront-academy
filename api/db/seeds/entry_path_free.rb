# frozen_string_literal: true

# Trilha de entrada "Fundamentos de TI para Seguranca" 100% gratis: baixa para
# free as aulas que estavam como essential, para a trilha servir de funil ao
# iniciante. Observacao: access_level e por aula (global), entao essas aulas ficam
# gratis em qualquer trilha onde aparecem. Idempotente: so altera quem ainda nao
# esta free.

FREE_ENTRY_LESSONS = %w[
  metodologias
  windows-active-directory
  burp-suite-proxy
  ferramentas-recon
].freeze

FREE_ENTRY_LESSONS.each do |slug|
  lesson = Lesson.find_by(slug: slug)
  next unless lesson
  next if lesson.access_level == "free"

  lesson.update!(access_level: :free)
end

Rails.logger.debug { "entry_path_free: #{FREE_ENTRY_LESSONS.size} aula(s) garantidas como free" }
