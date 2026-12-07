# Auditoria de acentuacao PT-BR e quebra de linha

Data: 2026-12-06

Escopo: todo o repositorio effront-academy, excluindo node_modules, .nuxt, .output e vendor.

Tres varreduras paralelas: Vue/frontend, Ruby/YAML/backend e docs/markdown.

---

## Numeros

| Camada                        | Acentos faltando | Quebras de linha |
|-------------------------------|------------------|------------------|
| Seeds (titulos e descricoes)  | ~70              | 9                |
| Certificado PDF               | 2                | 0                |
| Locale devise.pt-BR.yml       | 19               | 0                |
| Controllers (mensagens)       | 12               | 0                |
| Vue components e pages        | ~80              | 1                |
| Agentes .claude/agents/       | ~78              | 0                |
| devdocs/                      | ~256             | 5                |
| .claude/CLAUDE.md             | 1                | 0                |
| **Total estimado**            | **~520+**        | **~15**          |

---

## P0 - Certificado oficial

Arquivo: `api/app/services/certificate_pdf_generator.rb`

Aparece no PDF entregue ao aluno. Correcao obrigatoria.

| Linha | Texto atual                                       | Correto                                              |
|-------|---------------------------------------------------|------------------------------------------------------|
| 60    | `CERTIFICADO DE CONCLUSAO`                        | `CERTIFICADO DE CONCLUSÃO`                           |
| 112   | `em seguranca ofensiva e pratica em laboratorio.`  | `em segurança ofensiva e prática em laboratório.`    |

---

## P1 - Locale de autenticacao

Arquivo: `api/config/locales/devise.pt-BR.yml`

Mensagens de login, registro, reset de senha. O usuario ve direto.

| Linha | Texto atual                                 | Correto                                        |
|-------|---------------------------------------------|------------------------------------------------|
| 5     | `Voce recebera um e-mail com instrucoes`    | `Você receberá um e-mail com instruções`       |
| 6     | `voce recebera instrucoes de confirmacao`   | `você receberá instruções de confirmação`      |
| 8     | `Voce ja esta logado.`                      | `Você já está logado.`                         |
| 9     | `ainda nao foi ativada`                     | `ainda não foi ativada`                        |
| 10    | `senha invalidos`                           | `senha inválidos`                              |
| 11    | `esta bloqueada`                            | `está bloqueada`                               |
| 12    | `Ultima tentativa`                          | `Última tentativa`                             |
| 13    | `senha invalidos`                           | `senha inválidos`                              |
| 14    | `Sessao expirada, faca login`               | `Sessão expirada, faça login`                  |
| 15    | `Faca login para continuar`                 | `Faça login para continuar`                    |
| 20    | `Redefinicao de senha`                      | `Redefinição de senha`                         |
| 29    | `Link invalido...redefinicao`               | `Link inválido...redefinição`                  |
| 30    | `Voce recebera...instrucoes para redefinir` | `Você receberá...instruções para redefinir`    |
| 31    | `voce recebera instrucoes de redefinicao`   | `você receberá instruções de redefinição`      |
| 36    | `confirmacao foi enviado`                   | `confirmação foi enviado`                      |
| 44    | `ja foi confirmado, faca login`             | `já foi confirmado, faça login`                |
| 47    | `nao encontrado`                            | `não encontrado`                               |
| 48    | `nao estava bloqueado`                      | `não estava bloqueado`                         |

---

## P2 - Seeds que alimentam a UI

### Titulos de modulos

Arquivo: `api/db/seeds/roadmap_trilhas.rb`

| Linha | Titulo atual                                   | Correto                                              |
|-------|------------------------------------------------|------------------------------------------------------|
| 14    | `Fundamentos de Seguranca`                     | `Fundamentos de Segurança`                           |
| 24    | `Reconhecimento e Enumeracao`                  | `Reconhecimento e Enumeração`                        |
| 34    | `Autenticacao, Sessao e Controle de Acesso`    | `Autenticação, Sessão e Controle de Acesso`          |
| 39    | `Exploracao de Infraestrutura`                 | `Exploração de Infraestrutura`                       |
| 44    | `Pos-Exploracao e Relatorios`                  | `Pós-Exploração e Relatórios`                        |
| 49    | `Topicos Avancados`                            | `Tópicos Avançados`                                  |
| 54    | `Proximos Passos`                              | `Próximos Passos`                                    |

Mesmo padrao em `api/db/seeds.rb` linhas 13, 18, 163, 168.

