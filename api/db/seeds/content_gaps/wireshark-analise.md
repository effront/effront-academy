---
title: "Wireshark - Análise de Tráfego"
duration_minutes: 45
xp: 100
difficulty: beginner
prerequisites:
  - modelo-tcp-ip
  - protocolo-http
lab: false
---

## Introdução

O Wireshark é o analisador de protocolos de rede mais usado em pentest, ele captura os pacotes que entram e saem de uma interface, decodifica cada camada e transforma tráfego bruto em algo legível. Para quem faz teste de invasão, saber ler uma captura é o que separa adivinhar de confirmar, você vê exatamente o que foi enviado pela rede, qual credencial passou em texto claro e qual resposta o servidor devolveu.

Nesta aula você vai aprender a diferença entre os dois tipos de filtro, a navegar pela anatomia de uma captura, a seguir um fluxo completo e a interpretar um handshake TCP junto de uma requisição HTTP, usando apenas filtros e recursos reais da ferramenta.

Objetivos de aprendizado:

- Entender a diferença entre capture filters e display filters e quando usar cada um
- Ler as camadas de um pacote e escolher as colunas úteis para triagem
- Seguir um fluxo com o recurso Follow TCP Stream e Follow HTTP Stream
- Aplicar filtros reais para isolar tráfego por IP, porta, protocolo e método HTTP
- Reconhecer o handshake TCP de três vias e uma requisição HTTP na prática

## Captura vs display filters

O Wireshark tem dois mecanismos de filtragem distintos, e confundir os dois é o erro mais comum de quem está começando.

O **capture filter** decide o que entra na captura, ele age antes do pacote ser gravado, usa a sintaxe da biblioteca libpcap (a mesma do tcpdump) e descarta de forma permanente tudo que não casa. Você escolhe um capture filter quando quer reduzir volume em uma rede movimentada ou quando só interessa um host específico. O que ficou de fora não pode ser recuperado depois.

O **display filter** decide o que você vê, ele age sobre uma captura já gravada, usa a sintaxe própria do Wireshark, muito mais rica, e apenas esconde o que não casa sem apagar nada. É o filtro que você vai usar o tempo todo durante a análise, porque pode trocar, refinar e limpar quantas vezes quiser sem perder dados.

| Aspecto | Capture filter | Display filter |
| --- | --- | --- |
| Quando age | Durante a captura | Depois da captura |
| Sintaxe | libpcap / BPF | Sintaxe do Wireshark |
| Efeito | Descarta pacotes de vez | Apenas oculta da tela |
| Exemplo | `host 10.0.0.5` | `ip.addr == 10.0.0.5` |
| Exemplo | `tcp port 80` | `tcp.port == 80` |

Repare que a escrita muda, o capture filter `host 10.0.0.5` tem um equivalente de display filter `ip.addr == 10.0.0.5`, não dá para misturar as duas sintaxes no mesmo campo. Na dúvida, capture tudo com um capture filter amplo ou nenhum, depois refine à vontade com display filters.

## Anatomia de uma captura

A janela principal tem três painéis empilhados. No topo fica a lista de pacotes, cada linha é um pacote com suas colunas. No meio fica a árvore de detalhes, que mostra o pacote decodificado camada por camada. Embaixo fica o painel de bytes, com o conteúdo bruto em hexadecimal e ASCII.

A árvore de detalhes segue as camadas do modelo TCP/IP, de baixo para cima na pilha mas de cima para baixo na tela:

- **Frame** - metadados do Wireshark, número do pacote, tamanho e horário
- **Ethernet** - endereços MAC de origem e destino
- **IP** - endereços IP de origem e destino, TTL, protocolo encapsulado
- **TCP ou UDP** - portas de origem e destino, flags, números de sequência
- **Camada de aplicação** - HTTP, DNS, TLS e outros, quando presentes

Para triagem rápida vale ajustar as colunas da lista, as mais úteis no dia a dia são o tempo relativo, IP de origem, IP de destino, protocolo, tamanho e a coluna Info, que resume o pacote em linguagem legível. Você pode adicionar colunas customizadas, por exemplo uma coluna com `tcp.port` ou `http.host`, clicando com o botão direito sobre o campo na árvore de detalhes e escolhendo aplicar como coluna.

Quando você identifica um pacote interessante, clique com o botão direito e escolha **Follow**, o Wireshark oferece Follow TCP Stream, Follow HTTP Stream e outros conforme o protocolo. O Follow reúne todos os pacotes daquela conversa e remonta o diálogo completo, com o que o cliente enviou em uma cor e o que o servidor respondeu em outra, isso é o recurso que mais economiza tempo, porque você lê a requisição e a resposta inteiras sem pular de pacote em pacote. Ao seguir um fluxo, o Wireshark aplica automaticamente um display filter do tipo `tcp.stream eq 0`, isolando só aquela conversa.

## Seção prática - filtros reais

Esta tabela reúne display filters reais que você vai usar com frequência, digite qualquer um deles na barra de filtro no topo e pressione Enter.

