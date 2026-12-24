## Introdução

Conseguir executar código em um alvo é só metade do trabalho, a outra metade é não ser bloqueado nem denunciado pelas defesas que vigiam aquela máquina. Antivírus, EDR e soluções de monitoramento estão de olho em arquivos, processos e comportamentos, e a evasão de defesas é o conjunto de técnicas que o operador usa para que sua atividade passe despercebida ou não seja interrompida. O framework MITRE ATT&CK organiza essas técnicas sob a tática Defense Evasion, de identificador TA0005, que é uma das maiores do framework justamente porque existem muitas formas de escapar da detecção. Esta aula é conceitual e voltada a testes autorizados, o objetivo é entender como as defesas pensam para que você saiba o que está sendo avaliado em um pentest com permissão por escrito, nunca para burlar proteções de sistemas de terceiros.

Nesta aula você vai entender como o AV e o EDR detectam ameaças, o que são ofuscação e encoding e por que ajudam, o conceito do AMSI no Windows, a ideia de usar binários legítimos do sistema como os LOLBins, e como tudo isso se encaixa na tática Defense Evasion do ATT&CK.

Objetivos de aprendizado:

- Diferenciar detecção por assinatura de detecção por comportamento
- Entender o papel da ofuscação e do encoding na evasão
- Compreender o que é o AMSI e o conceito de bypass
- Reconhecer a ideia de LOLBins e consultar o projeto LOLBAS
- Situar as técnicas na tática Defense Evasion TA0005 do MITRE ATT&CK

## Assinatura vs comportamento

As defesas detectam ameaças de duas maneiras complementares, e entender as duas explica por que certas técnicas funcionam e outras não.

A **detecção por assinatura** procura padrões conhecidos. O antivírus mantém um banco de hashes, sequências de bytes e expressões que identificam malware já catalogado, quando um arquivo bate com uma dessas assinaturas ele é bloqueado. É rápido e barato, mas tem um ponto cego óbvio, só pega o que já é conhecido, qualquer alteração que mude os bytes sem mudar a função pode escapar de uma assinatura estática. Por isso payloads prontos e muito usados costumam ser detectados de imediato, suas assinaturas já estão em todos os bancos.

A **detecção por comportamento** observa o que o código faz em vez do que ele é. O EDR, sigla para Endpoint Detection and Response, monitora chamadas de sistema, criação de processos, injeção em memória, conexões de rede e relações entre processos pai e filho. Mesmo que o arquivo seja inédito e não tenha assinatura, se ele age como ransomware ou dispara uma cadeia suspeita de processos, o comportamento levanta o alerta. Esse modelo é muito mais difícil de enganar, porque a função maliciosa precisa mesmo acontecer em algum momento, e é aí que ela pode ser vista.

| Aspecto | Por assinatura | Por comportamento |
| --- | --- | --- |
| O que observa | Bytes, hashes, padrões | Ações, chamadas, processos |
| Pega o desconhecido | Não | Sim |
| Custo de analise | Baixo | Alto |
| Como escapar | Mudar os bytes | Mudar o modo de agir |
| Tipico de | AV tradicional | EDR moderno |

A consequência prática é importante, mudar a aparência de um payload engana assinaturas mas não engana comportamento, para escapar de um EDR você precisa mudar como a ação acontece, não só como o arquivo se parece.

## Ofuscação e encoding

Ofuscação e encoding atacam a detecção por assinatura mudando a forma do código sem mudar o que ele faz. No ATT&CK esse grupo aparece como Obfuscated Files or Information, técnica T1027, e no caso específico de desfazer o encoding em tempo de execução existe a subtécnica Deobfuscate/Decode Files or Information, T1140.

O **encoding** representa os mesmos dados de outra forma. Converter um script para base64, por exemplo, troca os caracteres originais por uma sequência que não bate com assinaturas escritas para o texto original, e só volta ao normal quando é decodificado na hora de executar. É reversível e previsível, serve para escapar de filtros que procuram palavras específicas.

A **ofuscação** vai além, ela reescreve o código para dificultar a leitura e a criação de assinaturas, renomeando variáveis, quebrando strings em pedaços, inserindo lixo que não faz nada, e montando comandos dinamicamente a partir de fragmentos. Um nome de função dividido em partes concatenadas em tempo de execução não aparece inteiro no arquivo, então uma assinatura que procura esse nome não encontra.

O ponto fraco dessas técnicas é o mesmo, em algum momento o código precisa voltar à forma executável, e esse momento de decodificação é observável por defesas comportamentais, que é exatamente a razão de existir a técnica T1140 no framework, as defesas aprenderam a vigiar o ato de decodificar.

## AMSI, o conceito

No Windows existe uma peça central para a detecção de scripts, a Antimalware Scan Interface, conhecida como AMSI. É uma interface que a Microsoft oferece para que conteúdo seja inspecionado pelo antivírus no momento exato em que vai ser executado, mesmo que tenha chegado ofuscado ou decodificado em memória. Quando o PowerShell, o motor de scripts do Windows ou uma macro do Office vão rodar um bloco de código, eles entregam esse código à AMSI, que repassa ao antivírus registrado, se o conteúdo for malicioso a execução é barrada ali mesmo.

O detalhe que torna a AMSI tão relevante é que ela resolve justamente o ponto fraco da ofuscação. Não importa o quanto você embaralhe um script, quando ele finalmente for executado em claro na memória, a AMSI vê a versão real, por isso ofuscar sozinho não basta contra um Windows com AMSI ativa.

