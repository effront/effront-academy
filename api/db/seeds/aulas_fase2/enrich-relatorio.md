## Aprofundamento: anatomia do relatório e leitura guiada de um caso real

### Objetivos de aprendizado

Ao final desta aula, você vai conseguir:

- descrever a anatomia de um bom achado e para que serve cada campo,
- escrever impacto e passos de reprodução que o leitor consiga entender e repetir,
- usar severidade e uma noção introdutória de CVSS para priorizar achados,
- distinguir um relatório útil de uma lista de alertas de ferramenta,
- ler um relatório real e extrair dele os campos de um achado estruturado.

### Introdução

O teste termina no relatório, não no shell, um acesso que você conquistou mas não conseguiu explicar vale zero para o cliente, porque quem vai corrigir a falha nunca sentou ao seu lado, o relatório é o produto que a empresa paga, e ele é lido por pessoas diferentes, o gestor quer saber o risco e o que priorizar, o desenvolvedor quer saber onde está a falha e como corrigir, um relatório bom serve aos dois sem obrigar nenhum a traduzir o outro, esta aula mostra como estruturar esse documento e, no fim, como treinar o olho lendo o relatório de outra pessoa.

### Anatomia de um bom achado

O achado é a unidade do relatório, tudo mais é moldura, um achado completo responde, antes que o leitor pergunte, o que é, onde está, o quanto importa, como eu vejo isso acontecer e como eu conserto, traduzindo em campos:

- **Titulo**, uma frase que nomeia a falha e o local, "SQL injection no parâmetro id da busca de produtos" diz mais do que "vulnerabilidade crítica encontrada".
- **Rota e parametro**, o ponto exato, URL, método HTTP, parâmetro ou cabeçalho afetado, sem isso o desenvolvedor caça a falha no escuro.
- **Classe**, o mapeamento para taxonomias públicas, OWASP para a categoria e CWE para a fraqueza técnica, por exemplo CWE-89 para injeção de SQL, isso conecta o seu achado a um corpo de conhecimento que o cliente pode consultar.
- **Severidade e confianca**, o quão grave é e o quão certo você está, confiança alta, média ou baixa evita vender um falso positivo como certeza.
- **Evidencia**, a prova, trecho da requisição e da resposta que mostra a falha, não a sua afirmação de que ela existe.
- **Causa**, por que a falha acontece, concatenação de string em consulta SQL, ausência de validação, configuração insegura.
- **Impacto**, o que um atacante consegue com isso.
- **Passos de reproducao**, a receita para qualquer pessoa repetir.
- **Correcao**, como resolver atacando a causa.

### Como descrever impacto e reprodução

Impacto e reprodução são os dois campos onde o pentester iniciante mais escorrega, e também os que mais decidem se o achado vai ser corrigido.

Impacto não é repetir a classe da falha, "é um XSS" não é impacto, impacto é a consequência para o negócio, "um atacante injeta script que rouba a sessão de qualquer usuário que abra o link, incluindo administradores, o que permite tomar conta do painel", escreva em termos do que se perde, dados, dinheiro, controle, confiança, e seja honesto sobre as condições, se a falha só dispara com um usuário autenticado e com uma configuração específica, diga isso, exagerar impacto queima a sua credibilidade no próximo achado.

Reprodução é um teste de empatia, escreva os passos numerados com os comandos e valores exatos, de forma que alguém sem contexto consiga repetir e ver o mesmo resultado, se o leitor precisa adivinhar um payload, um cabeçalho ou uma ordem de cliques, os passos estão incompletos, um bom bloco de reprodução é aquele que o próprio desenvolvedor executa, vê a falha com os próprios olhos, e só então acredita, é esse momento de ver acontecer que transforma o achado em correção.

### Severidade e uma noção de CVSS

Severidade comunica prioridade, e priorizar é o que o gestor mais precisa, com dezenas de achados ele não conserta tudo hoje, ele conserta primeiro o que mais importa, para que essa classificação não seja só opinião, a indústria usa o CVSS, Common Vulnerability Scoring System, mantido pelo FIRST, ele produz uma nota de zero a dez a partir de características da falha.