### Titulos de licoes (roadmap_trilhas.rb)

| Linha | Titulo atual                                     | Correto                                             |
|-------|--------------------------------------------------|-----------------------------------------------------|
| 93    | `Kali, Parrot e Maquinas Virtuais`               | `Kali, Parrot e Máquinas Virtuais`                  |
| 94    | `Docker e Labs Vulneraveis`                      | `Docker e Labs Vulneráveis`                         |
| 97    | `Notas, Evidencias e Organizacao`                | `Notas, Evidências e Organização`                   |
| 103   | `Subdominios e Superficie de Ataque`             | `Subdomínios e Superfície de Ataque`                |
| 105   | `Recon Continuo e Automacao`                     | `Recon Contínuo e Automação`                        |
| 106   | `Information Disclosure e Exposicao de Dados`    | `Information Disclosure e Exposição de Dados`       |
| 112   | `Autenticacao e Gestao de Sessao`                | `Autenticação e Gestão de Sessão`                   |
| 118   | `Seguranca de API e API Key Leaks`               | `Segurança de API e API Key Leaks`                  |
| 128   | `Buffer Overflow e Exploracao Binaria`           | `Buffer Overflow e Exploração Binária`              |
| 136   | `Pos-Exploracao e Persistencia`                  | `Pós-Exploração e Persistência`                     |
| 137   | `Evidencias e Cadeia de Custodia`                | `Evidências e Cadeia de Custódia`                   |
| 139   | `Relatorio de Pentest`                           | `Relatório de Pentest`                              |
| 140   | `CVSS, Priorizacao e Remediacao`                 | `CVSS, Priorização e Remediação`                    |
| 141   | `Bug Bounty e Divulgacao Responsavel`            | `Bug Bounty e Divulgação Responsável`               |
| 149   | `API e GraphQL Avancado`                         | `API e GraphQL Avançado`                            |
| 154   | `Automacao e Ferramentas Proprias`               | `Automação e Ferramentas Próprias`                  |
| 155   | `Code Review e Analise de Codigo`                | `Code Review e Análise de Código`                   |
| 164   | `Certificacoes`                                  | `Certificações`                                     |
| 165   | `Laboratorios Permanentes`                       | `Laboratórios Permanentes`                          |

Titulos adicionais em `api/db/seeds.rb`:

| Linha | Titulo atual                                     | Correto                                             |
|-------|--------------------------------------------------|-----------------------------------------------------|
| 29    | `Triade CIA e Principios`                        | `Tríade CIA e Princípios`                           |
| 29    | `Tipos de Atacantes e Motivacoes`                | `Tipos de Atacantes e Motivações`                   |
| 31    | `Aspectos Legais e Eticos`                       | `Aspectos Legais e Éticos`                          |
| 44    | `Nmap - Varredura Basica`                        | `Nmap - Varredura Básica`                           |
| 45    | `Enumeracao DNS`                                 | `Enumeração DNS`                                    |
| 46    | `Enumeracao Web (Gobuster, ffuf)`                | `Enumeração Web (Gobuster, ffuf)`                   |
| 184   | `Escalacao de Privilegios - Linux`               | `Escalação de Privilégios - Linux`                  |
| 185   | `Escalacao de Privilegios - Windows`             | `Escalação de Privilégios - Windows`                |
| 198   | `Persistencia em Linux`                          | `Persistência em Linux`                             |
| 199   | `Persistencia em Windows`                        | `Persistência em Windows`                           |
| 200   | `Movimentacao Lateral`                           | `Movimentação Lateral`                              |
| 201   | `Evasao de Defesas e AV Bypass`                  | `Evasão de Defesas e AV Bypass`                     |
| 202   | `Exfiltracao de Dados`                           | `Exfiltração de Dados`                              |
| 214   | `Modelo OSI e TCP/IP na Pratica`                 | `Modelo OSI e TCP/IP na Prática`                    |
| 215   | `Wireshark - Analise de Trafego`                 | `Wireshark - Análise de Tráfego`                    |
| 230   | `Analise de Logs`                                | `Análise de Logs`                                   |
| 231   | `Forense de Memoria com Volatility`              | `Forense de Memória com Volatility`                 |
| 234   | `SIEM e Regras de Deteccao`                      | `SIEM e Regras de Detecção`                         |
| 267   | `AES e modos de operacao`                        | `AES e modos de operação`                           |
| 272   | `Curvas elipticas (ECC)`                         | `Curvas elípticas (ECC)`                            |
| 275   | `PKI e cadeia de confianca`                      | `PKI e cadeia de confiança`                         |
| 287   | `Shor, Grover e a ameaca quantica`               | `Shor, Grover e a ameaça quântica`                  |
| 289   | `Padroes NIST PQC`                               | `Padrões NIST PQC`                                  |
| 290   | `Migracao hibrida PQC`                           | `Migração híbrida PQC`                              |
| 292   | `Lab: Handshake Hibrido com OpenSSL`             | `Lab: Handshake Híbrido com OpenSSL`                |
| 362   | `licoes interativas`                             | `lições interativas`                                |

