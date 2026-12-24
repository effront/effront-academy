## Introdução

Threat hunting é a busca ativa por ameaças que já passaram pelas defesas automáticas, em vez de esperar um alerta, o caçador assume que o atacante pode já estar dentro e sai à procura de sinais dele. Essa postura é o contrário da detecção reativa que você viu no SIEM, lá a regra espera o padrão aparecer, aqui você formula uma hipótese e vai verificar nos dados se ela se sustenta. Para o blue team maduro, o hunting é o que encontra o que as regras não cobrem, e para quem faz pentest entender a mentalidade do caçador revela quais pegadas são mais caras de esconder.

Nesta aula você vai aprender a estruturar uma caça baseada em hipótese, vai entender a diferença entre IOC e IOA, vai conhecer a Pyramid of Pain de David Bianco, que explica por que caçar comportamento dói mais no atacante do que caçar artefatos, e vai ver como usar o MITRE ATT&CK para guiar e documentar suas caçadas.

Objetivos de aprendizado:

- Estruturar um hunt baseado em hipótese, do início à conclusão
- Distinguir indicadores de comprometimento de indicadores de ataque
- Explicar a Pyramid of Pain e usá-la para priorizar o esforço de caça
- Diferenciar artefatos efêmeros de TTPs persistentes
- Usar o MITRE ATT&CK para derivar hipóteses e mapear cobertura

## Caça baseada em hipótese

A caça não é olhar dados aleatoriamente à espera de que algo salte aos olhos, isso cansa e não gera resultado repetível. O hunting eficaz parte de uma hipótese, uma afirmação testável sobre uma atividade maliciosa que poderia estar ocorrendo, por exemplo um atacante pode estar usando tarefas agendadas para manter persistência nas estações. A partir dela você define quais dados responderiam à pergunta, coleta esses dados, analisa e conclui, seja confirmando a presença da ameaça, seja descartando a hipótese.

O ciclo de um hunt tem etapas claras:

- **Hipótese** - uma afirmação específica e testável sobre uma possível atividade maliciosa
- **Fonte de dados** - identificar quais logs ou telemetria conseguem confirmar ou negar a hipótese
- **Análise** - examinar os dados em busca da evidência prevista, filtrando o ruído do comportamento normal
- **Conclusão** - confirmar o achado e acionar a resposta, ou descartar e registrar o aprendizado
- **Documentação** - transformar o hunt em detecção automatizada quando possível, para não precisar repetir à mão

O último passo é o que dá retorno de longo prazo, cada caça bem-sucedida deve virar uma regra no SIEM, assim o esforço manual de hoje cobre o futuro de forma automática. Uma hipótese boa é concreta, dizer o atacante pode estar presente não ajuda, dizer processos do Office estão criando processos filhos de shell em estações do financeiro é algo que você consegue checar nos dados.

## IOC versus IOA

Dois conceitos guiam o que você procura, e a diferença entre eles é central no hunting. Um IOC, indicator of compromise, é um artefato observável que indica que um comprometimento ocorreu, como um hash de arquivo malicioso, um endereço IP de servidor de comando e controle ou um nome de domínio usado em phishing. O IOC é factual e olha para o passado, se ele aparece, algo já aconteceu.

Um IOA, indicator of attack, foca no comportamento e na intenção, não no artefato, ele descreve a sequência de ações que caracteriza um ataque em andamento, independentemente de quais ferramentas ou endereços específicos foram usados. Um IOA seria, por exemplo, um documento que abre um processo de script que baixa e executa algo da internet, esse padrão de comportamento vale mesmo que o hash, o IP e o domínio mudem a cada campanha.

A diferença prática é enorme. IOCs são fáceis de coletar e compartilhar, mas são frágeis, o atacante troca um hash ou um IP sem esforço e seu indicador fica obsoleto. IOAs são mais difíceis de escrever, porque exigem entender o comportamento, mas são muito mais duráveis, porque atacam a lógica do ataque e não seus detalhes descartáveis. O hunting maduro tende a privilegiar IOAs, justamente para não ficar correndo atrás de artefatos que mudam sem parar.

## A Pyramid of Pain

A Pyramid of Pain, criada por David Bianco, organiza os tipos de indicador conforme quanta dor causa ao atacante quando você passa a detectá-los. A ideia é que nem todo indicador tem o mesmo valor, bloquear um hash é trivial para o adversário contornar, mas detectar seus comportamentos o obriga a repensar toda a operação.

