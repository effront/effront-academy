# frozen_string_literal: true

module Learning
  # Gera o desafio de quebra de hashes POR SESSAO (anti-cola) do lab de cracking.
  #
  # Cada LabSession recebe 10 pares usuario:senha sorteados de um pool ficticio e
  # proprio (as mesmas senhas estao na wordlist baked na imagem do lab, para o
  # hashcat conseguir quebrar). O sorteio e deterministico a partir do id da sessao
  # + segredo do servidor, entao e reproduzivel sem guardar o plaintext.
  #
  # O resultado guarda, por usuario, apenas:
  #   - "md5": MD5(senha) -> e o que o aluno recebe no lab e vai quebrar;
  #   - "answer_sha": SHA256(senha.downcase) -> e contra o que a API confere a resposta.
  # O plaintext em si NUNCA e persistido, nem chega na caixa do aluno (so os MD5).
  class CrackingChallenge
    KIND = "cracking-md5"

    # Usuarios ficticios cobrados nas 10 questoes da room (challenge_key da question).
    USERS = %w[ana beto carla daniel elena fabio gina hugo iris joao].freeze

    # Pool de senhas fracas ficticias. DEVE ser um subconjunto da wordlist baked na
    # imagem lab-images/target-cracking/wordlist.txt, senao o hashcat do aluno nao
    # acha a senha na wordlist e o hash fica inquebravel. Mantido em sincronia manual.
    POOL = %w[
      senha123 lab2026 Cafe@2024 qwerty P@ssw0rd h4ck3r verao2026 abc123
      Tr0ub4dor&3 joaojoao 123456 password admin mudar123 brasil2024 futebol10
      verao2025 inverno2026 primavera outono123 lab2025 Cafe@2023 senha@123
      P@ssw0rd1 h4ck3r2026 qwerty123 abc12345 teste123 demo2026 flamengo
      corinthians saopaulo gremio seguranca1 pentest2026 redteam blueteam
      kali2026 debian12 effront2026 academy123 treino2026 michael123 suporte2026
      nivel10 mestre2026 aprova123 estudo2026 firewall1 root123
    ].freeze

    def self.generate(session_id:)
      new(session_id: session_id).generate
    end

    def initialize(session_id:)
      @session_id = session_id
    end

    def generate
      picks = POOL.sample(USERS.size, random: Random.new(seed))
      users = USERS.each_with_index.to_h do |username, index|
        plaintext = picks[index]
        # MD5 aqui NAO e uso criptografico: e justamente o hash fraco que o aluno vai
        # quebrar com hashcat no lab (o objetivo didatico). A seguranca da verificacao
        # usa SHA256 no answer_sha, nunca o MD5.
        # nosemgrep: ruby.lang.security.weak-hashes-md5.weak-hashes-md5
        # codacy:ignore
        md5 = Digest::MD5.hexdigest(plaintext)
        [username, { "md5" => md5, "answer_sha" => Digest::SHA256.hexdigest(plaintext.downcase) }]
      end
      { "kind" => KIND, "users" => users }
    end

    private

    # Semente deterministica: id da sessao + segredo do servidor. Reproduzivel, mas
    # imprevisivel para quem nao tem o secret_key_base.
    def seed
      secret = Rails.application.secret_key_base.to_s
      Digest::SHA256.hexdigest("cracking-md5:#{@session_id}:#{secret}").to_i(16)
    end
  end
end
