# frozen_string_literal: true

module Exam
  class ReportTemplateContent
    TEMPLATE = <<~MARKDOWN
      # Relatório de Teste de Penetração - EWPT

      ## Informações do Projeto

      | Campo | Valor |
      |-------|-------|
      | Cliente | [Nome da organização] |
      | Pentester | [Seu nome] |
      | Versão | 1.0 |
      | Data | [Data do relatório] |
      | Classificação | CONFIDENCIAL |

      ## Controle de Versão

      | Versão | Data | Autor | Alterações |
      |--------|------|-------|-----------|
      | 1.0 | [Data] | [Autor] | Versão inicial |

      ## 1. Sumário Executivo

      [Visão geral dos achados, metodologia utilizada, e postura de segurança geral da organização. Inclua totais por severidade e taxa de falsos positivos se aplicável.]

      **Resumo por severidade:**

      | Severidade | Quantidade |
      |-----------|-----------|
      | Crítica | 0 |
      | Alta | 0 |
      | Média | 0 |
      | Baixa | 0 |
      | Informativa | 0 |

      ## 2. Escopo

      | Item | Detalhe |
      |------|---------|
      | Alvo | [URLs, IPs] |
      | Ambientes | [Produção/Staging] |
      | Stack | [Tecnologias identificadas] |
      | Modalidade | [Black-box/Grey-box/White-box] |
      | Período | [Data início - Data fim] |
      | Fora de escopo | [O que não foi testado] |

      ## 3. Metodologia

      Teste conduzido conforme OWASP WSTG e PTES:

      - Fase 1 - Reconhecimento e enumeração
      - Fase 2 - Mapeamento da aplicação
      - Fase 3 - Descoberta de vulnerabilidades
      - Fase 4 - Exploração e validação
      - Fase 5 - Pós-exploração e documentação

      **Ferramentas:** [Lista de ferramentas utilizadas]

      ## 4. Classificação de Risco

      Severidade calculada com CVSS 3.1, ajustada por contexto após validação manual.

      | Nível | CVSS 3.1 | Descrição |
      |-------|----------|-----------|
      | Crítica | 9.0 - 10.0 | Compromete todo o sistema ou dados sensíveis |
      | Alta | 7.0 - 8.9 | Compromete dados parciais ou funções-chave |
      | Média | 4.0 - 6.9 | Impacto limitado ou requer condições específicas |
      | Baixa | 0.1 - 3.9 | Impacto mínimo, endurecimento |
      | Informativa | 0.0 | Observação sem impacto direto |

      ## 5. Resumo dos Achados

      | ID | Título | Severidade | CVSS | Aplicação | Status |
      |----|--------|-----------|------|-----------|--------|
      | VUL-01 | | | | | Aberto |

      ## 6. Achados Detalhados

      ### VUL-01 - [Título da Vulnerabilidade]

      | Campo | Valor |
      |-------|-------|
      | **Severidade** | [Crítica/Alta/Média/Baixa/Informativa] |
      | **CVSS 3.1** | [Score e vetor] |
      | **CWE** | [CWE-XXX] |
      | **Ativo afetado** | [URL/IP/Componente] |
      | **Status** | Aberto |

      #### Descrição
      [Descrição técnica da vulnerabilidade]

      #### Evidências / PoC
      ```
      [Requests HTTP, comandos, outputs]
      ```

      #### Impacto
      [Impacto técnico e de negócio]

      #### Remediação Recomendada
      [Passos específicos para correção]

      ---

      ## 7. Controles Efetivos Identificados

      | Controle | Descrição | Status |
      |----------|-----------|--------|
      | [Nome] | [Descrição] | Ativo |

      ## 8. Testes sem Finding

      | Teste | Resultado | Detalhe |
      |-------|-----------|---------|
      | [Vetor testado] | Seguro | [Explicação] |

      ## 9. Recomendações Gerais

      **Prioridade imediata (Crítica/Alta):**
      - [Recomendações]

      **Médio prazo (Média):**
      - [Recomendações]

      **Endurecimento (Baixa/Informativa):**
      - [Recomendações]

      ## 10. Anexos

      **Anexo A - Ferramentas e versões:**
      [Lista completa]

      **Anexo B - Glossário:**

      | Termo | Descrição |
      |-------|-----------|
      | [Termo] | [Definição] |

      ---
      *Fim do relatório.*
      *Documento confidencial - distribuição restrita.*
    MARKDOWN

    def self.call
      TEMPLATE
    end
  end
end
