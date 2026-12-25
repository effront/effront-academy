# frozen_string_literal: true

require "digest"

# Metrics/ModuleLength: modulo de dados (definicoes de rooms), cresce conforme
# novas aulas conceituais ganham tasks interativas.
module RoomSeeder # rubocop:disable Metrics/ModuleLength
  module_function

  def h(answer)
    Digest::SHA256.hexdigest(answer.strip.downcase)
  end

  def find_lesson(patterns, lab_types, slug = nil)
    if slug.present?
      lesson = Lesson.find_by(slug: slug)
      return lesson if lesson
    end
    (patterns || []).each do |pattern|
      lesson = Lesson.where("title ILIKE ?", "%#{pattern}%").first
      return lesson if lesson
    end
    (lab_types || []).each do |lt|
      lesson = Lesson.where(lab_type: lt).first
      return lesson if lesson
    end
    nil
  end

  def count_questions(tasks)
    tasks.sum { |t| (t["questions"] || []).size }
  end

  def room_definitions
    [
      {
        # Room conceitual (sem lab Docker): o aluno aplica a Triade CIA.
        # Fonte primaria: NIST FIPS 199 e NIST SP 800-12 Rev. 1.
        name: "Triade CIA e Principios",
        slug: "cia-triad",
        patterns: [],
        lab_types: [],
        tasks: [
          {
            "id" => "task-1",
            "title" => "As definicoes da FIPS 199",
            "questions" => [
              {
                "id" => "q1",
                "text" => "Segundo a FIPS 199, a perda de qual pilar corresponde à " \
                          "divulgação não autorizada de informação? Responda com o nome do pilar.",
                "type" => "text",
                "hint" => "São três pilares, confidencialidade, integridade e disponibilidade.",
                "answer_hash" => h("confidencialidade")
              },
              {
                "id" => "q2",
                "text" => "Segundo a FIPS 199, a perda de qual pilar corresponde à " \
                          "modificação ou destruição não autorizada de informação?",
                "type" => "text",
                "hint" => "Pense em garantir que o dado não foi alterado de forma indevida.",
                "answer_hash" => h("integridade")
              },
              {
                "id" => "q3",
                "text" => "Segundo a FIPS 199, a perda de qual pilar corresponde à " \
                          "interrupção do acesso ou do uso da informação?",
                "type" => "text",
                "hint" => "Pense em acesso oportuno e confiável ao sistema.",
                "answer_hash" => h("disponibilidade")
              }
            ]
          },
          {
            "id" => "task-2",
            "title" => "Classifique a violacao",
            "questions" => [
              {
                "id" => "q4",
                "text" => "Uma base de dados com senhas de clientes vaza e é publicada " \
                          "na internet, qual pilar foi violado?",
                "type" => "text",
                "hint" => "Houve divulgação não autorizada de informação.",
                "answer_hash" => h("confidencialidade")
              },
              {
                "id" => "q5",
                "text" => "Um ransomware cifra os arquivos do servidor, os usuários legítimos " \
                          "não conseguem mais abri-los, qual pilar foi primariamente violado?",
                "type" => "text",
                "hint" => "O efeito descrito é a perda de acesso aos dados.",
                "answer_hash" => h("disponibilidade")
              },
              {
                "id" => "q6",
                "text" => "Um atacante intercepta uma transferência e altera o valor do boleto " \
                          "antes de chegar ao banco, qual pilar foi violado?",
                "type" => "text",
                "hint" => "O dado foi modificado de forma não autorizada em trânsito.",
                "answer_hash" => h("integridade")
              },
              {
                "id" => "q7",
                "text" => "Um ataque de DDoS derruba o site da empresa, os clientes não " \
                          "conseguem acessar o serviço, qual pilar foi violado?",
                "type" => "text",
                "hint" => "O serviço ficou inacessível para quem tem direito de uso.",
                "answer_hash" => h("disponibilidade")
              }
            ]
          },
          {
            "id" => "task-3",
            "title" => "Dos controles aos pilares",
            "questions" => [
              {
                "id" => "q8",
                "text" => "A cifragem dos dados em repouso com criptografia protege " \
                          "primariamente qual pilar?",
                "type" => "text",
                "hint" => "Impede que terceiros não autorizados leiam o conteúdo.",
                "answer_hash" => h("confidencialidade")
              },
              {
                "id" => "q9",
                "text" => "Um hash SHA-256 que permite detectar se um arquivo foi alterado " \
                          "protege qual pilar?",
                "type" => "text",
                "hint" => "Serve para verificar que o dado não mudou.",
                "answer_hash" => h("integridade")
              },
              {
                "id" => "q10",
                "text" => "Backups e servidores redundantes reforçam primariamente qual pilar?",
                "type" => "text",
                "hint" => "Garantem que o acesso continue mesmo após falhas.",
                "answer_hash" => h("disponibilidade")
              }
            ]
          }
        ]
      },
      {
        # Room conceitual da trilha gratuita Fundamentos de TI para Seguranca.
        # Fontes: Lei 12.737/2012, LGPD (Lei 13.709/2018), OWASP WSTG, security.txt.
        name: "Mentalidade, Etica e Legalidade",
        slug: "legalidade",
        patterns: [],
        lab_types: [],
        tasks: [
          {
            "id" => "task-1",
            "title" => "O limite entre pentest e crime",
            "questions" => [
              {
                "id" => "q1",
                "text" => "Segundo a aula, autorização não é um favor, ela é um documento com força de acordo, " \
                          "complete a frase com a palavra usada na aula: autorização é um ______.",
                "type" => "text",
                "hint" => "Esse documento identifica quem autoriza, o alvo, a janela e o critério de parada.",
                "answer_hash" => h("contrato")
              },
              {
                "id" => "q2",
                "text" => "Como se chama a lista verificável de domínio, faixa de IP, aplicação e API que define " \
                          "o que está dentro e o que está fora do teste? Responda com uma palavra.",
                "type" => "text",
                "hint" => "O fora dessa lista é tão importante quanto o dentro.",
                "answer_hash" => h("escopo")
              },
              {
                "id" => "q3",
                "text" => "O documento que traduz o escopo em comportamento, com horário permitido, taxa de " \
                          "requisição e proibição de DoS, é conhecido pela sigla de três letras em inglês. Qual é?",
                "type" => "text",
                "hint" => "Rules of engagement.",
                "answer_hash" => h("roe")
              },
              {
                "id" => "q4",
                "text" => "No Brasil, qual lei trata dado pessoal como bem jurídico próprio, com princípio de " \
                          "finalidade, necessidade e segurança? Responda com a sigla.",
                "type" => "text",
                "hint" => "A equivalente europeia é a GDPR.",
                "answer_hash" => h("lgpd")
              }
            ]
          },
          {
            "id" => "task-2",
            "title" => "Decisões na prática",
            "questions" => [
              {
                "id" => "q5",
                "text" => "Um conhecido pede para dar uma olhada no site da empresa dele num domingo, sem contrato " \
                          "e sem janela, qual é a resposta correta, tocar no alvo ou recusar? Responda com um verbo.",
                "type" => "text",
                "hint" => "Sem autorização escrita você não toca no alvo.",
                "answer_hash" => h("recusar")
              },
              {
                "id" => "q6",
                "text" => "Qual arquivo em /.well-known/ indica o canal de contato e a política de divulgação de " \
                          "segurança de um alvo? Responda com o nome do arquivo.",
                "type" => "text",
                "hint" => "É um padrão aberto para apontar como reportar vulnerabilidade.",
                "answer_hash" => h("security.txt")
              },
              {
                "id" => "q7",
                "text" => "Durante o teste você encontra um CPF numa resposta de API, pelo critério de parada, " \
                          "o que fazer primeiro, seguir explorando o impacto ou parar e avisar? Responda com um verbo.",
                "type" => "text",
                "hint" => "O critério de parada vale para achado critico e dado pessoal.",
                "answer_hash" => h("parar")
              }
            ]
          }
        ]
      },
      {
        # Room conceitual sobre threat modeling. Fontes: STRIDE (Microsoft),
        # OWASP Threat Modeling Cheat Sheet, MITRE ATT&CK.
        name: "Threat Modeling e Tipos de Atacantes",
        slug: "tipos-de-atacantes",
        patterns: [],
        lab_types: [],
        tasks: [
          {
            "id" => "task-1",
            "title" => "As categorias do STRIDE",
            "questions" => [
              {
                "id" => "q1",
                "text" => "No mnemônico STRIDE, a letra S representa qual categoria de ameaça? " \
                          "Responda em inglês.",
                "type" => "text",
                "hint" => "Significa falsificar identidade.",
                "answer_hash" => h("spoofing")
              },
              {
                "id" => "q2",
                "text" => "No STRIDE, qual categoria descreve alterar dado em trânsito ou em repouso? " \
                          "Responda em inglês, é a letra T.",
                "type" => "text",
                "hint" => "Pense em modificação indevida do dado.",
                "answer_hash" => h("tampering")
              },
              {
                "id" => "q3",
                "text" => "A linha do DFD que separa quem controla o dado de quem confia nele chama-se " \
                          "trust ______? Responda com as duas palavras em inglês.",
                "type" => "text",
                "hint" => "Separa o lado que o atacante controla do lado que confia no valor recebido.",
                "answer_hash" => h("trust boundary")
              }
            ]
          },
          {
            "id" => "task-2",
            "title" => "Classifique a ameaça",
            "questions" => [
              {
                "id" => "q4",
                "text" => "Um atacante reutiliza o token de sessão de outro cliente após o logout, " \
                          "qual categoria STRIDE descreve essa ameaça? Responda em inglês.",
                "type" => "text",
                "hint" => "Ele passa a agir como se fosse outra identidade.",
                "answer_hash" => h("spoofing")
              },
              {
                "id" => "q5",
                "text" => "A API aceita uma transferência com valor negativo, alterando o comportamento esperado, " \
                          "qual categoria STRIDE? Responda em inglês.",
                "type" => "text",
                "hint" => "O dado foi manipulado fora do que a interface permite.",
                "answer_hash" => h("tampering")
              },
              {
                "id" => "q6",
                "text" => "Ler /transferencias/1 sem ser o dono, vazando o saldo de terceiro, " \
                          "qual categoria STRIDE descreve isso? Responda em inglês, duas palavras.",
                "type" => "text",
                "hint" => "É a letra I do mnemônico.",
                "answer_hash" => h("information disclosure")
              },
              {
                "id" => "q7",
                "text" => "A aula alerta que modelar só o atacante externo esquece a ameaça interna, " \
                          "qual termo em inglês descreve o funcionário ou usuário interno que vira ameaça?",
                "type" => "text",
                "hint" => "Também aparece ao lado de suporte e integração nos erros comuns.",
                "answer_hash" => h("insider")
              }
            ]
          }
        ]
      },
      {
        # Room conceitual sobre o modelo TCP-IP. Fontes: RFC 791, RFC 793, RFC 768.
        name: "Modelo TCP-IP e Camadas",
        slug: "modelo-osi-tcpip",
        patterns: [],
        lab_types: [],
        tasks: [
          {
            "id" => "task-1",
            "title" => "As quatro camadas",
            "questions" => [
              {
                "id" => "q1",
                "text" => "Quantas camadas tem o modelo TCP-IP ensinado na aula? Responda com o algarismo.",
                "type" => "text",
                "hint" => "Acesso a rede, internet, transporte e aplicação.",
                "answer_hash" => h("4")
              },
              {
                "id" => "q2",
                "text" => "TCP e UDP pertencem a qual camada do modelo TCP-IP? Responda com uma palavra.",
                "type" => "text",
                "hint" => "É a camada que cuida da comunicação entre programas, não entre máquinas.",
                "answer_hash" => h("transporte")
              },
              {
                "id" => "q3",
                "text" => "O protocolo IP, responsável por endereçamento e roteamento entre redes, " \
                          "pertence a qual camada do modelo TCP-IP?",
                "type" => "text",
                "hint" => "É a camada que leva o pacote de uma rede para outra.",
                "answer_hash" => h("internet")
              }
            ]
          },
          {
            "id" => "task-2",
            "title" => "Conexão, portas e protocolos",
            "questions" => [
              {
                "id" => "q4",
                "text" => "Qual protocolo de transporte estabelece conexão com o three-way handshake e garante " \
                          "que os dados cheguem inteiros e na ordem? Responda com a sigla.",
                "type" => "text",
                "hint" => "O outro protocolo de transporte não dá essa garantia.",
                "answer_hash" => h("tcp")
              },
              {
                "id" => "q5",
                "text" => "No three-way handshake, qual pacote o cliente envia primeiro para pedir conexão? " \
                          "Responda com a sigla de três letras.",
                "type" => "text",
                "hint" => "Vem de synchronize, o servidor responde com SYN-ACK.",
                "answer_hash" => h("syn")
              },
              {
                "id" => "q6",
                "text" => "Qual porta padrão o navegador usa para acessar um site por HTTPS? Responda com o número.",
                "type" => "text",
                "hint" => "HTTP sem TLS usa a porta 80.",
                "answer_hash" => h("443")
              },
              {
                "id" => "q7",
                "text" => "Para consultas rápidas de nome com DNS e para streaming, onde velocidade importa mais " \
                          "que confiabilidade, qual protocolo de transporte é usado? Responda com a sigla.",
                "type" => "text",
                "hint" => "Ele envia o dado e segue em frente, sem esperar confirmação.",
                "answer_hash" => h("udp")
              }
            ]
          }
        ]
      },
      {
        # Room conceitual sobre Windows e Active Directory. Fontes: Microsoft Learn,
        # RFC 4120 (Kerberos V5).
        name: "Windows e Active Directory",
        slug: "windows-active-directory",
        patterns: [],
        lab_types: [],
        tasks: [
          {
            "id" => "task-1",
            "title" => "Estrutura do domínio",
            "questions" => [
              {
                "id" => "q1",
                "text" => "Como se chama o servidor central que gerencia o domínio e guarda contas, grupos e " \
                          "políticas no NTDS.dit? Responda com a sigla de duas letras em inglês.",
                "type" => "text",
                "hint" => "Domain Controller.",
                "answer_hash" => h("dc")
              },
              {
                "id" => "q2",
                "text" => "No login local, sem domínio, o Windows guarda as contas de usuário num banco local. " \
                          "Qual é a sigla desse banco?",
                "type" => "text",
                "hint" => "Security Account Manager, a senha fica como hash NTLM.",
                "answer_hash" => h("sam")
              },
              {
                "id" => "q3",
                "text" => "As pastas que organizam objetos dentro do domínio, e que podem receber uma GPO, " \
                          "chamam-se por qual sigla em inglês?",
                "type" => "text",
                "hint" => "Organizational Unit, lembre que ela não é fronteira de segurança.",
                "answer_hash" => h("ou")
              },
              {
                "id" => "q4",
                "text" => "O conjunto de regras aplicado automaticamente a usuários e computadores de uma OU, " \
                          "como forçar bloqueio de tela, chama-se por qual sigla?",
                "type" => "text",
                "hint" => "Group Policy Object.",
                "answer_hash" => h("gpo")
              }
            ]
          },
          {
            "id" => "task-2",
            "title" => "Login de domínio e protocolos",
            "questions" => [
              {
                "id" => "q5",
                "text" => "Qual protocolo de autenticação é usado quando você faz login num computador do domínio? " \
                          "Responda com o nome.",
                "type" => "text",
                "hint" => "Trabalha com tickets emitidos pelo DC.",
                "answer_hash" => h("kerberos")
              },
              {
                "id" => "q6",
                "text" => "No login Kerberos, qual é o passe que o DC devolve no AS-REP após conferir a senha, " \
                          "válido por algumas horas? Responda com a sigla.",
                "type" => "text",
                "hint" => "Ticket-Granting Ticket, cifrado com a chave da conta krbtgt.",
                "answer_hash" => h("tgt")
              },
              {
                "id" => "q7",
                "text" => "Se este protocolo parar, ninguém faz login no domínio, pois o cliente descobre o DC por " \
                          "registros SRV, qual é? Responda com a sigla.",
                "type" => "text",
                "hint" => "Usa a porta 53.",
                "answer_hash" => h("dns")
              }
            ]
          }
        ]
      },
      {
        # Room conceitual sobre laboratório com máquinas virtuais. Fontes: Kali Docs,
        # Parrot Docs, libvirt, VirtualBox Manual, RFC 1918.
        name: "Kali, Parrot e Máquinas Virtuais",
        slug: "kali-parrot-vms",
        patterns: [],
        lab_types: [],
        tasks: [
          {
            "id" => "task-1",
            "title" => "Modos de rede e snapshots",
            "questions" => [
              {
                "id" => "q1",
                "text" => "Qual modo de rede do hypervisor deve ser usado sempre para um laboratório isolado de " \
                          "pentest? Responda com o nome do modo.",
                "type" => "text",
                "hint" => "Switch virtual sem uplink, nada sai para a LAN.",
                "answer_hash" => h("host-only")
              },
              {
                "id" => "q2",
                "text" => "Qual modo de rede é perigoso para lab de ataque, pois coloca a VM na mesma rede física do " \
                          "host e pega DHCP real? Responda com o nome do modo.",
                "type" => "text",
                "hint" => "A VM fica visível para outros equipamentos da rede.",
                "answer_hash" => h("bridge")
              },
              {
                "id" => "q3",
                "text" => "Como se chama a foto do estado do disco de uma VM, que permite reverter rapidamente o " \
                          "ambiente para um ponto anterior? Responda com uma palavra em inglês.",
                "type" => "text",
                "hint" => "Restaurar apaga tudo que veio depois.",
                "answer_hash" => h("snapshot")
              },
              {
                "id" => "q4",
                "text" => "Kali e Parrot são ambas baseadas em qual distribuição Linux? Responda com o nome.",
                "type" => "text",
                "hint" => "Ambas com rolling release.",
                "answer_hash" => h("debian")
              }
            ]
          },
          {
            "id" => "task-2",
            "title" => "Provando o isolamento",
            "questions" => [
              {
                "id" => "q5",
                "text" => "Você roda curl para um site externo na vítima e ele falha por timeout, isso prova que a " \
                          "VM não tem saída para a ______. Complete com uma palavra.",
                "type" => "text",
                "hint" => "Sem rota default, não há saída para fora do lab.",
                "answer_hash" => h("internet")
              },
              {
                "id" => "q6",
                "text" => "Na vítima em host-only, o comando ip route não deve mostrar qual rota, cuja presença " \
                          "indicaria que a VM tem saída para fora? Responda com uma palavra.",
                "type" => "text",
                "hint" => "É a rota padrão, para onde vai o tráfego que não é da rede local.",
                "answer_hash" => h("default")
              },
              {
                "id" => "q7",
                "text" => "A aula avisa que snapshot não substitui outra prática de preservação, pois apagar o disco " \
                          "base perde todos os deltas, qual é essa prática? Complete: snapshot não é ______.",
                "type" => "text",
                "hint" => "Para preservar o lab inteiro, faça export da VM.",
                "answer_hash" => h("backup")
              }
            ]
          }
        ]
      },
      {
        # Room conceitual sobre notas e evidências. Fontes: OWASP WSTG Reporting,
        # NIST SP 800-115, CWE, CVSS.
        name: "Notas, Evidências e Organização",
        slug: "notas-evidencias-organizacao",
        patterns: [],
        lab_types: [],
        tasks: [
          {
            "id" => "task-1",
            "title" => "A unidade do relatório",
            "questions" => [
              {
                "id" => "q1",
                "text" => "Como se chama a unidade atômica do relatório, com identificador estável, ativo, " \
                          "severidade e passos reproduzíveis? Responda com o termo em inglês usado na aula.",
                "type" => "text",
                "hint" => "Identificado como FIND-001, FIND-002.",
                "answer_hash" => h("finding")
              },
              {
                "id" => "q2",
                "text" => "Qual comando calcula o hash de integridade de cada evidência, e com a flag -c verifica " \
                          "se o arquivo ainda bate? Responda com o nome do comando.",
                "type" => "text",
                "hint" => "É o utilitário de SHA-256 que vem em toda distribuição Linux.",
                "answer_hash" => h("sha256sum")
              },
              {
                "id" => "q3",
                "text" => "Qual comando grava automaticamente tudo que passa pelo terminal, comandos e saída, " \
                          "num log de sessão? Responda com o nome do comando.",
                "type" => "text",
                "hint" => "Use as flags -q e -a, para parar digite exit ou Ctrl+D.",
                "answer_hash" => h("script")
              },
              {
                "id" => "q4",
                "text" => "Qual padrão de data e hora com fuso, como 2026-12-03T14:30:00-03:00, a aula manda usar na " \
                          "nota? Responda com o nome do padrão, no formato ISO-NNNN.",
                "type" => "text",
                "hint" => "Evita escrever ontem ou a tarde.",
                "answer_hash" => h("iso-8601")
              }
            ]
          },
          {
            "id" => "task-2",
            "title" => "Integridade e sigilo",
            "questions" => [
              {
                "id" => "q5",
                "text" => "Para evitar edição acidental, você coloca a evidência original em somente leitura, " \
                          "qual é o modo numérico aplicado com chmod na aula? Responda com três dígitos.",
                "type" => "text",
                "hint" => "Permite ler, mas não escrever, para todos.",
                "answer_hash" => h("444")
              },
              {
                "id" => "q6",
                "text" => "A classificação padronizada da fraqueza referenciada em cada finding, como a de SQL " \
                          "injection, vem de qual catálogo? Responda com a sigla.",
                "type" => "text",
                "hint" => "Common Weakness Enumeration, o número aparece como CWE-89.",
                "answer_hash" => h("cwe")
              },
              {
                "id" => "q7",
                "text" => "Para compartilhar uma evidência com token ou dado pessoal, você trabalha numa cópia e " \
                          "preserva o original, qual verbo descreve o que fazer com o token na cópia?",
                "type" => "text",
                "hint" => "A aula fala em cópia redigida.",
                "answer_hash" => h("redigir")
              }
            ]
          }
        ]
      },
      {
        # Room conceitual sobre certificações ofensivas. Fontes: OffSec, INE,
        # TCM Security, Altered Security, PortSwigger, CompTIA.
        name: "Certificações em Segurança Ofensiva",
        slug: "certificacoes",
        patterns: [],
        lab_types: [],
        tasks: [
          {
            "id" => "task-1",
            "title" => "Reconhecendo as certificações",
            "questions" => [
              {
                "id" => "q1",
                "text" => "Qual certificação é o padrão de mercado internacional para pentester, famosa pela prova " \
                          "de quase 24 horas de exploração prática? Responda com a sigla.",
                "type" => "text",
                "hint" => "Offensive Security Certified Professional.",
                "answer_hash" => h("oscp")
              },
              {
                "id" => "q2",
                "text" => "Qual certificação valida fluência em Burp Suite e web hacking, ligada à PortSwigger Web " \
                          "Security Academy? Responda com a sigla.",
                "type" => "text",
                "hint" => "Burp Suite Certified Practitioner, requer Burp Pro.",
                "answer_hash" => h("bscp")
              },
              {
                "id" => "q3",
                "text" => "Segundo a aula, qual é a melhor certificação de entrada prática, com investimento " \
                          "acessível e treinamento da INE incluído? Responda com a sigla.",
                "type" => "text",
                "hint" => "eLearnSecurity Junior Penetration Tester.",
                "answer_hash" => h("ejpt")
              }
            ]
          },
          {
            "id" => "task-2",
            "title" => "Escolhendo pela trilha",
            "questions" => [
              {
                "id" => "q4",
                "text" => "Qual certificação da OffSec foca em exploração web avançada a partir da leitura do " \
                          "código-fonte, em modo white-box? Responda com a sigla.",
                "type" => "text",
                "hint" => "Offensive Security Web Expert, inclui desserialização e SSTI.",
                "answer_hash" => h("oswe")
              },
              {
                "id" => "q5",
                "text" => "Para quem quer atuar em red team com foco em Active Directory e Kerberos, qual " \
                          "certificação da Altered Security a aula recomenda? Responda com a sigla.",
                "type" => "text",
                "hint" => "Certified Red Team Professional.",
                "answer_hash" => h("crtp")
              },
              {
                "id" => "q6",
                "text" => "Qual certificação de entrada aparece como requisito em muitas vagas de SOC e GRC, " \
                          "seguindo o padrão DoD 8570? Responda com o nome usado na aula.",
                "type" => "text",
                "hint" => "É da CompTIA, cobre fundamentos de segurança.",
                "answer_hash" => h("security+")
              },
              {
                "id" => "q7",
                "text" => "Qual certificação simula um engagement completo, cinco dias de pentest mais dois de " \
                          "relatório, tem validade lifetime e é da TCM Security? Responda com a sigla.",
                "type" => "text",
                "hint" => "Practical Network Penetration Tester.",
                "answer_hash" => h("pnpt")
              }
            ]
          }
        ]
      },
      {
        # Room conceitual sobre laboratórios permanentes. Fontes: TryHackMe,
        # Hack The Box, PortSwigger, OWASP Juice Shop, GOAD, VulnHub.
        name: "Laboratórios Permanentes",
        slug: "laboratorios-permanentes",
        patterns: [],
        lab_types: [],
        tasks: [
          {
            "id" => "task-1",
            "title" => "Plataformas e alvos",
            "questions" => [
              {
                "id" => "q1",
                "text" => "Qual plataforma online é a mais indicada para quem está começando, com learning paths e " \
                          "explicação teórica antes de cada exercício? Responda com o nome, sem espaço.",
                "type" => "text",
                "hint" => "Comece pelo path Pre Security se não tem base de redes.",
                "answer_hash" => h("tryhackme")
              },
              {
                "id" => "q2",
                "text" => "Qual plataforma oferece laboratórios web gratuitos que cobrem todas as categorias de " \
                          "vulnerabilidade? Responda com o nome da empresa dona da Web Security Academy.",
                "type" => "text",
                "hint" => "Seus labs Expert preparam direto para a BSCP.",
                "answer_hash" => h("portswigger")
              },
              {
                "id" => "q3",
                "text" => "Qual lab automatizado com Vagrant e Ansible cria um ambiente de Active Directory, " \
                          "com múltiplos domínios e trusts? Responda com a sigla.",
                "type" => "text",
                "hint" => "Game of Active Directory, exige cerca de 16 GB de RAM.",
                "answer_hash" => h("goad")
              },
              {
                "id" => "q4",
                "text" => "Qual aplicação PHP clássica, com níveis Low, Medium, High e Impossible, a aula sobe com " \
                          "Docker na porta 8080? Responda com a sigla.",
                "type" => "text",
                "hint" => "Damn Vulnerable Web Application.",
                "answer_hash" => h("dvwa")
              }
            ]
          },
          {
            "id" => "task-2",
            "title" => "Montando com segurança",
            "questions" => [
              {
                "id" => "q5",
                "text" => "Ao subir um alvo vulnerável com Docker, em qual endereço você faz o bind da porta para " \
                          "que ele fique acessível apenas do host? Responda com o endereço IP.",
                "type" => "text",
                "hint" => "Usar 0.0.0.0 exporia o alvo para qualquer máquina na rede.",
                "answer_hash" => h("127.0.0.1")
              },
              {
                "id" => "q6",
                "text" => "A aula afirma que laboratório não é fase, e sim ______. Complete com uma palavra.",
                "type" => "text",
                "hint" => "Mantenha pelo menos um lab ativo o tempo todo.",
                "answer_hash" => h("rotina")
              },
              {
                "id" => "q7",
                "text" => "O primeiro estágio da progressão de dificuldade, com walkthroughs e hints, como no " \
                          "TryHackMe e na PortSwigger Academy, é chamado de? Responda com uma palavra.",
                "type" => "text",
                "hint" => "Depois vêm o semi-guiado e o autônomo.",
                "answer_hash" => h("guiado")
              }
            ]
          }
        ]
      },
      {
        # Room conceitual sobre rotina de estudo e comunidades. Fontes: NVD,
        # HackerOne, PortSwigger Research, Project Zero, OWASP Chapters.
        name: "Rotina de Estudo e Comunidades",
        slug: "rotina-e-comunidades",
        patterns: [],
        lab_types: [],
        tasks: [
          {
            "id" => "task-1",
            "title" => "Montando a rotina",
            "questions" => [
              {
                "id" => "q1",
                "text" => "A aula diz que a maioria das pessoas que desistem de segurança ofensiva não desistem por " \
                          "falta de capacidade, desistem por falta de ______. Complete com uma palavra.",
                "type" => "text",
                "hint" => "O segredo é começar pequeno e manter.",
                "answer_hash" => h("rotina")
              },
              {
                "id" => "q2",
                "text" => "Os três pilares da rotina são prática, leitura e qual terceiro, que consolida o que " \
                          "você aprendeu com writeups e notas? Responda com uma palavra.",
                "type" => "text",
                "hint" => "Sem ele você não consolida o que aprendeu.",
                "answer_hash" => h("escrita")
              },
              {
                "id" => "q3",
                "text" => "Qual é a base oficial de CVEs com CVSS citada como fonte primária na aula? " \
                          "Responda com a sigla.",
                "type" => "text",
                "hint" => "Fica em nvd.nist.gov.",
                "answer_hash" => h("nvd")
              }
            ]
          },
          {
            "id" => "task-2",
            "title" => "Comunidades e consistência",
            "questions" => [
              {
                "id" => "q4",
                "text" => "Qual conferência a aula recomenda como a melhor para começar, por ser gratuita ou muito " \
                          "barata e acontecer em dezenas de cidades? Responda com o nome.",
                "type" => "text",
                "hint" => "Formato comunitário, mais acessível que DEF CON ou Black Hat.",
                "answer_hash" => h("bsides")
              },
              {
                "id" => "q5",
                "text" => "Qual conferência técnica brasileira de alto nível, com foco ofensivo, ocorre em São " \
                          "Paulo? Responda com a sigla.",
                "type" => "text",
                "hint" => "Hackers to Hackers Conference.",
                "answer_hash" => h("h2hc")
              },
              {
                "id" => "q6",
                "text" => "A aula sugere gastar pelo menos 60 por cento do tempo em qual atividade, contra no máximo " \
                          "40 por cento em leitura? Responda com uma palavra.",
                "type" => "text",
                "hint" => "A armadilha do estou estudando é só consumir conteúdo sem praticar.",
                "answer_hash" => h("lab")
              },
              {
                "id" => "q7",
                "text" => "A aula recomenda escrever pelo menos um ______ completo por mês para consolidar um lab, " \
                          "publicar é opcional mas escrever é obrigatório. Complete com a palavra em inglês.",
                "type" => "text",
                "hint" => "É o relato passo a passo de como você resolveu o desafio.",
                "answer_hash" => h("writeup")
              }
            ]
          }
        ]
      },
      {
        # Room conceitual sobre trilhas de carreira. Fontes: OWASP Career Guide,
        # Hacker101, OffSec Career Paths, MITRE ATT&CK.
        name: "Trilhas de Carreira em Segurança Ofensiva",
        slug: "trilhas-de-carreira",
        patterns: [],
        lab_types: [],
        tasks: [
          {
            "id" => "task-1",
            "title" => "Identificando as trilhas",
            "questions" => [
              {
                "id" => "q1",
                "text" => "Qual trilha simula um adversário real contra a infraestrutura completa, com foco em " \
                          "Active Directory, evasão de detecção e movimentação lateral? Responda com duas palavras.",
                "type" => "text",
                "hint" => "Usa C2 frameworks e preza por OPSEC.",
                "answer_hash" => h("red team")
              },
              {
                "id" => "q2",
                "text" => "Qual trilha trabalha dentro da organização para prevenir vulnerabilidades antes da " \
                          "produção, com code review e SAST/DAST no CI/CD? Responda com a sigla.",
                "type" => "text",
                "hint" => "Application Security, previne em vez de só encontrar.",
                "answer_hash" => h("appsec")
              },
              {
                "id" => "q3",
                "text" => "Qual trilha é uma das portas de entrada mais comuns, monitora alertas, investiga " \
                          "incidentes e analisa logs, muitas vezes em turnos? Responda com a sigla.",
                "type" => "text",
                "hint" => "Usa SIEM como Splunk e trabalha com MITRE ATT&CK.",
                "answer_hash" => h("soc")
              },
              {
                "id" => "q4",
                "text" => "Qual trilha, mais documental e processual, avalia riscos e garante conformidade com ISO " \
                          "27001, SOC 2 e LGPD? Responda com a sigla.",
                "type" => "text",
                "hint" => "Governance, Risk, Compliance.",
                "answer_hash" => h("grc")
              }
            ]
          },
          {
            "id" => "task-2",
            "title" => "Carreira e portfolio",
            "questions" => [
              {
                "id" => "q5",
                "text" => "Segundo a aula, qual é o caminho mais comum para entrar em red team, começar como qual " \
                          "profissional por 2 a 3 anos antes de transitar? Responda com uma palavra.",
                "type" => "text",
                "hint" => "Ganhar experiência com infraestrutura e AD primeiro.",
                "answer_hash" => h("pentester")
              },
              {
                "id" => "q6",
                "text" => "A aula diz que recrutadores valorizam evidência prática acima de títulos, qual item " \
                          "publicado em blog pessoal demonstra isso, sem flag em claro? Responda em inglês.",
                "type" => "text",
                "hint" => "Também mantenha um repositório de ferramentas próprias no GitHub.",
                "answer_hash" => h("writeup")
              },
              {
                "id" => "q7",
                "text" => "Para começar em bug bounty, quantos reports públicos no Hacktivity a aula manda ler antes " \
                          "de caçar? Responda com o número.",
                "type" => "text",
                "hint" => "Comece por programas de escopo amplo e baixa concorrência.",
                "answer_hash" => h("50")
              }
            ]
          }
        ]
      },
      {
        # Room conceitual da trilha gratuita Fundamentos de TI para Seguranca.
        # Fontes: PTES, OWASP WSTG, NIST SP 800-115, MITRE ATT&CK.
        name: "Metodologias de Pentest",
        slug: "metodologias",
        patterns: [],
        lab_types: [],
        tasks: [
          {
            "id" => "task-1",
            "title" => "Os frameworks e para que servem",
            "questions" => [
              {
                "id" => "q1",
                "text" => "Qual padrão organiza o pentest em fases com entregáveis definidos, servindo de " \
                          "esqueleto que você combina com guias mais específicos? Responda com a sigla.",
                "type" => "text",
                "hint" => "Penetration Testing Execution Standard.",
                "answer_hash" => h("ptes")
              },
              {
                "id" => "q2",
                "text" => "Qual guia da OWASP traz uma lista de testes web, cada um com identificador, objetivo e " \
                          "como testar, resolvendo o problema de cobertura de aplicação? Responda com a sigla.",
                "type" => "text",
                "hint" => "Web Security Testing Guide.",
                "answer_hash" => h("wstg")
              },
              {
                "id" => "q3",
                "text" => "Qual referência técnica do NIST descreve planejamento, execução e análise pos-teste, " \
                          "sendo boa para ambiente com exigência de norma? Responda no formato SP 800-NNN.",
                "type" => "text",
                "hint" => "É o guia técnico de teste e avaliação de segurança publicado pelo NIST.",
                "answer_hash" => h("sp 800-115")
              },
              {
                "id" => "q4",
                "text" => "A aula alerta que esta matriz não é metodologia de pentest, ela serve para mapear o que " \
                          "você testou em linguagem de detecção, qual é a sigla dela? Responda com a sigla.",
                "type" => "text",
                "hint" => "Matriz de táticas e técnicas do adversário mantida pela MITRE.",
                "answer_hash" => h("att&ck")
              }
            ]
          },
          {
            "id" => "task-2",
            "title" => "Fases e cobertura na prática",
            "questions" => [
              {
                "id" => "q5",
                "text" => "Antes do primeiro pacote, você define escopo, autorização, janela, contato e o critério " \
                          "de parada, qual é o nome dessa fase? Responda com a palavra composta, sem acento.",
                "type" => "text",
                "hint" => "É a fase que define o que é sucesso, começa com pre.",
                "answer_hash" => h("pre-engajamento")
              },
              {
                "id" => "q6",
                "text" => "Você lista ativo, subdomínio, porta, tecnologia e fluxo para montar o mapa do alvo antes " \
                          "de explorar, em qual fase você está? Responda com uma palavra.",
                "type" => "text",
                "hint" => "Vem antes da exploração e monta o mapa do alvo.",
                "answer_hash" => h("reconhecimento")
              },
              {
                "id" => "q7",
                "text" => "A aula insiste que o relatório precisa dizer o que não foi testado, com status e motivo, " \
                          "essa declaração do que ficou dentro e fora chama-se declaração de ______?",
                "type" => "text",
                "hint" => "É uma tabela, não uma frase, sem ela um não encontrei não se sustenta.",
                "answer_hash" => h("cobertura")
              }
            ]
          }
        ]
      },
      {
        # Room conceitual da trilha gratuita Fundamentos de TI para Seguranca.
        # Fontes: Docker Docs, OWASP Juice Shop, DVWA (digininja), OWASP Docker Top 10.
        name: "Docker e Labs Vulneráveis",
        slug: "docker-labs-vulneraveis",
        patterns: [],
        lab_types: [],
        tasks: [
          {
            "id" => "task-1",
            "title" => "Imagem, container e portas",
            "questions" => [
              {
                "id" => "q1",
                "text" => "Como se chama o ambiente isolado que o Docker cria para rodar uma aplicação, " \
                          "sem interferir no resto da máquina? Responda com uma palavra.",
                "type" => "text",
                "hint" => "É a imagem mais uma camada gravável descartável.",
                "answer_hash" => h("container")
              },
              {
                "id" => "q2",
                "text" => "Qual tipo de armazenamento gerenciado pelo Docker sobrevive ao ciclo de vida do " \
                          "container, quando você precisa que o dado persista? Responda com uma palavra.",
                "type" => "text",
                "hint" => "O down -v remove os nomeados e anônimos, mas não o bind mount.",
                "answer_hash" => h("volume")
              },
              {
                "id" => "q3",
                "text" => "Para prender a porta só no loopback e não expor o lab vulnerável na rede, qual " \
                          "endereço IP você coloca no mapeamento do compose? Responda com o endereço.",
                "type" => "text",
                "hint" => "Publicar em 0.0.0.0 exporia o alvo na rede local.",
                "answer_hash" => h("127.0.0.1")
              },
              {
                "id" => "q4",
                "text" => "A tag latest serve para estudar, mas não para reproduzir achado, o que você fixa no " \
                          "compose para garantir exatamente os mesmos bytes da imagem? Responda com uma palavra.",
                "type" => "text",
                "hint" => "É o hash obtido com docker image inspect no campo RepoDigests.",
                "answer_hash" => h("digest")
              }
            ]
          },
          {
            "id" => "task-2",
            "title" => "Subindo e resetando o lab",
            "questions" => [
              {
                "id" => "q5",
                "text" => "No compose.yaml da aula, o DVWA é publicado em 127.0.0.1 e em qual porta? " \
                          "Responda com o número.",
                "type" => "text",
                "hint" => "O Juice Shop fica na 3000, o DVWA fica em outra.",
                "answer_hash" => h("8080")
              },
              {
                "id" => "q6",
                "text" => "Ao abrir o DVWA no navegador, qual é a senha padrão do usuário admin, antes de clicar em " \
                          "Create / Reset Database? Responda com a senha.",
                "type" => "text",
                "hint" => "O usuário é admin, a senha é uma palavra comum em inglês.",
                "answer_hash" => h("password")
              },
              {
                "id" => "q7",
                "text" => "Qual comando derruba os containers e remove os volumes, devolvendo o app ao estado " \
                          "inicial? Responda com o comando completo e a flag.",
                "type" => "text",
                "hint" => "São três palavras mais a flag -v que apaga os volumes.",
                "answer_hash" => h("docker compose down -v")
              }
            ]
          }
        ]
      },
      {
        # Room conceitual da trilha gratuita Fundamentos de TI para Seguranca.
        # Fonte: PortSwigger Burp Suite Documentation.
        name: "Burp Suite e Proxy",
        slug: "burp-suite-proxy",
        patterns: [],
        lab_types: [],
        tasks: [
          {
            "id" => "task-1",
            "title" => "O listener e as ferramentas",
            "questions" => [
              {
                "id" => "q1",
                "text" => "Em qual porta o proxy listener padrão do Burp escuta no loopback? Responda com o número.",
                "type" => "text",
                "hint" => "O listener padrão fica em 127.0.0.1 nessa porta.",
                "answer_hash" => h("8080")
              },
              {
                "id" => "q2",
                "text" => "Qual ferramenta pega uma requisição já capturada e permite reenviá-la quantas vezes " \
                          "quiser, editando o que mudar entre cada envio? Responda com o nome da ferramenta.",
                "type" => "text",
                "hint" => "É ideal para isolar variáveis, o atalho é Ctrl+R.",
                "answer_hash" => h("repeater")
              },
              {
                "id" => "q3",
                "text" => "Qual ferramenta coloca marcadores em posições da requisição e troca os valores por uma " \
                          "lista de payloads, para automação? Responda com o nome da ferramenta.",
                "type" => "text",
                "hint" => "Tem os tipos Sniper, Battering Ram, Pitchfork e Cluster Bomb.",
                "answer_hash" => h("intruder")
              },
              {
                "id" => "q4",
                "text" => "Qual ferramenta mostra a diferença entre duas requisições ou respostas, palavra por " \
                          "palavra ou byte por byte? Responda com o nome da ferramenta.",
                "type" => "text",
                "hint" => "Útil para ver exatamente o que mudou entre um 401 e um 200.",
                "answer_hash" => h("comparer")
              }
            ]
          },
          {
            "id" => "task-2",
            "title" => "Interceptação, TLS e ataques",
            "questions" => [
              {
                "id" => "q5",
                "text" => "Você encontrou um cookie em Base64 e precisa ver o valor original, qual ferramenta do " \
                          "Burp converte o dado entre formatos como Base64 e URL? Responda com o nome da ferramenta.",
                "type" => "text",
                "hint" => "Tem as opções Decode as e Encode as.",
                "answer_hash" => h("decoder")
              },
              {
                "id" => "q6",
                "text" => "No Intruder, qual tipo de ataque usa um marcador por vez, enviando cada payload na " \
                          "posição escolhida, ideal para testar um campo de cada vez? Responda com o nome em inglês.",
                "type" => "text",
                "hint" => "É o oposto do Cluster Bomb, que combina todas as posições.",
                "answer_hash" => h("sniper")
              },
              {
                "id" => "q7",
                "text" => "Para interceptar tráfego HTTPS sem erro de certificado, o navegador precisa confiar no " \
                          "certificado de autoridade que o Burp usa para assinar, qual é a sigla dessa autoridade?",
                "type" => "text",
                "hint" => "O Burp apresenta um certificado assinado por essa autoridade, são duas letras.",
                "answer_hash" => h("ca")
              }
            ]
          }
        ]
      },
      {
        name: "DVWA SQL Injection",
        patterns: ["SQL Injection"],
        lab_types: ["DVWA"],
        tasks: [
          {
            "id" => "task-1",
            "title" => "Reconhecimento",
            "questions" => [
              {
                "id" => "q1",
                "text" => "Qual a porta do servico HTTP?",
                "type" => "text",
                "answer_hash" => h("80")
              },
              {
                "id" => "q2",
                "text" => "Acesse o DVWA no navegador. Qual o titulo da pagina de login?",
                "type" => "text",
                "answer_hash" => h("dvwa")
              },
              {
                "id" => "q3",
                "text" => "Faca login com as credenciais padrao.",
                "type" => "no_answer",
                "answer_hash" => nil
              }
            ]
          },
          {
            "id" => "task-2",
            "title" => "SQL Injection Manual",
            "questions" => [
              {
                "id" => "q4",
                "text" => "No campo User ID, insira: 1' OR '1'='1. Quantos usuarios retornaram?",
                "type" => "text",
                "answer_hash" => h("5")
              },
              {
                "id" => "q5",
                "text" => "Qual o sobrenome do usuario com ID 1?",
                "type" => "text",
                "answer_hash" => h("admin")
              },
              {
                "id" => "q6",
                "text" => "Extraia a versao do banco com: 1' UNION SELECT null, version()#. " \
                          "Confirme que a string de versao do MySQL/MariaDB aparece no " \
                          "resultado da consulta, depois clique em Completar.",
                "type" => "no_answer",
                "answer_hash" => nil
              }
            ]
          },
          {
            "id" => "task-3",
            "title" => "SQL Injection Automatizada",
            "questions" => [
              {
                "id" => "q7",
                "text" => "Use sqlmap para enumerar os bancos. Quantos bancos existem?",
                "type" => "text",
                "answer_hash" => h("2")
              },
              {
                "id" => "q8",
                "text" => "Qual o nome do banco principal da aplicacao?",
                "type" => "text",
                "answer_hash" => h("dvwa")
              }
            ]
          }
        ]
      },
      {
        name: "Juice Shop Login Bypass",
        patterns: ["OWASP Top 10"],
        lab_types: ["Juice Shop"],
        tasks: [
          {
            "id" => "task-1",
            "title" => "Exploracao Inicial",
            "questions" => [
              {
                "id" => "q1",
                "text" => "Acesse a aplicacao. Qual a porta da interface web?",
                "type" => "text",
                "answer_hash" => h("3000")
              },
              {
                "id" => "q2",
                "text" => "Abra a pagina de login.",
                "type" => "no_answer",
                "answer_hash" => nil
              }
            ]
          },
          {
            "id" => "task-2",
            "title" => "Bypass de Autenticacao",
            "questions" => [
              {
                "id" => "q3",
                "text" => "No campo email, insira: ' OR 1=1--. Qual usuario voce acessou?",
                "type" => "text",
                "answer_hash" => h("admin")
              },
              {
                "id" => "q4",
                "text" => "Encontre o painel de administracao. Qual o path?",
                "type" => "text",
                "answer_hash" => h("/#/administration")
              },
              {
                "id" => "q5",
                "text" => "Acesse o painel de administracao e confirme que a lista de usuarios " \
                          "e exibida, incluindo o e-mail da conta de administrador, depois clique em Completar.",
                "type" => "no_answer",
                "answer_hash" => nil
              }
            ]
          },
          {
            "id" => "task-3",
            "title" => "Score Board",
            "questions" => [
              {
                "id" => "q6",
                "text" => "Acesse /#/score-board e confirme que o quadro de desafios carrega, " \
                          "mostrando os desafios agrupados por categoria e nivel de dificuldade, " \
                          "depois clique em Completar.",
                "type" => "no_answer",
                "answer_hash" => nil
              },
              {
                "id" => "q7",
                "text" => "Complete o desafio 'DOM XSS'.",
                "type" => "no_answer",
                "answer_hash" => nil
              }
            ]
          }
        ]
      },
      {
        name: "WebGoat XSS",
        patterns: ["Cross-Site Scripting"],
        lab_types: ["DVWA"],
        tasks: [
          {
            "id" => "task-1",
            "title" => "Setup",
            "questions" => [
              {
                "id" => "q1",
                "text" => "Acesse o WebGoat. Qual a porta?",
                "type" => "text",
                "answer_hash" => h("8080")
              },
              {
                "id" => "q2",
                "text" => "Registre uma conta e faca login.",
                "type" => "no_answer",
                "answer_hash" => nil
              }
            ]
          },
          {
            "id" => "task-2",
            "title" => "Reflected XSS",
            "questions" => [
              {
                "id" => "q3",
                "text" => "Qual tag HTML e usada para executar JavaScript inline?",
                "type" => "text",
                "answer_hash" => h("script")
              },
              {
                "id" => "q4",
                "text" => "Insira o payload basico de XSS e observe o alerta.",
                "type" => "no_answer",
                "answer_hash" => nil
              },
              {
                "id" => "q5",
                "text" => "Qual atributo HTML pode executar JS sem a tag script?",
                "type" => "text",
                "answer_hash" => h("onerror")
              }
            ]
          }
        ]
      }
    ]
  end

  # Aplica as definicoes de rooms no front_matter das aulas. Extraido da task
  # rake para que o db:seed tambem popule as rooms (o deploy roda db:seed, nao
  # rooms:seed). Idempotente: o update! substitui o array tasks, nao concatena.
  def seed!(quiet: false)
    rooms = room_definitions
    seeded = 0

    rooms.each do |room|
      lesson = find_lesson(room[:patterns], room[:lab_types], room[:slug])
      unless lesson
        puts "[SKIP] Nenhuma aula encontrada para: #{room[:name]}" unless quiet
        next
      end

      version = lesson.current_version
      version ||= lesson.lesson_versions.order(created_at: :desc).first
      unless version
        puts "[SKIP] #{lesson.title} - sem versao publicada" unless quiet
        next
      end

      fm = (version.front_matter || {}).merge(
        "room_mode" => true,
        "tasks" => room[:tasks]
      )

      version.update!(front_matter: fm)
      seeded += 1
      next if quiet

      puts "[OK] #{lesson.title} (#{lesson.hashid}) - #{room[:tasks].size} tasks, " \
           "#{count_questions(room[:tasks])} questions"
    end

    puts "\n#{seeded}/#{rooms.size} rooms populadas." unless quiet
    seeded
  end
end

# O seeds.rb carrega este arquivo so para usar RoomSeeder.seed!; fora do Rake o
# DSL de tarefas nao existe, entao paramos aqui e nao definimos as tasks.
return unless respond_to?(:namespace, true)

namespace :rooms do
  desc "Seed room tasks data into existing lessons"
  task seed: :environment do
    RoomSeeder.seed!
  end

  desc "Generate SHA-256 hash for a room answer"
  task :hash, [:answer] => :environment do |_t, args|
    answer = args[:answer].to_s.strip.downcase
    puts "Answer: #{answer}"
    puts "SHA-256: #{Digest::SHA256.hexdigest(answer)}"
  end
end