### Descricoes de trilhas (acentuacao + quebra de linha)

Todas as descricoes abaixo tem dois problemas: acentuacao incorreta e tagline + explicacao colados numa string so.

**roadmap_trilhas.rb:176** (Do Zero ao Pentest):
```
ATUAL:  "O caminho completo: de fundamentos de redes ate relatorio de pentest. Todos os modulos em ordem, com laboratorio e criterio de conclusao em cada etapa. Para quem quer construir a base inteira antes de se especializar."
CORRETO: "O caminho completo: de fundamentos de redes até relatório de pentest.\nTodos os módulos em ordem, com laboratório e critério de conclusão em cada etapa, para quem quer construir a base inteira antes de se especializar."
```

**roadmap_trilhas.rb:185** (Red Team Fundamentals):
```
ATUAL:  "Active Directory, escalada de privilegio, pivoting, pos-exploracao e relatorio. O caminho de quem quer red team ou pentest interno. Exige base solida nos modulos anteriores."
CORRETO: "Active Directory, escalada de privilégio, pivoting, pós-exploração e relatório.\nO caminho de quem quer red team ou pentest interno, exige base sólida nos módulos anteriores."
```

**roadmap_trilhas.rb:194** (Fundamentos de TI):
```
ATUAL:  "Redes, protocolos, Linux, Windows, Docker, proxy e laboratorio. A base de TI que todo profissional de seguranca precisa antes de testar qualquer coisa."
CORRETO: "Redes, protocolos, Linux, Windows, Docker, proxy e laboratório.\nA base de TI que todo profissional de segurança precisa antes de testar qualquer coisa."
```

**seeds.rb:75** (Fundamentos de TI e Seguranca):
```
ATUAL:  "Base solida em TI e seguranca da informacao. Triade CIA, tipos de atacantes, aspectos legais e metodologias. Essencial pra quem ta comecando do zero."
CORRETO: "Base sólida em TI e segurança da informação.\nTríade CIA, tipos de atacantes, aspectos legais e metodologias, essencial pra quem tá começando do zero."
```

**seeds.rb:84** (Seguranca Ofensiva Essencial):
```
ATUAL:  "Reconhecimento, enumeracao e primeiras tecnicas ofensivas. OSINT, Nmap, enumeracao DNS e web. O primeiro passo no mundo ofensivo."
CORRETO: "Reconhecimento, enumeração e primeiras técnicas ofensivas.\nOSINT, Nmap, enumeração DNS e web, o primeiro passo no mundo ofensivo."
```

**seeds.rb:93** (Do Zero ao Pentest):
```
ATUAL:  "Trilha completa que leva do basico ao primeiro pentest real. Fundamentos, recon, vulnerabilidades web e exploracao de infraestrutura com labs praticos."
CORRETO: "Trilha completa que leva do básico ao primeiro pentest real.\nFundamentos, recon, vulnerabilidades web e exploração de infraestrutura com labs práticos."
```

**seeds.rb:102** (Pentest Web):
```
ATUAL:  "Foco em aplicacoes web. OWASP Top 10, XSS, SQLi, SSRF, IDOR, auth bypass e mais. Cada aula com lab pratico em ambiente controlado."
CORRETO: "Foco em aplicações web: OWASP Top 10, XSS, SQLi, SSRF, IDOR, auth bypass e mais.\nCada aula com lab prático em ambiente controlado."
```

**seeds.rb:111** (Red Team Fundamentals):
```
ATUAL:  "Tecnicas avancadas de red team. Pos-exploracao, movimentacao lateral, persistencia, evasao de defesas e operacoes ofensivas completas."
CORRETO: "Técnicas avançadas de red team.\nPós-exploração, movimentação lateral, persistência, evasão de defesas e operações ofensivas completas."
```

