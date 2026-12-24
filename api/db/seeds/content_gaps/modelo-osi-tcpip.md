# 0.1 - Modelo TCP-IP e Camadas

Quando você abre um site, manda uma mensagem ou faz qualquer coisa na internet, o seu computador precisa conversar com outro computador, e essa conversa segue regras bem definidas que organizam como os dados saem de um lado e chegam do outro, e o modelo TCP-IP é o nome do conjunto dessas regras divididas em quatro camadas, cada uma cuidando de um pedaço do trabalho.

Este submódulo ensina o básico dessa divisão em camadas, o que é um endereço IP, o que é uma porta, como os dados viajam empacotados e como dois computadores combinam que vão começar a trocar informação, e no fim você vai conseguir explicar o caminho de um pacote entre dois computadores e entender por que cada etapa existe.

Você não precisa saber programar nem ter experiência com redes para acompanhar, eu explico cada termo na primeira vez que ele aparece e cada comando antes de pedir que você rode.

## O que é uma rede

Uma rede é um grupo de computadores conectados entre si que conseguem trocar dados, a internet é a maior rede que existe, mas a rede da sua casa com o notebook e o celular conectados ao roteador também é uma rede.

Para que um computador encontre outro nessa rede, cada um precisa de um endereço único chamado endereço IP (Internet Protocol), que funciona como o número da sua casa numa rua, por exemplo `192.168.1.10`, e sem esse endereço nenhum dado sabe para onde ir.

Além do endereço, existe o conceito de porta, que é um número de 0 a 65535 usado para identificar qual programa no computador vai receber o dado, como se o IP fosse o endereço do prédio e a porta fosse o número do apartamento, então quando você acessa um site, o navegador se conecta no IP do servidor na porta 80 (HTTP) ou 443 (HTTPS).

Por fim, os dados não viajam de uma vez só, eles são divididos em pedaços chamados pacotes, cada pacote carrega um trecho da informação junto com o endereço de origem, o endereço de destino e outros campos de controle que garantem a entrega.

## As quatro camadas

O modelo TCP-IP organiza a comunicação em quatro camadas, de baixo para cima, cada uma resolvendo um problema diferente e entregando o resultado para a camada seguinte.

**Acesso a rede** é a camada mais baixa, ela cuida de colocar os dados no meio físico, seja um cabo Ethernet, seja uma conexão Wi-Fi, e trabalha com frames (quadros), que são os pacotes no formato que o hardware entende, usando endereços MAC (Media Access Control) para identificar cada placa de rede no segmento local.

**Internet** é a camada que resolve o problema de levar o pacote de uma rede para outra, ela usa o protocolo IP para endereçamento e roteamento, decidindo por qual caminho o pacote deve seguir até chegar ao destino, mesmo que ele precise passar por dezenas de roteadores no meio do trajeto.

**Transporte** é a camada que cuida da comunicação entre programas, não entre máquinas, usando dois protocolos principais, TCP (Transmission Control Protocol), que garante que os dados cheguem inteiros e na ordem certa, e UDP (User Datagram Protocol), que é mais rápido mas não faz essa garantia.

**Aplicação** é a camada do topo, onde ficam os protocolos que você usa no dia a dia sem perceber, como HTTP (páginas web), DNS (tradução de nomes como `google.com` para endereços IP), SSH (acesso remoto seguro) e SMTP (envio de e-mail).

## Como funciona na prática

Encapsulamento é a ideia central, cada camada embrulha o dado da camada de cima adicionando seu próprio cabeçalho, como um envelope dentro de outro envelope.

Quando você digita `google.com` no navegador, a camada de aplicação cria uma requisição HTTP com o pedido da página, a camada de transporte embrulha essa requisição num segmento TCP adicionando a porta de origem e a porta de destino (443), a camada de internet embrulha o segmento num pacote IP adicionando o IP de origem e o IP de destino, e a camada de acesso a rede embrulha tudo num frame Ethernet adicionando o endereço MAC de origem e destino.

Quando o pacote chega no servidor, o processo inverso acontece, cada camada lê o seu cabeçalho, faz o que precisa e entrega o conteúdo para a camada de cima, até que a requisição HTTP original chega ao programa que serve o site.

## TCP e UDP

**TCP é o protocolo que estabelece uma conexão antes de enviar dados.** Conexão aqui significa que os dois lados combinam que vão trocar informação e mantêm o controle do que já foi enviado e recebido.

Esse combinado acontece em três passos chamados three-way handshake, primeiro o cliente envia um pacote SYN (de synchronize, sincronizar) dizendo "quero conversar", segundo o servidor responde com SYN-ACK (sincronizar e confirmar) dizendo "aceito, vamos", terceiro o cliente envia um ACK (acknowledge, confirmação) dizendo "combinado, começando", e só depois disso os dados começam a fluir, com cada pedaço sendo confirmado e retransmitido se necessário.

**UDP não faz esse combinado.** Ele simplesmente envia o dado e segue em frente sem esperar confirmação, o que o torna mais rápido mas sem garantia de entrega, e por isso é usado em situações onde velocidade importa mais que confiabilidade, como DNS (consultas rápidas de nome), streaming de vídeo e chamadas de voz.

Portas comuns que vale decorar: 80 é HTTP, 443 é HTTPS, 22 é SSH, 53 é DNS, 25 é SMTP, e a combinação de IP de origem, porta de origem, IP de destino e porta de destino é o que identifica cada conexão individual na rede.

## Endereços e sub-redes

Um endereço IP como `192.168.1.10` tem duas partes, a parte de rede (que identifica a rede) e a parte de host (que identifica a máquina dentro da rede), e a notação CIDR (Classless Inter-Domain Routing) indica onde uma termina e a outra começa.

