## Introdução

Um SIEM, sigla para Security Information and Event Management, é a plataforma que junta os logs de toda a infraestrutura num só lugar, normaliza esses dados e dispara alertas quando algo bate com um padrão de ataque. Na aula anterior você aprendeu a ler logs fonte por fonte na mão, o SIEM é o próximo passo de escala, porque uma rede real gera milhões de eventos por dia e ninguém consegue acompanhar isso com grep. Para o blue team, o SIEM é o painel central de detecção, e para quem faz pentest entender como ele funciona ajuda a prever o que será detectado e o que passará despercebido.

Nesta aula você vai entender o ciclo de vida de um evento dentro do SIEM, da ingestão à normalização, vai aprender a escrever uma regra de detecção no formato Sigma, que é aberto e independente de fornecedor, e vai mapear essa regra para o MITRE ATT&CK, além de aprender a reduzir falsos positivos, que são o maior inimigo de qualquer equipe de detecção.

Objetivos de aprendizado:

- Entender o que é um SIEM e seu papel na detecção
- Descrever as etapas de ingestão, parsing e normalização de logs
- Ler e escrever a estrutura de uma regra Sigma real
- Mapear detecções para táticas e técnicas do MITRE ATT&CK
- Aplicar estratégias para reduzir falsos positivos sem perder cobertura

## O que é um SIEM e como os dados chegam

O SIEM resolve três problemas de uma vez, ele centraliza logs de origens muito diferentes, ele correlaciona eventos que isolados não dizem nada mas juntos revelam um ataque, e ele alerta a equipe em tempo quase real. Exemplos de plataformas incluem soluções comerciais e abertas, mas o conceito é o mesmo, coletores enviam logs para um núcleo que armazena, indexa e avalia regras.

O caminho de um log dentro do SIEM passa por etapas bem definidas:

- **Coleta e ingestão** - agentes ou coletores recebem logs de endpoints, servidores, firewalls e aplicações e os transportam para o SIEM
- **Parsing** - o SIEM separa a linha bruta em campos, por exemplo extrai o IP de origem, o usuário e o ID do evento de uma linha de log
- **Normalização** - os campos são renomeados para um esquema comum, de modo que o IP de origem de um firewall Cisco e o de um log Windows virem o mesmo campo lógico
- **Enriquecimento** - dados extras são agregados, como geolocalização do IP, reputação ou o nome do ativo
- **Correlação e alerta** - as regras rodam sobre os eventos normalizados e geram alertas

A normalização é a etapa que torna a detecção possível em escala, porque sem um esquema comum você precisaria escrever uma regra diferente para cada fonte. Com os campos padronizados, uma única regra que procura por falha de logon funciona para Windows, Linux e aplicações ao mesmo tempo.

## Regras de detecção e o formato Sigma

Uma regra de detecção descreve o padrão que caracteriza uma atividade suspeita e o que fazer quando ele aparece. O problema histórico é que cada SIEM tem sua própria linguagem de consulta, então uma regra escrita para um não serve para outro. O Sigma resolve isso, ele é um formato aberto baseado em YAML para descrever regras de detecção de forma genérica, mantido pelo projeto SigmaHQ, e existem conversores que traduzem uma regra Sigma para a linguagem específica de cada SIEM.

A estrutura de uma regra Sigma segue campos definidos pela especificação. Os principais são title, que nomeia a regra, logsource, que diz de qual tipo de log ela depende, e detection, que contém a lógica em si, organizada em blocos de seleção e uma condição que os combina.

```text
title: Força bruta seguida de logon com sucesso
id: a3b1c2d4-0000-4000-8000-000000000001
status: experimental
description: Detecta varias falhas de logon seguidas de um logon bem-sucedido
references:
  - https://attack.mitre.org/techniques/T1110/
author: Effront Academy
logsource:
  product: windows
  service: security
detection:
  falhas:
    EventID: 4625
  sucesso:
    EventID: 4624
  timeframe: 5m
  condition: falhas | count() > 10 and sucesso
level: high
tags:
  - attack.credential-access
  - attack.t1110
```

Leia a regra de cima para baixo, o logsource diz que ela usa o canal Security do Windows, o bloco detection define dois conjuntos de eventos, as falhas com ID 4625 e o sucesso com ID 4624, e a condition amarra a lógica, muitas falhas seguidas de um sucesso numa janela de tempo. O campo tags faz o mapeamento para o MITRE ATT&CK, que veremos a seguir. Os níveis padronizados de severidade no Sigma vão de informational a critical, passando por low, medium e high, e ajudam a priorizar o triagem dos alertas.

## Mapeamento para MITRE ATT&CK

O MITRE ATT&CK é uma base de conhecimento pública de táticas e técnicas de adversários, observadas em ataques reais, organizada numa matriz. As táticas respondem ao porquê, o objetivo do atacante, como acesso inicial, escalada de privilégios ou exfiltração. As técnicas respondem ao como, o meio concreto usado para atingir aquele objetivo, e cada técnica tem um identificador, por exemplo T1110 para força bruta, dentro da tática Credential Access.

