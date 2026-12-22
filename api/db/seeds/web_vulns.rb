# frozen_string_literal: true

require "digest"

# Aulas faltantes do currículo web, carregadas por db/seeds.rb.
# Idempotente: find_or_create_by! em Lesson, LessonVersion e PathItem.
# Conteúdo em Markdown PT-BR com fontes primárias (OWASP/CWE).

mod_web = CourseModule.find_or_create_by!(slug: "vulnerabilidades-web") do |m|
  m.title = "Vulnerabilidades Web"
  m.position = 3
end

web_vuln_lessons = [
  {
    slug: "xxe-xml-external-entity",
    title: "XML External Entity (XXE)",
    access_level: :essential,
    duration_minutes: 45,
    xp: 80,
    content: <<~MD
      # XML External Entity (XXE)

      XXE é uma vulnerabilidade que ocorre quando um parser de XML processa
      entidades externas definidas pelo atacante, permitindo leitura de
      arquivos locais, requisições internas (SSRF) e, em alguns casos, negação
      de serviço ou execução remota.

      ## Como funciona

      O XML permite declarar entidades no prólogo do documento, um parser
      configurado de forma insegura resolve entidades externas que apontam
      para recursos do sistema, o atacante abusa disso para ler arquivos
      sensíveis.

      ```xml
      <?xml version="1.0"?>
      <!DOCTYPE foo [
        <!ENTITY xxe SYSTEM "file:///etc/passwd">
      ]>
      <usuario><nome>&xxe;</nome></usuario>
      ```

      Quando a aplicação reflete o conteúdo de `nome`, o conteúdo de
      `/etc/passwd` aparece na resposta.

      ## Impacto

      - Leitura de arquivos locais (credenciais, chaves, código-fonte).
      - SSRF via entidades `http://`, atingindo serviços internos e metadados de cloud.
      - Blind XXE com exfiltração por canal fora de banda (OOB) usando DTD externo.

      ## Mitigação

      - Desabilite resolução de DTD e entidades externas no parser.
      - Prefira formatos mais simples como JSON quando possível.
      - Em Java use `setFeature` para desabilitar `doctype-decl`, em PHP evite `LIBXML_NOENT`.

      ## Fontes

      - CWE-611: Improper Restriction of XML External Entity Reference.
      - OWASP XML External Entity Prevention Cheat Sheet.
    MD
  },
  {
    slug: "ssti-server-side-template-injection",
    title: "Server-Side Template Injection (SSTI)",
    access_level: :complete,
    duration_minutes: 50,
    xp: 100,
    content: <<~MD
      # Server-Side Template Injection (SSTI)

      SSTI ocorre quando entrada do usuário é concatenada diretamente em um
      template renderizado no servidor, permitindo que o atacante injete
      sintaxe do motor de templates e, frequentemente, chegue a execução
      remota de código.

      ## Como funciona

      Motores como Jinja2, Twig, Freemarker e Velocity avaliam expressões
      entre delimitadores, se a entrada não for separada dos dados, o payload
      é interpretado como código do template.

      ```text
      Entrada: {{ 7*7 }}
      Resposta: 49
      ```

      A confirmação do `49` indica avaliação server-side, a partir daí o
      atacante navega pelos objetos do runtime para alcançar execução de
      comandos.

      ## Detecção

      Use payloads polyglot por motor, por exemplo `${7*7}`, `{{7*7}}` e
      `<%= 7*7 %>`, observe qual delimitador é avaliado para identificar o
      motor exato antes de montar o payload de RCE.

      ## Mitigação

      - Nunca renderize entrada do usuário como template.
      - Use templates com sandbox e logicless quando aceitar conteúdo externo.
      - Trate dados do usuário sempre como contexto de dados, nunca como código.

      ## Fontes

      - CWE-1336: Improper Neutralization of Special Elements Used in a Template Engine.
      - OWASP WSTG Testing for Server-Side Template Injection.
    MD
  },
  {
    slug: "file-upload-inseguro",
    title: "Upload de Arquivos Inseguro",
    access_level: :essential,
    duration_minutes: 45,
    xp: 85,
    content: <<~MD
      # Upload de Arquivos Inseguro

      Falhas de upload surgem quando a aplicação aceita arquivos sem validar
      tipo, conteúdo e destino, o impacto varia de defacement a execução
      remota de código quando um webshell é servido pelo servidor.

      ## Vetores comuns

      - Extensão dupla, por exemplo `shell.php.jpg` em servidores mal configurados.
      - Content-Type forjado no cabeçalho da requisição.
      - Bypass de lista de bloqueio com extensões alternativas como `.phtml` ou `.php5`.
      - Path traversal no nome do arquivo para escrever fora do diretório esperado.

      ## Impacto

      Se o diretório de upload executa scripts, o atacante sobe um webshell e
      obtém execução de comandos, mesmo sem execução direta é possível
      armazenar HTML ou SVG com XSS persistente.

      ## Mitigação

      - Valide por lista de permissão de extensões e verifique o conteúdo real (magic bytes).
      - Renomeie o arquivo e sirva de um domínio sem execução de scripts.
      - Armazene fora da raiz web ou em storage de objetos dedicado.
      - Defina limites de tamanho e verifique com antivírus quando aplicável.

      ## Fontes

      - CWE-434: Unrestricted Upload of File with Dangerous Type.
      - OWASP File Upload Cheat Sheet.
    MD
  },
  {
    slug: "lfi-path-traversal",
    title: "LFI e Path Traversal",
    access_level: :essential,
    duration_minutes: 45,
    xp: 80,
    content: <<~MD
      # LFI e Path Traversal

      Path traversal permite acessar arquivos fora do diretório pretendido
      manipulando sequências como `../`, quando a aplicação inclui o arquivo
      alvo em tempo de execução, a falha evolui para Local File Inclusion (LFI).

      ## Como funciona

      ```text
      https://alvo/visualizar?arquivo=../../../../etc/passwd
      ```

      Se a aplicação concatena o parâmetro ao caminho no disco sem normalizar,
      o atacante escapa do diretório base, em LFI o arquivo incluído pode ser
      interpretado como código.

      ## Técnicas

      - Wrappers do PHP como `php://filter` para exfiltrar código-fonte em base64.
      - Log poisoning, injetar PHP em logs e incluí-los para RCE.
      - Null byte em versões antigas e truncamento de caminho.

      ## Mitigação

      - Nunca use entrada do usuário diretamente em caminhos de arquivo.
      - Resolva o caminho canônico e valide que está dentro do diretório permitido.
      - Use um mapa de identificadores para arquivos em vez de nomes livres.

      ## Fontes

      - CWE-22: Improper Limitation of a Pathname to a Restricted Directory.
      - CWE-98: PHP Remote File Inclusion.
      - OWASP WSTG Testing for Local File Inclusion.
    MD
  },
  {
    slug: "desserializacao-insegura",
    title: "Desserialização Insegura",
    access_level: :complete,
    duration_minutes: 55,
    xp: 110,
    content: <<~MD
      # Desserialização Insegura

      A falha ocorre quando a aplicação desserializa dados controlados pelo
      atacante sem validação, objetos maliciosos podem acionar cadeias de
      gadgets que levam a execução remota de código, escalada ou negação de
      serviço.

      ## Como funciona

      Formatos como serialização nativa de Java, `pickle` do Python e
      `unserialize` do PHP reconstroem objetos a partir de bytes, se o fluxo
      for controlado, métodos mágicos como `__wakeup` ou `readObject` executam
      lógica durante a reconstrução.

      ```text
      Cookie: sessao=Tzo0OiJVc2VyIjoy...  (objeto PHP serializado e adulterado)
      ```

      ## Sinais de exposição

      - Dados serializados trafegando em cookies, parâmetros ocultos ou tokens.
      - Prefixos reconhecíveis, por exemplo `O:` no PHP ou `rO0` no Java em base64.

      ## Mitigação

      - Evite desserializar dados não confiáveis, prefira formatos de dados puros como JSON.
      - Assine e verifique a integridade de qualquer estado enviado ao cliente.
      - Aplique lista de permissão de classes e isole gadgets conhecidos.

      ## Fontes

      - CWE-502: Deserialization of Untrusted Data.
      - OWASP Top 10 A08:2021 Software and Data Integrity Failures.
    MD
  },
  {
    slug: "nosql-ldap-injection",
    title: "Injeção NoSQL e LDAP",
    access_level: :complete,
    duration_minutes: 45,
    xp: 90,
    content: <<~MD
      # Injeção NoSQL e LDAP

      Além do SQL clássico, bancos NoSQL e diretórios LDAP também sofrem
      injeção quando a entrada do usuário é interpolada em consultas sem
      tratamento, o resultado vai de bypass de autenticação a extração de dados.

      ## Injeção NoSQL

      Em MongoDB, operadores enviados como objeto subvertem a comparação.

      ```json
      { "usuario": "admin", "senha": { "$ne": null } }
      ```

      O operador `$ne` torna a condição de senha sempre verdadeira, resultando
      em bypass de login quando o backend aceita objetos no lugar de strings.

      ## Injeção LDAP

      Metacaracteres como `*`, `(` e `)` alteram o filtro de busca.

      ```text
      usuario=*)(uid=*))(|(uid=*
      ```

      O filtro resultante retorna todas as entradas, permitindo enumeração ou
      bypass de autenticação.

      ## Mitigação

      - Force tipos, rejeite objetos onde se espera string.
      - Use consultas parametrizadas e APIs seguras do driver.
      - Escape metacaracteres LDAP conforme a RFC 4515.

      ## Fontes

      - CWE-943: Improper Neutralization of Special Elements in Data Query Logic.
      - CWE-90: LDAP Injection.
      - OWASP Top 10 A03:2021 Injection.
    MD
  },
  {
    slug: "open-redirect",
    title: "Open Redirect",
    access_level: :free,
    duration_minutes: 30,
    xp: 50,
    content: <<~MD
      # Open Redirect

      Open redirect acontece quando a aplicação redireciona para uma URL
      controlada pelo usuário sem validação, embora pareça inofensivo, é
      insumo valioso para phishing e para contornar validações de outros fluxos.

      ## Como funciona

      ```text
      https://alvo/login?retorno=https://site-malicioso.exemplo
      ```

      Após autenticar, a aplicação envia a vítima ao destino do parâmetro,
      o domínio legítimo no início da URL aumenta a credibilidade do golpe.

      ## Impacto

      - Phishing com domínio confiável na origem do link.
      - Roubo de tokens OAuth quando o redirect encadeia com o fluxo de autorização.
      - Bypass de filtros de SSRF e de listas de permissão baseadas em host.

      ## Mitigação

      - Use uma lista de permissão de destinos internos.
      - Prefira identificadores de rota em vez de URLs completas.
      - Se precisar de redirecionamento externo, exiba página de aviso de saída.

      ## Fontes

      - CWE-601: URL Redirection to Untrusted Site (Open Redirect).
      - OWASP Unvalidated Redirects and Forwards Cheat Sheet.
    MD
  },
  {
    slug: "sqli-blind-time-based",
    title: "SQL Injection Blind e Time-Based",
    access_level: :complete,
    duration_minutes: 55,
    xp: 110,
    content: <<~MD
      # SQL Injection Blind e Time-Based

      Quando a aplicação não exibe o resultado da consulta nem mensagens de
      erro, ainda é possível extrair dados observando o comportamento, essa
      família é chamada de SQLi cega (blind).

      ## Blind booleano

      O atacante formula condições verdadeiras ou falsas e observa a diferença
      na resposta.

      ```sql
      ' AND SUBSTRING(senha,1,1)='a' --
      ```

      Se a página muda quando a condição é verdadeira, extrai-se o dado
      caractere a caractere.

      ## Time-based

      Quando não há diferença visível, injeta-se atraso condicional e mede-se o
      tempo de resposta.

      ```sql
      ' AND IF(SUBSTRING(senha,1,1)='a', SLEEP(5), 0) --
      ```

      Uma resposta lenta confirma a condição, a extração segue por tentativa e
      medição.

      ## Mitigação

      - Use consultas parametrizadas (prepared statements) sempre.
      - Aplique menor privilégio no usuário do banco.
      - Monitore e limite consultas anômalas, atrasos repetidos são sinal de ataque.

      ## Fontes

      - CWE-89: Improper Neutralization of Special Elements used in an SQL Command.
      - OWASP WSTG Testing for SQL Injection, seção blind.
    MD
  },
  {
    slug: "command-injection",
    title: "Command Injection",
    access_level: :essential,
    duration_minutes: 50,
    xp: 100,
    content: <<~MD
      # Command Injection

      Command injection ocorre quando a aplicação passa entrada do usuário para
      um shell do sistema operacional sem tratamento, permitindo execução de
      comandos arbitrários no servidor.

      ## Como funciona

      ```text
      https://alvo/ping?host=127.0.0.1; cat /etc/passwd
      ```

      Se o backend monta `ping -c 1 $host` e envia ao shell, o `;` encadeia um
      segundo comando, outros separadores incluem `|`, `&&` e substituição com
      `$(...)`.

      ## Variantes

      - Injeção cega, sem retorno visível, confirmada por atraso ou canal OOB.
      - Argument injection, abuso de flags de um binário mesmo sem shell.

      ## Mitigação

      - Evite invocar o shell, use APIs que recebem argumentos como lista.
      - Se o shell for inevitável, use lista de permissão estrita e escape adequado.
      - Rode o processo com menor privilégio e isolamento.

      ## Fontes

      - CWE-78: Improper Neutralization of Special Elements used in an OS Command.
      - OWASP Top 10 A03:2021 Injection.
    MD
  }
]