É por isso que, no contexto de ATT&CK, existe a subtécnica Impair Defenses - Disable or Modify Tools, T1562.001, que cobre a ideia de desligar ou interferir em ferramentas de defesa, e a AMSI é um dos alvos típicos desse tipo de técnica. O conceito de bypass de AMSI é, em alto nível, fazer a interface deixar de inspecionar o conteúdo, seja interferindo no componente que faz a ponte com o antivírus, seja evitando o caminho de código que passa por ela. O detalhe de implementação muda a cada atualização do Windows e não é o foco aqui, o que importa para você é entender por que a AMSI existe e o que o bypass busca anular, a inspeção do conteúdo no instante da execução.

## LOLBins e o projeto LOLBAS

Uma das formas mais elegantes de evasão é não trazer ferramenta nenhuma, e sim usar o que já vem instalado e assinado pelo próprio fabricante do sistema. Esses binários legítimos que podem ser desviados para fins ofensivos são chamados de LOLBins, de Living Off the Land Binaries, e a ideia geral de usar o que já existe no ambiente é a técnica Use Alternate Authentication Material e, mais diretamente, o conceito abrigado em System Binary Proxy Execution, T1218, do ATT&CK.

A vantagem é dupla, esses binários são confiáveis e assinados, então passam por listas de permissão e raramente disparam alertas por si só, e como não há arquivo estranho no disco, a detecção por assinatura de malware não tem o que encontrar. O exemplo clássico é um utilitário do próprio Windows capaz de baixar um arquivo da internet ou executar código de uma biblioteca, tarefas legítimas que também servem a um atacante.

O catálogo de referência é o projeto LOLBAS, de Living Off the Land Binaries, Scripts and Libraries. É um repositório mantido pela comunidade que lista binários, scripts e bibliotecas nativos do Windows junto das funcionalidades que podem ser abusadas, como download de arquivo, execução de código, bypass de UAC e cópia de dados. No mundo Unix existe o projeto irmão GTFOBins com a mesma ideia. Para o operador, consultar o LOLBAS antes de trazer ferramenta externa é um reflexo, muitas vezes a tarefa que você precisa já pode ser feita com um binário que o EDR considera inofensivo.

## A tática Defense Evasion TA0005

No MITRE ATT&CK, uma tática é o porquê, o objetivo do adversário, e uma técnica é o como. A tática Defense Evasion, TA0005, agrupa todas as técnicas cujo objetivo é evitar ser detectado. Vale conhecer alguns identificadores reais para situar o que vimos:

| Técnica | ID | Ideia |
| --- | --- | --- |
| Obfuscated Files or Information | T1027 | Esconder código embaralhando ou codificando |
| Deobfuscate/Decode Files or Information | T1140 | Reverter o encoding em tempo de execução |
| Impair Defenses | T1562 | Desligar ou degradar ferramentas de defesa |
| Disable or Modify Tools | T1562.001 | Caso específico, mexer no AV/EDR e afins |
| System Binary Proxy Execution | T1218 | Executar via binário legítimo do sistema |
| Indicator Removal | T1070 | Apagar logs e rastros deixados |

Mapear suas ações contra esses identificadores tem valor concreto no relatório de um pentest, porque o time de defesa fala a língua do ATT&CK, quando você escreve que usou T1218 para execução e T1027 para ofuscação, o defensor sabe exatamente quais detecções deveriam ter disparado e onde o monitoramento falhou.

## Dicas e erros comuns

- Entenda que ofuscar engana assinatura mas não comportamento, contra EDR a aparência do arquivo importa pouco
- Antes de subir ferramenta externa, consulte LOLBAS e GTFOBins, muitas vezes um binário nativo resolve e não levanta alerta
- Erro comum, achar que base64 é segurança, é só representação, qualquer defesa decodifica trivialmente e a técnica T1140 existe exatamente para pegar isso
- Erro comum, ignorar a AMSI em alvos Windows, ofuscar um script PowerShell sem considerar a inspeção no momento da execução não adianta
- Documente cada técnica de evasão pelo ID do ATT&CK no relatório, isso traduz seu trabalho ofensivo em ação defensiva concreta
- Lembre do escopo, essas técnicas só se aplicam a alvos com autorização por escrito, evasão fora de escopo é crime, não pentest

## Resumo

Você viu que as defesas detectam por assinatura, procurando bytes e padrões conhecidos, e por comportamento, observando ações e processos, e que ofuscação e encoding enganam a primeira mas não a segunda. Entendeu que a AMSI no Windows inspeciona conteúdo no instante da execução e por isso neutraliza a ofuscação sozinha, e que o conceito de bypass busca anular essa inspeção. Conheceu a ideia dos LOLBins e o catálogo LOLBAS, e situou tudo na tática Defense Evasion TA0005 do MITRE ATT&CK com técnicas reais como T1027, T1140, T1562 e T1218.

### Mini-tarefa

Sem executar nada contra sistemas de terceiros, faça o seguinte exercício de pesquisa:

1. Abra o site do MITRE ATT&CK e navegue até a tática Defense Evasion TA0005, leia a descrição e conte quantas técnicas ela agrupa
2. Escolha a técnica T1027 e liste três subtécnicas que ela possui
3. Abra o projeto LOLBAS e encontre um binário nativo do Windows com a função de download de arquivo, anote qual é e que comando o abusa
4. Escreva duas linhas explicando por que ofuscação sozinha não vence a AMSI

## Referências

- [MITRE ATT&CK - Defense Evasion (TA0005)](https://attack.mitre.org/tactics/TA0005/)
- [MITRE ATT&CK - Obfuscated Files or Information (T1027)](https://attack.mitre.org/techniques/T1027/)
- [MITRE ATT&CK - System Binary Proxy Execution (T1218)](https://attack.mitre.org/techniques/T1218/)
- [LOLBAS - Living Off The Land Binaries, Scripts and Libraries](https://lolbas-project.github.io/)
