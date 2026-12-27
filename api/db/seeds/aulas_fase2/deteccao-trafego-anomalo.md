# Detecção de Tráfego Anômalo (DNS Tunneling e Beacon de C2)

## Objetivos de aprendizado

Ao final desta aula você será capaz de reconhecer, em uma captura de rede, dois sinais clássicos de comprometimento, o tunelamento de dados sobre DNS e o batimento regular de um canal de comando e controle, você vai aprender a medir esses sinais com critérios objetivos em vez de palpite, e vai praticar a disciplina mais importante da detecção, que é separar o que é malicioso do que apenas se parece com malicioso.

## Introdução

A maior parte do tráfego de uma rede é repetitivo e sem graça, justamente por isso o que é anômalo costuma se destacar quando você sabe o que medir. Duas técnicas aparecem com frequência em investigações reais, o atacante que usa o próprio DNS da rede como túnel para vazar dados, e o implante que, uma vez instalado, liga de volta para o servidor do atacante em intervalos regulares, o chamado beacon. Nesta aula vamos olhar para capturas que exibem exatamente esses dois padrões, e vamos construir o raciocínio que transforma uma suspeita em evidência.

## Conceitos: DNS como canal de exfiltração

O DNS foi desenhado para traduzir nomes em endereços, e a RFC 1035 define que um nome é uma sequência de rótulos, cada rótulo com no máximo 63 octetos e o nome inteiro com no máximo 255 octetos. Nada nessa especificação obriga o rótulo a ser legível por humanos, e é dessa brecha que o atacante se aproveita. Para exfiltrar dados por DNS, o implante pega o arquivo ou o comando que quer transmitir, codifica em base32, que usa apenas as letras de a a z e os dígitos de 2 a 7, e coloca esse bloco codificado como o primeiro rótulo de um nome sob um domínio que o atacante controla, algo como `efcret6wrpm5beavj6ykde7kenjbwhjt5c2rclrjtj5cyw7v56c6k4.t.treino-dns.lab`. A cada consulta, mais um pedaço do dado atravessa a rede disfarçado de resolução de nome, e isso tende a passar por firewalls que liberam DNS sem inspeção. A técnica é catalogada pela MITRE ATT&CK como T1071.004, protocolo de camada de aplicação via DNS, e o uso de DNS como transporte de túnel aparece em T1572.

Três sinais denunciam esse padrão. O primeiro é o comprimento, nomes legítimos raramente têm o primeiro rótulo com trinta ou mais caracteres, enquanto um túnel enche o rótulo até perto do limite de 63. O segundo é a entropia, um texto codificado em base32 distribui os caracteres de forma quase uniforme, o que eleva a entropia para perto de 5 bits por caractere, e na captura de exemplo a média medida foi de 4,43 bits por caractere, bem acima de um nome comum como `www.exemplo.lab`. O terceiro é o volume concentrado, dezenas de nomes distintos, todos sob o mesmo domínio pai, em poucos segundos. Na captura de treino, 60 de 63 consultas tinham o primeiro rótulo com 30 caracteres ou mais, todas sob `t.treino-dns.lab`, um perfil que nenhum navegador humano produz.

## Conceitos: o beacon de comando e controle

Um beacon é o telefonema que o implante faz para casa, ele pergunta ao servidor do atacante se há ordens novas, recebe a resposta e dorme até o próximo ciclo. O que trai o beacon não é o conteúdo, que pode estar cifrado, e sim o ritmo. Tráfego gerado por pessoas é irregular, pausas para ler, cliques fora de hora, picos e silêncios, já o beacon bate como um metrônomo. A ferramenta objetiva para medir isso é o coeficiente de variação do intervalo entre requisições, que é o desvio padrão dividido pela média, um número sem unidade que mede a regularidade. Quanto mais próximo de zero, mais regular, e um valor abaixo de 0,15 é fortemente suspeito.

Na captura de exemplo, o host interno fez 30 requisições ao host `cdn-treino.lab` com intervalo médio de 60 segundos e coeficiente de variação de 0,03, ou seja, um pulso quase perfeito de um minuto, assinatura típica de beacon. No mesmo arquivo, o tráfego para `www.exemplo.lab` tinha 25 requisições com intervalo médio de 81 segundos, mas coeficiente de variação de 0,96, várias vezes maior, o que indica atividade humana ou aplicação normal. O contraste entre os dois números é a aula inteira em uma linha.

## O ponto fundamental: o falso positivo

Aqui está a parte que separa o analista iniciante do maduro, nem tudo que é periódico é malicioso. Clientes de atualização de software consultam o servidor de updates em intervalos regulares, agentes de monitoramento e telemetria enviam métricas de minuto em minuto, o NTP sincroniza relógio com cadência fixa, e sincronizações de nuvem batem de forma ritmada. Todos esses produzem coeficiente de variação baixo, exatamente como um beacon. Se você declarar incidente só porque o CV deu 0,03, vai acusar o agente de antivírus da própria empresa.

A diferença está no contexto, não na estatística isolada. Antes de concluir, verifique o destino, um beacon costuma ir para um domínio jovem, de reputação desconhecida ou recém registrado, enquanto o atualizador vai para um domínio conhecido do fornecedor. Verifique o processo de origem no endpoint, o user-agent da requisição e se o tráfego persiste fora do horário em que a máquina deveria estar ociosa. Trate o coeficiente de variação baixo como um convite para investigar, jamais como um veredito, a regra do bom analista é que heurística levanta a hipótese e o contexto confirma ou derruba.

## Pratica: filtros de exibição do Wireshark

Filtro de exibição só mostra o que já foi capturado, ele não reduz a captura, e pode ser usado tanto na barra do Wireshark quanto com `tshark -r arquivo.pcap -Y 'FILTRO'`. Para o padrão de túnel DNS, comece isolando consultas com nome longo, `dns.flags.response == 0 && dns.qry.name.len > 40`, e depois refine para o perfil base32 do primeiro rótulo com `dns.flags.response == 0 && dns.qry.name matches "^[a-z2-7]{35,}\\."`, que só casa com rótulos de 35 ou mais caracteres compostos pelas letras de a a z e pelos dígitos de 2 a 7. Para investigar o beacon, concentre o tráfego em um host com `http.host == "cdn-treino.lab"` e observe a coluna de tempo, ou isole as aberturas de conexão ao servidor com `tcp.flags.syn == 1 && tcp.flags.ack == 0 && ip.dst == 192.168.56.80` e compare os intervalos, o pulso regular salta aos olhos quando as linhas aparecem alinhadas no tempo.

## Verificação

Responda para si mesmo, por que um nome DNS com primeiro rótulo de 50 caracteres em base32 é suspeito, mas um nome longo de CDN com hífens e números não é, qual número você mediria para distinguir um beacon de tráfego humano e qual faixa desse número liga o alerta, e por fim, diante de um host que bate a cada 60 segundos com coeficiente de variação 0,03, quais três verificações de contexto você faria antes de escrever a palavra incidente no relatório.

## Referencias

- [RFC 1035 - Domain Names: Implementation and Specification](https://www.rfc-editor.org/rfc/rfc1035)
- [MITRE ATT&CK T1071.004 - Application Layer Protocol: DNS](https://attack.mitre.org/techniques/T1071/004/)
- [MITRE ATT&CK T1572 - Protocol Tunneling](https://attack.mitre.org/techniques/T1572/)
- [Wireshark - Display Filter Reference](https://www.wireshark.org/docs/dfref/)