Mapear suas regras para o ATT&CK traz dois benefícios diretos. Primeiro, cria uma linguagem comum, quando você diz que detectou T1110 qualquer analista entende do que se trata sem explicação. Segundo, permite medir cobertura, você monta uma matriz com todas as técnicas e colore as que suas regras detectam, o que revela buracos, as áreas onde o atacante poderia agir sem disparar nenhum alerta. No exemplo da regra Sigma acima, as tags attack.credential-access e attack.t1110 fazem exatamente esse vínculo, deixando explícito o que a detecção cobre.

## Seção prática - reduzindo falsos positivos

Falso positivo é o alerta que dispara sem que haja ataque, e ele é perigoso porque cansa a equipe, que passa a ignorar alertas, incluindo os verdadeiros. O objetivo não é zerar falsos positivos a qualquer custo, porque isso costuma apagar também a detecção real, o objetivo é ajustar a regra para que ela seja precisa. Algumas estratégias práticas:

| Estratégia | Como aplica |
| --- | --- |
| Filtro de exceção | Excluir contas de serviço e scanners legítimos que geram o mesmo padrão |
| Baseline | Entender o volume normal antes de definir limiares, dez falhas pode ser rotina em um ambiente |
| Limiar e janela | Ajustar count e timeframe para o comportamento real da rede |
| Contexto | Exigir uma segunda condição, como o sucesso após as falhas, em vez de alertar só nas falhas |
| Lista de ativos | Tratar servidores críticos com limiares mais sensíveis que estações comuns |

No Sigma, as exceções são expressas com um bloco de filtro e uma condition que o subtrai, por exemplo a condição vira selection and not filtro, isolando o ruído conhecido. A regra do exemplo já aplica contexto, ela não alerta em qualquer rajada de 4625, só quando há um 4624 de sucesso logo depois, o que elimina o ruído das tentativas que fracassaram sem consequência.

## Exemplo passo a passo

Imagine que você precisa criar uma detecção para acessos RDP vindos de fora do horário comercial.

1. Defina a hipótese em uma frase, logons do tipo 10 fora do horário de trabalho merecem revisão
2. Identifique a fonte de log e o campo, no Windows isso é o Security com evento 4624 e Logon Type 10
3. Escreva a seleção no bloco detection com esses dois campos
4. Estabeleça o baseline, descubra se há acesso remoto legítimo noturno, como suporte de TI, e adicione um filtro de exceção para essas contas
5. Mapeie para o ATT&CK, acesso remoto se liga a Lateral Movement e Remote Services, então adicione a tag correspondente
6. Teste a regra contra logs históricos antes de ativá-la, assim você mede quantos alertas ela geraria e ajusta o limiar

## Dicas e erros comuns

- Sempre teste uma regra nova contra dados históricos antes de ativar, isso revela o volume de falsos positivos de antemão
- Documente a hipótese de cada regra no campo description, uma regra sem propósito claro vira ruído
- Erro comum, alertar só na parte barulhenta do ataque, prefira exigir o passo que confirma sucesso
- Erro comum, copiar regras prontas sem ajustar ao seu ambiente, limiares que servem para um lugar geram ruído em outro
- Erro comum, esquecer de normalizar os campos, uma regra que espera um nome de campo não dispara se a fonte usa outro
- Mantenha as tags de ATT&CK atualizadas, a matriz evolui e técnicas são renumeradas ou desdobradas

## Resumo

Você entendeu que o SIEM centraliza, normaliza e correlaciona logs para detectar ataques em escala, e conheceu as etapas desse ciclo, da ingestão à correlação. Aprendeu a ler e escrever uma regra Sigma, formato aberto em YAML com logsource, detection e condition, e a mapeá-la para táticas e técnicas do MITRE ATT&CK pelas tags. Por fim, viu estratégias concretas para reduzir falsos positivos sem apagar a detecção real, com baselines, exceções e condições de contexto.

### Mini-tarefa

Escreva uma regra Sigma própria, pode ser em papel ou num editor de texto, seguindo estes passos:

1. Escolha uma técnica do MITRE ATT&CK que lhe interesse e anote o identificador
2. Defina o logsource e os campos que caracterizam a técnica
3. Escreva o bloco detection com pelo menos uma seleção e uma condition
4. Adicione um filtro de exceção para um caso legítimo conhecido e explique no description a hipótese da regra

## Referências

- [Sigma Specification - SigmaHQ](https://github.com/SigmaHQ/sigma-specification)
- [SigmaHQ - Repositório de regras](https://github.com/SigmaHQ/sigma)
- [MITRE ATT&CK - Matrizes de táticas e técnicas](https://attack.mitre.org/)
- [MITRE ATT&CK - Brute Force (T1110)](https://attack.mitre.org/techniques/T1110/)
