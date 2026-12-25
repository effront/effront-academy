## Introdução

A memória RAM guarda o estado vivo de um sistema, os processos em execução, as conexões de rede abertas, o que foi digitado na linha de comando, chaves de criptografia e até código malicioso que nunca tocou o disco. Quando você desliga a máquina, tudo isso desaparece, por isso a forense de memória trabalha com um recurso volátil e exige uma ordem de prioridade na coleta, o NIST SP 800-86 é explícito ao recomendar coletar os dados mais voláteis primeiro, e a memória está no topo dessa lista. Para quem investiga incidentes, a RAM é frequentemente onde o malware se revela, porque técnicas modernas rodam só na memória para escapar da análise de disco.

Nesta aula você vai entender por que e como capturar a memória, e vai analisar um dump com o Volatility 3 usando plugins reais, listando processos, reconstruindo a árvore de parentesco, inspecionando conexões de rede, recuperando linhas de comando e caçando indícios de injeção de código.

Objetivos de aprendizado:

- Explicar por que a captura de RAM é prioritária e o que se perde ao desligar a máquina
- Entender o fluxo de aquisição de memória e os cuidados de integridade
- Rodar o Volatility 3 e identificar o sistema de um dump
- Usar `windows.pslist`, `windows.pstree`, `windows.netscan`, `windows.cmdline` e `windows.malfind`
- Reconhecer processos suspeitos, relações de parentesco anômalas e sinais de injeção

## Conceitos

A captura de memória é prioritária porque a RAM é o artefato mais efêmero de todos, basta a energia cair ou um reboot acontecer para que o conteúdo se perca. O NIST SP 800-86 organiza a coleta pela ordem de volatilidade, do mais efêmero ao mais estável, e a memória vem antes de arquivos temporários e muito antes do disco, justamente porque qualquer ação no sistema continua alterando a RAM a cada segundo. Isso cria uma tensão prática, você quer coletar rápido, mas a própria ferramenta de coleta ocupa memória e altera um pouco o estado, o que é aceito como inevitável desde que documentado.

O que você encontra na memória não existe em lugar nenhum do disco com a mesma riqueza. Processos que já terminaram podem deixar rastros, conexões de rede ativas aparecem com IP e porta, argumentos de linha de comando revelam o que foi executado de verdade, e o malware sem arquivo (fileless), que injeta código em processos legítimos e nunca se grava em disco, só pode ser flagrado analisando a RAM. É por isso que, diante de um incidente ativo, a primeira reação forense costuma ser capturar a memória antes de qualquer outra coisa.

A aquisição de memória é feita com uma ferramenta que lê a RAM física e a grava em um arquivo, o dump. Em Windows usam-se utilitários dedicados que geram um arquivo raw ou crash dump, em Linux há abordagens via módulo de kernel que exporta a memória. O princípio de integridade é o mesmo da forense de disco, logo após gerar o dump você calcula um hash (SHA-256) e registra na cadeia de custódia, de modo que a análise sempre possa ser verificada contra o arquivo original. A diferença é que, ao contrário do disco, você não consegue provar que o dump é idêntico à RAM no instante exato da coleta, porque a memória já mudou, então o hash garante a integridade do arquivo a partir da coleta, não a reprodutibilidade da fonte.

O **Volatility** é a ferramenta de referência para analisar dumps de memória, e a versão atual, o Volatility 3, trouxe uma mudança importante em relação ao Volatility 2, não é mais necessário informar manualmente um profile do sistema operacional, o framework identifica a estrutura do sistema a partir dos símbolos. A análise é organizada em plugins, cada um extrai um tipo de informação, e os plugins de Windows têm o prefixo `windows.`, os de Linux `linux.` e os de Mac `mac.`.

## Seção prática

O comando base do Volatility 3 aponta o arquivo de dump com `-f` e em seguida o nome do plugin. Antes de tudo, vale identificar o sistema de origem do dump com o plugin de informação:

```bash
# identifica o sistema operacional, versão e metadados do dump
vol -f /casos/caso02/memoria.raw windows.info
```

Com o sistema reconhecido, o `windows.pslist` lista os processos ativos lendo a lista que o próprio sistema mantém, você vê o nome, o PID, o PID do processo pai (PPID), o número de threads e os horários de criação:

```bash
# lista os processos em execução a partir da lista do sistema
vol -f /casos/caso02/memoria.raw windows.pslist
```

O `windows.pstree` usa os mesmos dados mas apresenta em árvore, indentando cada processo sob o seu pai, e isso é poderoso para detectar anomalias de parentesco, porque certos processos têm uma linhagem esperada e qualquer desvio chama atenção:

```bash
# mostra os processos em árvore, revelando relações pai/filho
vol -f /casos/caso02/memoria.raw windows.pstree
```

O `windows.netscan` varre a memória atrás de estruturas de conexão de rede e sockets, mostrando o protocolo, os endereços e portas locais e remotos, o estado da conexão e o processo dono, é como você descobre que um processo supostamente inofensivo mantinha uma conexão de saída para um endereço externo:

```bash
# recupera conexões de rede e sockets, com o processo dono de cada uma
vol -f /casos/caso02/memoria.raw windows.netscan
```

O `windows.cmdline` extrai a linha de comando com que cada processo foi iniciado, incluindo argumentos, e isso revela o que realmente foi executado, caminhos de scripts, URLs, parâmetros ofuscados:

```bash
# mostra os argumentos de linha de comando de cada processo
vol -f /casos/caso02/memoria.raw windows.cmdline
```

Por fim, o `windows.malfind` procura regiões de memória com características de injeção de código, páginas com permissão de execução e escrita ao mesmo tempo que não correspondem a um arquivo mapeado em disco, um padrão típico de código injetado em um processo legítimo, e ele ainda exibe um trecho do conteúdo dessas regiões para você inspecionar:

```bash
# detecta regiões de memória com indícios de injeção de código
vol -f /casos/caso02/memoria.raw windows.malfind
```

Um guia rápido do que cada plugin entrega:

| Plugin | O que extrai | Para que serve |
| --- | --- | --- |
| `windows.info` | Metadados do dump e do SO | Confirmar a origem antes de analisar |
| `windows.pslist` | Processos ativos (PID, PPID, horários) | Ver o que estava rodando |
| `windows.pstree` | Processos em árvore pai/filho | Achar parentesco anômalo |
| `windows.netscan` | Conexões e sockets | Identificar comunicação suspeita |
| `windows.cmdline` | Argumentos de linha de comando | Ver o que foi de fato executado |
| `windows.malfind` | Regiões com indício de injeção | Caçar código injetado e fileless |

## Exemplo passo a passo

Suponha um incidente em que uma estação Windows apresenta tráfego de saída estranho. Com o dump de memória em mãos, o fluxo de análise fica assim:

1. Rode `windows.info` e confirme que o dump é de fato daquela máquina e qual a versão do Windows
2. Rode `windows.pslist` para ter a visão geral dos processos e anote PIDs de nomes suspeitos ou duplicados
3. Rode `windows.pstree` e observe o parentesco, um processo de linha de comando ou de script nascendo diretamente de um aplicativo de escritório, por exemplo, é um forte indício de execução maliciosa
4. Para os PIDs suspeitos, rode `windows.cmdline` e leia os argumentos, procurando caminhos temporários, flags de execução oculta ou comandos codificados
5. Rode `windows.netscan` e cruze as conexões com os PIDs suspeitos, se um processo que não deveria falar com a internet mantém uma conexão de saída, você tem um ponto firme
6. Rode `windows.malfind` sobre o dump e examine as regiões reportadas, uma página executável e gravável sem arquivo associado, especialmente dentro de um processo legítimo, aponta para injeção
7. Consolide os achados, correlacionando o processo injetado, sua linha de comando, sua conexão de rede e seu parentesco anômalo em uma narrativa coerente

O valor da análise de memória está justamente nessa correlação, um único indicador pode ser ruído, mas quando o parentesco estranho, a linha de comando ofuscada, a conexão de saída e a injeção apontam para o mesmo processo, o quadro fica claro.

## Dicas e erros comuns

- Sempre calcule o hash SHA-256 do dump logo após a aquisição e registre-o, a integridade do arquivo vale tanto quanto na forense de disco
- Compare `windows.pslist` com uma visão alternativa quando desconfiar de ocultação, processos que escondem a entrada na lista do sistema podem ainda ser achados por varredura de memória
- Preste atenção no parentesco, no Windows certos processos têm uma linhagem esperada, filhos nascendo do pai errado são um sinal clássico de abuso
- No Volatility 3 você não precisa de profile, se você está procurando a flag de profile é porque está seguindo um tutorial do Volatility 2, a sintaxe mudou
- Erro comum, analisar o dump sem antes rodar `windows.info`, se o framework não reconhece a estrutura, os demais plugins falham ou trazem lixo
- Erro comum, concluir injeção só porque o `malfind` listou uma região, nem toda página executável e gravável é maliciosa, examine o conteúdo e correlacione com outros sinais antes de afirmar
- Trabalhe sempre sobre uma cópia do dump, preserve o original intacto

## Resumo

Você viu que a memória é o artefato mais volátil e, por isso, prioritário na coleta segundo o NIST SP 800-86, e que ela revela processos, conexões, linhas de comando e malware fileless que o disco não mostra. Aprendeu que a aquisição gera um dump cuja integridade se garante por hash, e que o Volatility 3 analisa esse dump por plugins sem precisar de profile. Na prática usou `windows.info` para identificar o sistema, `windows.pslist` e `windows.pstree` para ver e relacionar processos, `windows.netscan` para as conexões, `windows.cmdline` para os argumentos e `windows.malfind` para indícios de injeção, correlacionando tudo em uma conclusão sólida.

### Mini-tarefa

Consiga um dump de memória de exemplo, há amostras públicas voltadas a treino, e pratique em ambiente próprio:

1. Rode `windows.info` e anote a versão do sistema do dump
2. Rode `windows.pslist` e `windows.pstree` e escolha um processo com parentesco ou nome suspeito
3. Para esse processo, rode `windows.cmdline` e interprete os argumentos
4. Rode `windows.netscan` e verifique se o processo mantém alguma conexão de rede
5. Rode `windows.malfind` e, se houver regiões reportadas para esse processo, descreva por que elas podem (ou não) indicar injeção

## Referências

- [Volatility 3 - Documentação oficial](https://volatility3.readthedocs.io/)
- [Volatility 3 - Lista de plugins](https://volatility3.readthedocs.io/en/latest/volatility3.plugins.html)
- [NIST SP 800-86 - Guide to Integrating Forensic Techniques into Incident Response](https://csrc.nist.gov/pubs/sp/800/86/final)