web_vuln_lessons.each do |attrs|
  lesson = Lesson.find_or_create_by!(course_module: mod_web, slug: attrs[:slug]) do |l|
    l.title = attrs[:title]
    l.access_level = attrs[:access_level]
    l.duration_minutes = attrs[:duration_minutes]
    l.xp = attrs[:xp]
    l.status = :published
  end

  raw = attrs[:content]
  checksum = Digest::SHA256.hexdigest(raw)
  git_sha = "seed-#{attrs[:slug]}"

  LessonVersion.find_or_create_by!(lesson: lesson, git_sha: git_sha) do |v|
    v.checksum = checksum
    v.content_raw = raw
    v.content_html = Content::MarkdownSanitizer.call(Content::MarkdownParser.call(raw))
    v.front_matter = {}
    v.status = :published
  end
end

# Anexa as novas aulas à trilha Pentest Web, preservando posições já existentes.
path_web = LearningPath.find_by(slug: "pentest-web")
if path_web
  max_pos = path_web.path_items.maximum(:position) || 0
  web_vuln_lessons.each_with_index do |attrs, i|
    lesson = Lesson.find_by(course_module: mod_web, slug: attrs[:slug])
    next unless lesson

    PathItem.find_or_create_by!(learning_path: path_web, lesson: lesson) do |pi|
      pi.position = max_pos + i + 1
      pi.required = true
      pi.phase = "Vulnerabilidades Web Avançadas"
      pi.group_title = "Injeção e Inclusão"
    end
  end
end