**seeds.rb:323** (Criptografia, TLS e PQC):
```
ATUAL:  "Da entropia ate criptografia pos-quantica. Modos de operacao, RSA, curvas elipticas, TLS, ataques criptograficos reais e migracao PQC com labs praticos usando openssl e Python."
CORRETO: "Da entropia até criptografia pós-quântica.\nModos de operação, RSA, curvas elípticas, TLS, ataques criptográficos reais e migração PQC com labs práticos usando OpenSSL e Python."
```

**Nota:** a separacao com `\n` so funciona se o frontend renderiza quebra de linha no campo description. Se nao renderiza, a alternativa e adicionar um campo `tagline` ou `subtitle` ao modelo LearningPath.

---

## P3 - Controllers (mensagens de erro/sucesso)

### me_controller.rb

| Linha | Texto atual                                              | Correto                                                     |
|-------|----------------------------------------------------------|-------------------------------------------------------------|
| 26    | `Link de redefinicao enviado`                            | `Link de redefinição enviado`                               |
| 34    | `Email nao pode ser vazio`                               | `Email não pode ser vazio`                                  |
| 51    | `Email de confirmacao enviado para o novo endereco`      | `Email de confirmação enviado para o novo endereço`         |
| 66    | `Voce nao tem freezes disponiveis`                       | `Você não tem freezes disponíveis`                          |
| 72    | `Voce ja tem atividade hoje, nao precisa de freeze`      | `Você já tem atividade hoje, não precisa de freeze`         |
| 80    | `Sua streak ja foi perdida, freeze nao se aplica`        | `Sua streak já foi perdida, freeze não se aplica`           |

### task_submissions_controller.rb

| Linha | Texto atual                     | Correto                        |
|-------|---------------------------------|--------------------------------|
| 12    | `Esta aula nao e uma room`      | `Esta aula não é uma room`     |
| 22    | `Questao nao encontrada`        | `Questão não encontrada`       |

### admin/users_controller.rb

| Linha | Texto atual       | Correto          |
|-------|--------------------|------------------|
| 23    | `Role invalido`    | `Role inválido`  |

### labs_controller.rb

| Linha | Texto atual                      | Correto                             |
|-------|----------------------------------|-------------------------------------|
| 66    | `Sessao nao esta ativa`          | `Sessão não está ativa`             |
| 79    | `Sessao ja foi encerrada`        | `Sessão já foi encerrada`           |
| 213   | `simultaneo(s) atingido`         | `simultâneo(s) atingido`            |

### s3_upload_service.rb

| Linha | Texto atual                         | Correto                               |
|-------|-------------------------------------|---------------------------------------|
| 45    | `Tipo de arquivo nao permitido`     | `Tipo de arquivo não permitido`       |

---

## P4 - Vue components e pages

### MachineInfoCard.vue

| Linha | Texto atual                     | Correto                            |
|-------|---------------------------------|------------------------------------|
| 108   | `Maquina iniciada`              | `Máquina iniciada`                 |
| 113   | `Erro ao iniciar maquina`       | `Erro ao iniciar máquina`          |
| 139   | `Maquina pronta`                | `Máquina pronta`                   |
| 182   | `Maquina encerrada`             | `Máquina encerrada`                |
| 184   | `Erro ao encerrar maquina`      | `Erro ao encerrar máquina`         |
| 252   | `VPN nao configurada`           | `VPN não configurada`              |
| 255   | `acessar a maquina-alvo`        | `acessar a máquina-alvo`           |
| 288   | `Maquina-alvo disponivel`       | `Máquina-alvo disponível`          |
| 303   | `Iniciar Maquina`               | `Iniciar Máquina`                  |
| 429   | `Maquina expirada`              | `Máquina expirada`                 |
| 432   | `O tempo da sessao acabou`      | `O tempo da sessão acabou`         |

### LabControls.vue

| Linha | Texto atual                           | Correto                                  |
|-------|---------------------------------------|------------------------------------------|
| 256   | `VPN nao configurada`                 | `VPN não configurada`                    |
| 259   | `acessar os laboratorios`             | `acessar os laboratórios`                |
| 291   | `Laboratorio disponivel`              | `Laboratório disponível`                 |
| 294   | `Inicie uma maquina-alvo isolada`     | `Inicie uma máquina-alvo isolada`        |
| 438   | `O tempo da sessao acabou`            | `O tempo da sessão acabou`               |

### conta.vue