Quando você vê `192.168.1.0/24`, o `/24` significa que os primeiros 24 bits são a parte de rede e os 8 restantes são a parte de host, na prática isso quer dizer que todos os endereços de `192.168.1.0` a `192.168.1.255` pertencem a mesma rede, com `192.168.1.0` sendo o endereço da rede, `192.168.1.255` sendo o endereço de broadcast (mensagem para todos) e os 254 endereços no meio (`192.168.1.1` a `192.168.1.254`) sendo utilizáveis por máquinas.

Um `/26` divide a faixa em blocos menores de 64 endereços, com 62 utilizáveis por bloco, e um `/28` em blocos de 16 com 14 utilizáveis, e entender isso é essencial porque se você calcular errado a faixa, qualquer ferramenta que dependa dessa conta vai operar na rede errada.

## Por que isso importa para segurança

**Cada camada é uma superfície diferente para ataque e para defesa.**

Um firewall tradicional trabalha nas camadas de internet e transporte, ele decide bloquear ou permitir tráfego olhando endereços IP e portas, então ele consegue barrar acesso a porta 22 de fora da rede mas não consegue distinguir uma requisição HTTP legítima de uma maliciosa, porque ele não lê o conteúdo da camada de aplicação.

Um proxy ou WAF (Web Application Firewall) trabalha na camada de aplicação, ele lê o conteúdo HTTP e pode bloquear requisições suspeitas, mas não enxerga o que acontece nas camadas abaixo dele, como um pacote com TTL (Time to Live) manipulado ou um problema de fragmentação IP.

Entender em qual camada cada controle opera é o que diferencia diagnosticar um problema de ficar adivinhando, e conforme você avançar no roadmap, toda ferramenta de análise e scan vai fazer mais sentido porque você sabe em qual camada ela atua e o que ela consegue ou não enxergar.

## Na prática

Este lab usa Docker (uma ferramenta que cria ambientes isolados chamados containers) para subir um servidor web temporário na sua máquina e observar a comunicação, e usa o terminal (a interface de linha de comando do seu sistema, no Linux você abre com Ctrl+Alt+T).

1. Abra o terminal e rode o comando abaixo para criar um container com o servidor web nginx escutando na porta 8080 da sua máquina:

```bash
docker run -d --name alvo-web -p 8080:80 nginx:alpine
```

2. Rode o comando abaixo para fazer uma requisição HTTP ao servidor, `curl` é uma ferramenta de linha de comando que faz requisições web, `-s` silencia a barra de progresso, `-o /dev/null` descarta o conteúdo da página e `-w '%{http_code}\n'` imprime só o código de resposta:

```bash
curl -s -o /dev/null -w '%{http_code}\n' http://127.0.0.1:8080
```

A saída esperada é `200`, que significa que o servidor recebeu a requisição e respondeu com sucesso.

3. Rode o comando abaixo para ver quais portas estão abertas e qual programa está usando cada uma, `ss` é uma ferramenta que lista conexões de rede, `-t` mostra conexões TCP, `-u` mostra UDP, `-l` mostra só as que estão escutando, `-p` mostra o processo dono e `-n` mostra números em vez de nomes:

```bash
ss -tulpn
```

Na saída, procure uma linha com `0.0.0.0:8080` ou `:::8080`, isso confirma que o nginx está escutando na porta 8080 e acessível de qualquer endereço da máquina.

4. Para ver os endereços IP das suas interfaces de rede e a rota padrão (para onde vai o tráfego que não pertence a nenhuma rede local), rode:

```bash
ip -br addr
ip route
```

5. Para limpar, remova o container sem deixar porta publicada na máquina:

```bash
docker rm -f alvo-web
```

## Exercício

1. Calcule na mão a rede, o broadcast e a quantidade de endereços utilizáveis para `10.10.10.0/24` e `10.10.10.0/26`, depois confira com o script abaixo:

```bash
python3 -c "
import ipaddress
for cidr in ('10.10.10.0/24', '10.10.10.0/26'):
    rede = ipaddress.ip_network(cidr)
    hosts = list(rede.hosts())
    print(cidr, 'rede', rede.network_address, 'broadcast', rede.broadcast_address,
          'utilizáveis', len(hosts))
"
```

2. Desenhe num papel o caminho de uma requisição HTTP desde o navegador até o servidor, indicando qual camada adiciona qual cabeçalho (HTTP, TCP com portas, IP com endereços, Ethernet com MACs).

## Checklist

- [ ] Sei explicar o que é um endereço IP, uma porta e um pacote.
- [ ] Sei nomear as quatro camadas do TCP-IP e o que cada uma faz.
- [ ] Sei explicar encapsulamento com um exemplo concreto.
- [ ] Sei descrever o three-way handshake passo a passo (SYN, SYN-ACK, ACK).
- [ ] Sei diferenciar TCP de UDP pelo comportamento e pelo caso de uso.
- [ ] Calculo rede, broadcast e faixa utilizável de um /24 e um /26 sem consultar tabela.
- [ ] Sei usar `ss -tulpn` para descobrir quais portas estão abertas e qual processo usa cada uma.

## Leituras recomendadas

- [RFC 791 - Internet Protocol](https://www.rfc-editor.org/rfc/rfc791)
- [RFC 793 - Transmission Control Protocol](https://www.rfc-editor.org/rfc/rfc793)
- [RFC 768 - User Datagram Protocol](https://www.rfc-editor.org/rfc/rfc768)
- [How DNS Works - comic](https://howdns.works/)
- [Julia Evans - Networking Zines](https://wizardzines.com/zines/networking/)

## Critério de conclusão

Você consegue desenhar o caminho de um pacote entre dois hosts, camada por camada, explicar o que cada camada adiciona e remove, e identificar em qual camada um firewall e um proxy atuam.