| Nível (da base ao topo) | Dor para o atacante |
| --- | --- |
| Hash de arquivo | Trivial - muda um byte e o hash muda |
| Endereço IP | Fácil - troca de servidor ou usa proxy |
| Nome de domínio | Simples - registra outro domínio |
| Artefatos de rede e host | Irritante - precisa ajustar ferramentas |
| Ferramentas | Desafiador - precisa trocar ou reescrever o arsenal |
| TTPs | Difícil - precisa mudar o modo de operar |

A leitura da pirâmide é direta, quanto mais alto o indicador, mais caro é para o atacante se adaptar. Na base estão os artefatos descartáveis, que ele substitui num instante, e no topo estão as TTPs, as táticas, técnicas e procedimentos, o jeito de agir. Se você detecta uma TTP, o adversário tem que reaprender a operar, o que é lento e custoso. Por isso o esforço de caça rende mais quando mira o topo da pirâmide, mesmo que exija mais trabalho inicial.

## TTPs e o MITRE ATT&CK como guia

TTP significa táticas, técnicas e procedimentos, e é exatamente a linguagem do MITRE ATT&CK que você viu na aula de SIEM. A tática é o objetivo, a técnica é o método e o procedimento é a implementação específica daquele método por um grupo. O ATT&CK é, na prática, um catálogo de TTPs observadas em ataques reais, e isso o torna uma fábrica de hipóteses de caça, cada técnica da matriz é uma pergunta pronta: eu conseguiria detectar isso no meu ambiente?

```text
# Fluxo de uma caça guiada pelo ATT&CK
1. Escolher uma técnica relevante, ex. Scheduled Task/Job (T1053)
2. Hipótese: atacante criou tarefa agendada para persistir
3. Fonte: logs de criação de tarefa e de processo nos endpoints
4. Análise: tarefas criadas fora de janelas de manutenção, por contas incomuns
5. Conclusão: confirma e aciona resposta, ou descarta e vira regra de monitoramento
```

Usar o ATT&CK também organiza a cobertura, você marca na matriz quais técnicas já caçou e quais ainda não, o que prioriza os próximos hunts pelos buracos. Grupos de ameaça documentados no ATT&CK trazem as técnicas que costumam usar, então, se o seu setor é alvo frequente de determinado grupo, você começa a caça pelas TTPs daquele adversário, focando o esforço onde o risco é maior.

## Dicas e erros comuns

- Formule hipóteses específicas e testáveis, uma hipótese vaga não tem como ser confirmada nem descartada
- Registre também as caças que não acharam nada, saber que uma técnica não foi encontrada é resultado válido e orienta cobertura
- Transforme todo hunt bem-sucedido em detecção automatizada, senão você repete o mesmo trabalho manual para sempre
- Priorize o topo da pirâmide, caçar comportamento rende mais que perseguir hashes que mudam a cada campanha
- Erro comum, confundir IOC com IOA, lembre que o primeiro é artefato e o segundo é comportamento
- Erro comum, caçar sem conhecer o baseline, você precisa saber o que é normal no ambiente antes de apontar o anormal

## Resumo

Você aprendeu que threat hunting é a busca ativa e baseada em hipótese por ameaças que escaparam das defesas, com um ciclo de hipótese, dados, análise, conclusão e documentação. Entendeu a diferença entre IOC, o artefato frágil que olha para o passado, e IOA, o comportamento durável que descreve o ataque em curso. Viu a Pyramid of Pain explicar por que caçar TTPs dói mais no atacante que bloquear hashes, e viu o MITRE ATT&CK servir de fábrica de hipóteses e de mapa de cobertura para suas caçadas.

### Mini-tarefa

Planeje um hunt completo no papel, sem precisar executá-lo, seguindo estes passos:

1. Escolha uma técnica do MITRE ATT&CK e escreva uma hipótese específica e testável a partir dela
2. Liste quais fontes de dados confirmariam ou descartariam essa hipótese
3. Classifique os indicadores que você usaria segundo a Pyramid of Pain, do hash às TTPs
4. Descreva como transformaria um achado em regra de detecção automatizada para o futuro

## Referências

- [MITRE ATT&CK - Matrizes de táticas e técnicas](https://attack.mitre.org/)
- [MITRE ATT&CK - Scheduled Task/Job (T1053)](https://attack.mitre.org/techniques/T1053/)
- [David Bianco - The Pyramid of Pain](https://detect-respond.blogspot.com/2013/03/the-pyramid-of-pain.html)
- [MITRE ATT&CK - Grupos de ameaça](https://attack.mitre.org/groups/)