| Linha | Texto atual                                     | Correto                                            |
|-------|-------------------------------------------------|----------------------------------------------------|
| 89    | `Email nao pode ser vazio.`                     | `Email não pode ser vazio.`                        |
| 157   | `Insira um codigo.`                             | `Insira um código.`                                |
| 324   | `Ver perfil publico`                            | `Ver perfil público`                               |
| 406   | `link de redefinicao para seu email`            | `link de redefinição para seu email`               |
| 410   | `Enviar link de redefinicao`                    | `Enviar link de redefinição`                       |
| 500   | `Notificacoes`                                  | `Notificações`                                     |
| 621   | `certificados avancados`                        | `certificados avançados`                           |
| 635   | `Historico de cobranca`                         | `Histórico de cobrança`                            |
| 638   | `Nenhuma cobranca registrada.`                  | `Nenhuma cobrança registrada.`                     |
| 655   | `Codigo do voucher`                             | `Código do voucher`                                |
| 701   | `Voce nao faz parte de nenhum time.`            | `Você não faz parte de nenhum time.`               |
| 741   | `Voce ainda nao criou nenhuma room.`            | `Você ainda não criou nenhuma room.`               |
| 772   | `flags de validacao`                            | `flags de validação`                               |
| 778   | `metricas de completude`                        | `métricas de completude`                           |
| 788   | `Maquinas virtuais e VPN`                       | `Máquinas virtuais e VPN`                          |
| 832   | `Persistencia`                                  | `Persistência`                                     |
| 852   | `Persistencia ativada/desativada`               | `Persistência ativada/desativada`                  |
| 866   | `Maquinas em execucao`                          | `Máquinas em execução`                             |
| 877   | `Configuracao VPN`                              | `Configuração VPN`                                 |

### register.vue

| Linha | Texto atual                  | Correto                     |
|-------|------------------------------|-----------------------------|
| 116   | `Codigo de convite`          | `Código de convite`         |
| 168   | `Minimo 6 caracteres`        | `Mínimo 6 caracteres`       |

### login.vue e register.vue

| Linha | Texto atual              | Correto                 |
|-------|--------------------------|-------------------------|
| 88/152| `voce@email.com`         | `você@email.com`        |

### admin/users.vue

| Linha | Texto atual                             | Correto                                |
|-------|-----------------------------------------|----------------------------------------|
| 51    | `Usuarios`                              | `Usuários`                             |
| 61    | `Buscar usuario por email`              | `Buscar usuário por email`             |
| 120   | `'Nao'`                                 | `'Não'`                                |
| 135   | `Nenhum usuario encontrado.`            | `Nenhum usuário encontrado.`           |
| 144   | `Pagina ... usuarios`                   | `Página ... usuários`                  |
| 156   | `Proxima`                               | `Próxima`                              |

### admin/lab-sessions.vue

| Linha | Texto atual                       | Correto                          |
|-------|-----------------------------------|----------------------------------|
| 48    | `Sessao encerrada`                | `Sessão encerrada`               |
| 93    | `sessoes`                         | `sessões`                        |
| 134   | `Usuario`                         | `Usuário`                        |
| 152   | `Acoes`                           | `Ações`                          |
| 220   | `Nenhuma sessao encontrada.`      | `Nenhuma sessão encontrada.`     |

### admin/modulos.vue

| Linha | Texto atual                      | Correto                         |
|-------|----------------------------------|---------------------------------|
| 98    | `Modulos`                        | `Módulos`                       |
| 180   | `Nenhum modulo cadastrado.`      | `Nenhum módulo cadastrado.`     |

### admin/lab-templates.vue

| Linha | Texto atual                                          | Correto                                                 |
|-------|------------------------------------------------------|---------------------------------------------------------|
| 167   | `Acoes`                                              | `Ações`                                                 |
| 291   | `Descricao`                                          | `Descrição`                                             |
| 294   | `Descricao do lab...`                                | `Descrição do lab...`                                   |
| 361   | `Labs ativos usando este template nao serao afetados`| `Labs ativos usando este template não serão afetados`   |

### admin/aulas.vue

| Linha | Texto atual                               | Correto                                  |
|-------|-------------------------------------------|------------------------------------------|
| 89    | `Instrucao sem resposta`                  | `Instrução sem resposta`                 |
| 179   | `JSON invalido`                           | `JSON inválido`                          |
| 405   | `Modulo`                                  | `Módulo`                                 |
| 518   | `verificacao de tasks ... versao publicada`| `verificação de tasks ... versão publicada`|

### admin/content.vue

| Linha | Texto atual | Correto    |
|-------|-------------|------------|
| 59    | `Conteudo`  | `Conteúdo` |
| 142   | `'Nao'`     | `'Não'`    |