No CVSS as métricas base descrevem a falha em si, por onde ela é explorada, o vetor de ataque, que vai de rede a acesso físico, a complexidade do ataque, se exige privilégios, se exige interação do usuário, e o impacto em confidencialidade, integridade e disponibilidade, dessas entradas sai a nota, as faixas de severidade na versão 3.1 são, zero é nenhuma, 0,1 a 3,9 é baixa, 4,0 a 6,9 é média, 7,0 a 8,9 é alta, e 9,0 a 10,0 é crítica, não decore a fórmula, entenda que a nota é uma função de quão fácil é explorar e de quanto estrago causa, um achado que qualquer um explora pela internet sem autenticação e que entrega o banco inteiro vai para o topo, um que exige acesso físico e entrega pouco fica embaixo, há também métricas temporais e ambientais que ajustam a nota ao contexto do cliente, e versões mais novas como o CVSS 4.0 refinam esse modelo, para o relatório, registre o vetor e a nota, assim o cliente pode recalcular no ambiente dele.

### Do achado ao relatório

Um relatório é mais do que a pilha de achados, ele tem um resumo executivo de poucas linhas, quantos achados, os dois mais graves e o que corrigir primeiro, escrito para quem não vai ler o resto, tem a seção de escopo e método, alvos, ferramentas e versões, e o que ficou de fora, para que o leitor saiba os limites do que foi testado, tem os achados ordenados por risco, e tem uma seção honesta de falsos positivos descartados, o que as ferramentas apontaram e você descartou, com o motivo, essa seção de descarte é um sinal de maturidade, mostra que você verificou em vez de colar a saída crua do scanner.

### Pratica - exercício de leitura

Teoria de relatório se aprende lendo relatório de verdade, vá até o HackerOne Hacktivity, o acervo público de relatórios divulgados por programas de bug bounty, e escolha um relatório já divulgado de uma classe que você conhece, por exemplo um IDOR ou um XSS, sem precisar seguir nenhum específico, agora, lendo o relatório original do pesquisador, extraia e preencha estes campos com as suas palavras:

1. **Titulo** que você daria ao achado.
2. **Classe**, mapeie para OWASP e para um CWE.
3. **Evidencia** apresentada, o pesquisador mostrou requisição e resposta ou só descreveu?
4. **Impacto**, qual foi a consequência de negócio alegada, e como o programa reagiu?
5. **Passos de reproducao**, você conseguiria repetir só com o que está escrito?
6. **Severidade**, qual nota ou faixa o programa atribuiu, e você concorda?

Compare a estrutura do relatório real com os campos desta aula, veja o que o pesquisador fez bem e o que você escreveria diferente, lembre de atribuir o trabalho ao pesquisador e ao programa, e de nunca colar o conteúdo original, o exercício é de leitura crítica, não de cópia.

### Verificação

- Qual a diferença entre descrever a classe de uma falha e descrever o seu impacto?
- Por que a seção de falsos positivos descartados aumenta a credibilidade do relatório?
- O que as métricas base do CVSS tentam capturar, e por que a nota não basta sem o vetor?
- No exercício de leitura, qual campo do achado estava mais fraco no relatório que você escolheu?

### Referencias

- [OWASP Web Security Testing Guide](https://owasp.org/www-project-web-security-testing-guide/)
- [CWE - Common Weakness Enumeration (MITRE)](https://cwe.mitre.org/)
- [CVSS v3.1 Specification Document (FIRST)](https://www.first.org/cvss/v3-1/specification-document)
- [CVSS v4.0 Specification Document (FIRST)](https://www.first.org/cvss/v4-0/specification-document)
- [NIST SP 800-115 - Technical Guide to Information Security Testing and Assessment](https://csrc.nist.gov/pubs/sp/800/115/final)
- [HackerOne Hacktivity](https://hackerone.com/hacktivity)
