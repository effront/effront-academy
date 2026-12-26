# frozen_string_literal: true

# Explicador didatico dos labs web conhecidos: o que e a aplicacao, para que serve
# e link para o projeto oficial. Preenche lab_info["what_is"] (renderizado na secao
# "O que e" da pagina do lab) e lab_info["source_url"] (link "Site oficial"). Faz
# merge nas chaves, preservando synopsis, who_for, skills e gain ja existentes.
# Idempotente (grava sempre o mesmo valor). Casa por docker_image, que e estavel.

LAB_EXPLAINERS = {
  "bkimminich/juice-shop" => {
    what_is: "O OWASP Juice Shop é uma loja de sucos fictícia, feita de propósito " \
             "cheia de falhas, mantida pela OWASP para treino. É uma aplicação web " \
             "moderna (uma SPA em Angular com API REST), então se parece bastante com " \
             "os sistemas que você encontra hoje no mundo real. Os desafios são " \
             "gamificados e vão do básico ao avançado, cobrindo todo o OWASP Top 10.",
    source_url: "https://owasp.org/www-project-juice-shop/"
  },
  "vulnerables/web-dvwa" => {
    what_is: "O DVWA (Damn Vulnerable Web Application) é uma aplicação PHP e MySQL " \
             "propositalmente insegura, pensada para treino. O grande diferencial é o " \
             "nível de segurança ajustável (low, medium, high), que deixa você ver como " \
             "a mesma falha fica mais difícil conforme as defesas melhoram. Cobre SQL " \
             "injection, XSS, CSRF, upload de arquivo e command injection, entre outras.",
    source_url: "https://github.com/digininja/DVWA"
  },
  "webgoat/webgoat" => {
    what_is: "O OWASP WebGoat é uma aplicação de aprendizado guiado, também mantida " \
             "pela OWASP. Em vez de só te largar num alvo, ele traz lições interativas " \
             "que explicam a vulnerabilidade e pedem que você a explore passo a passo, " \
             "então é um ótimo primeiro contato com cada classe de falha antes de " \
             "partir para alvos mais livres como o Juice Shop.",
    source_url: "https://owasp.org/www-project-webgoat/"
  }
}.freeze

LAB_EXPLAINERS.each do |docker_image, data|
  template = LabTemplate.find_by(docker_image: docker_image)
  next unless template

  info = (template.lab_info || {}).dup
  info["what_is"] = data[:what_is]
  info["source_url"] = data[:source_url]
  template.update!(lab_info: info)
end

Rails.logger.debug { "lab_explainers: #{LAB_EXPLAINERS.keys.size} labs com explicador" }