### admin/entitlements.vue

| Linha | Texto atual         | Correto            |
|-------|---------------------|--------------------|
| 181   | `Usuario`           | `Usuário`          |
| 199   | `Acoes`             | `Ações`            |
| 288   | `Email do usuario`  | `Email do usuário` |

### layouts/admin.vue

| Linha | Texto atual         | Correto     |
|-------|---------------------|-------------|
| 8     | `Modulos`           | `Módulos`   |
| 28    | `Navegacao admin`   | `Navegação` |

### Outros Vue

| Arquivo                           | Linha | Texto atual                 | Correto                        |
|-----------------------------------|-------|-----------------------------|--------------------------------|
| u/[username].vue                  | 82    | `Perfil nao encontrado`     | `Perfil não encontrado`        |
| ferramentas/ohmz.vue             | 305   | `indice exato`              | `índice exato`                 |
| ferramentas/bullet-vpn.vue       | 257   | `Seguranca`                 | `Segurança`                    |
| ferramentas/index.vue            | 9     | `assincrono...estatico, zero dependencias` | `assíncrono...estático, zero dependências` |
| components/RoomProgress.vue      | 53    | `questoes respondidas`      | `questões respondidas`         |
| conectividade.vue                | 244   | `Instrucoes de instalacao`  | `Instruções de instalação`     |

---

## P5 - Agentes .claude/agents/

Texto instrucional dos agentes, nao visivel ao usuario final, mas usado pelo Claude.

### content-curriculum-specialist.md (~18 ocorrencias)

Ironia: a instrucao "usar acentos corretos (conexao, configuracao, seguranca)" esta ela mesma sem acentos.

Palavras afetadas: ciberseguranca, Portugues, conexao, configuracao, seguranca, basicos, pratica, tecnica, Nao.

### security-specialist.md (~22 ocorrencias)

Palavras: seguranca, sanitizacao, autenticacao, implementacao, producao, conexao, configuracao.

### qa-auditor.md (~15 ocorrencias)

Palavras: implementacao, validacoes, descricao, verificacao, correcao.

### nuxt-frontend-engineer.md (~9 ocorrencias)

Palavras: acessiveis, logica, desnecessario, pagina.

### devops-infra-specialist.md (~8 ocorrencias)

Palavras: Producao, Convencoes, configuracao, seguranca.

### rails-api-engineer.md (~6 ocorrencias)

Palavras: publicos, logica, unica, validacao.

---

## P6 - devdocs/ (documentacao interna)

| Arquivo                     | Ocorrencias | Exemplos principais                                       |
|-----------------------------|-------------|-----------------------------------------------------------|
| HARDENING-DOMINIO.md        | ~69         | dominio, endereco, protecao, conexao, trafego, seguranca  |
| GAPS.md                     | ~50         | codigo, autenticacao, usuarios, producao, paginacao        |
| REQUISITOS.md               | ~44         | Autenticacao, confirmacao, notificacoes, Pre-requisitos    |
| INFRA-LABS.md               | ~32         | sessao, conexao, instrucoes, autenticacao                  |
| redesign-plan.md            | ~27         | avancado, solida, Seguranca, Modulos                       |
| PLANO-ROOMS.md              | ~24         | Titulo, maquina, verificacao, descricao, sessao            |
| MELHORIAS-UX.md             | ~10         | informacao, secao, emissao, verificacao                    |

---

## Fora de escopo

- **Slugs** (fundamentos-seguranca, seguranca-ofensiva-essencial, etc.): convencao URL-safe, sem acento e correto assim.
- **crypto_content.json**: corpo do conteudo ja tem acentos corretos (importado do RoadMapPentest).
- **READMEs**: escritos em ingles, sem problema.
- **Travessao (U+2014 / U+2013)**: nenhuma ocorrencia no projeto. OK.

---

## Sugestao de ordem de correcao

1. `certificate_pdf_generator.rb` - 2 linhas, impacto maximo
2. `devise.pt-BR.yml` - 19 strings, afeta todo fluxo de auth
3. Seeds (titulos) - uma migration ou script de update no banco
4. Seeds (descricoes) - acentuacao + decisao sobre quebra de linha
5. Controllers - 12 mensagens, busca e troca direta
6. Vue components - ~80 strings, maior volume de trabalho
7. Agentes .claude/agents/ - 6 arquivos
8. devdocs/ - 7 arquivos, ~256 ocorrencias