| Filtro | O que faz |
| --- | --- |
| `http` | Mostra só tráfego HTTP |
| `dns` | Mostra só consultas e respostas DNS |
| `tcp.port == 80` | Pacotes TCP na porta 80 |
| `ip.addr == 192.168.1.10` | Qualquer pacote de ou para esse IP |
| `ip.src == 192.168.1.10` | Pacotes com esse IP de origem |
| `ip.dst == 192.168.1.10` | Pacotes com esse IP de destino |
| `tcp.flags.syn == 1 && tcp.flags.ack == 0` | Apenas os SYN iniciais |
| `http.request.method == "POST"` | Requisições HTTP POST |
| `http.response.code == 200` | Respostas HTTP com status 200 |
| `tcp.stream eq 3` | Isola a conversa TCP de número 3 |
| `http contains "senha"` | Pacotes HTTP cujo conteúdo tem a palavra senha |

Você combina condições com `&&` para E lógico, `||` para OU lógico e `!` para negação, por exemplo `http && ip.addr == 192.168.1.10` mostra só o HTTP daquele host. Quando o filtro fica verde a sintaxe está válida, quando fica vermelho há um erro de escrita, e amarelo é um aviso de que o filtro pode não fazer o que você espera.

## Handshake TCP e requisição HTTP na prática

Toda conexão TCP começa com o handshake de três vias descrito na RFC 793, três pacotes que estabelecem a sessão antes de qualquer dado. Para isolá-lo, aplique o filtro `tcp.flags.syn == 1`, você vai ver a sequência:

```text
1  Cliente -> Servidor   SYN           (quero abrir conexão)
2  Servidor -> Cliente   SYN, ACK      (aceito e também quero)
3  Cliente -> Servidor   ACK           (confirmado, conexão aberta)
```

No primeiro pacote o cliente envia um segmento com a flag SYN ligada e um número de sequência inicial. O servidor responde com SYN e ACK juntos, reconhecendo o do cliente e propondo o seu. O cliente devolve um ACK e a conexão está estabelecida, a partir daí os dados podem fluir. Na coluna Info o Wireshark escreve literalmente `[SYN]`, `[SYN, ACK]` e `[ACK]`, então você reconhece o padrão de olho.

Depois do handshake vem o tráfego de aplicação. Se for HTTP sem TLS, aplique `http.request` para ver as requisições, clique em uma delas e expanda a camada HTTP na árvore de detalhes, você verá a linha de requisição com o método e o caminho, os cabeçalhos como `Host` e `User-Agent`, e o corpo quando houver. Agora use Follow HTTP Stream sobre essa requisição:

```text
GET /login HTTP/1.1
Host: exemplo.local
User-Agent: Mozilla/5.0
Accept: text/html

HTTP/1.1 200 OK
Content-Type: text/html
Content-Length: 1256

<html>...
```

A parte de cima é o que o cliente enviou, a de baixo é a resposta do servidor. Se a aplicação usar HTTPS, esse conteúdo aparece cifrado sob o protocolo TLS, e você só verá os dados em claro se tiver as chaves de sessão para descriptografar, caso contrário o Follow mostra apenas bytes embaralhados.

## Dicas de triagem rápida e erros comuns

- Comece amplo e refine, aplique `http` ou `dns` primeiro para ter uma noção do que existe, depois estreite por IP ou porta
- Use a coluna Info como primeira leitura, ela já resume status HTTP, flags TCP e consultas DNS
- Para achar credenciais em texto claro, teste `http.request.method == "POST"` combinado com Follow HTTP Stream
- Clique com o botão direito em um campo e escolha "Apply as Filter" para o Wireshark montar o filtro para você, ótimo para aprender a sintaxe
- Erro comum, escrever `ip.addr = 10.0.0.5` com um só igual, o display filter exige `==` para comparação
- Erro comum, misturar sintaxes, `tcp.port == 80` é display filter e não funciona no campo de capture filter, lá o correto é `tcp port 80`
- Erro comum, esquecer que HTTPS não mostra conteúdo em claro sem as chaves, se você só vê TLS é isso que está acontecendo, não é falha da ferramenta

## Resumo

Você viu que capture filters decidem o que é gravado e usam a sintaxe libpcap, enquanto display filters decidem o que é exibido e usam a sintaxe rica do Wireshark. Aprendeu a navegar pelos três painéis e pela árvore de camadas, a ajustar colunas para triagem e a usar Follow TCP Stream e Follow HTTP Stream para remontar uma conversa inteira. Por fim, identificou o handshake de três vias SYN, SYN-ACK e ACK, e leu uma requisição HTTP completa com sua resposta.

### Mini-tarefa

Pegue um arquivo de captura de exemplo, pode ser um `.pcap` que você mesmo gere navegando em um site de teste local, e faça o seguinte:

1. Aplique `tcp.flags.syn == 1` e localize um handshake de três vias completo
2. Troque para o filtro `http.request.method == "GET"` e escolha uma requisição
3. Use Follow HTTP Stream e identifique o método, o caminho, o cabeçalho `Host` e o status da resposta
4. Monte um único filtro combinado que mostre apenas o HTTP trocado com um IP específico

## Referências

- [Wireshark User's Guide](https://www.wireshark.org/docs/wsug_html_chunked/)
- [Wireshark Display Filter Reference](https://www.wireshark.org/docs/dfref/)
- [RFC 793 - Transmission Control Protocol](https://www.rfc-editor.org/rfc/rfc793)
- [RFC 9110 - HTTP Semantics](https://www.rfc-editor.org/rfc/rfc9110)
