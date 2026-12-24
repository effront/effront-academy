## Introdução

O ARP é o protocolo que traduz endereços IP em endereços MAC dentro de uma rede local, sem ele os computadores sabem para qual IP querem enviar, mas não sabem para qual placa de rede entregar o quadro Ethernet. O problema é que o ARP foi desenhado nos anos 80 sem nenhuma preocupação com autenticação, qualquer host pode responder por qualquer IP e os demais acreditam na resposta, essa confiança cega é o que permite o ataque de ARP spoofing e, a partir dele, o posicionamento Man-in-the-Middle, onde o atacante se coloca no meio do caminho entre a vítima e o gateway.

Nesta aula você vai entender por que o ARP é inseguro por desenho, como funciona o envenenamento de cache, quais ferramentas reais executam o ataque, como o tráfego é interceptado depois que a posição de MitM é alcançada e como a rede se defende. Todo o conteúdo pressupõe um laboratório próprio ou uma rede com autorização por escrito, executar isso em rede alheia é crime.

Objetivos de aprendizado:

- Entender como o ARP resolve IP para MAC e por que não tem autenticação
- Descrever o envenenamento de cache ARP e o posicionamento Man-in-the-Middle
- Reconhecer as ferramentas reais que executam o ataque, bettercap, arpspoof e ettercap
- Interceptar e inspecionar tráfego depois de alcançar a posição de MitM
- Aplicar mitigações como Dynamic ARP Inspection e port security

## Como o ARP funciona e por que é inseguro

O ARP está descrito na RFC 826 e tem um fluxo simples. Quando um host quer falar com um IP na mesma sub-rede e não conhece o MAC correspondente, ele envia um ARP Request em broadcast, uma pergunta do tipo "quem tem o IP 192.168.1.1, responda para o meu MAC". O dono daquele IP responde com um ARP Reply em unicast informando o próprio MAC, e o host que perguntou guarda esse par IP-MAC em uma tabela temporária, o cache ARP.

O defeito fundamental é que o protocolo não verifica nada. Não existe assinatura, não existe desafio, não existe sessão. Um host aceita um ARP Reply mesmo que nunca tenha enviado o Request correspondente, isso se chama gratuitous ARP e é um recurso legítimo usado, por exemplo, quando uma máquina troca de placa de rede e precisa avisar a rede. O atacante abusa justamente desse recurso, ele envia replies não solicitados dizendo "o IP do gateway sou eu" e os vizinhos atualizam o cache sem questionar.

O cache ARP também expira depois de alguns segundos ou minutos, dependendo do sistema, por isso o ataque precisa ser contínuo, o atacante reenvia as respostas falsas em intervalos curtos para manter o envenenamento ativo antes que a entrada legítima volte.

## Envenenamento de cache e posicionamento MitM

O ARP spoofing clássico envenena duas tabelas ao mesmo tempo para criar o Man-in-the-Middle. Suponha uma vítima em 192.168.1.10 e o gateway em 192.168.1.1, o atacante em 192.168.1.66 faz o seguinte:

```text
Para a vítima (.10):   "o MAC do gateway .1 sou eu"
Para o gateway (.1):   "o MAC da vítima .10 sou eu"
```

Com os dois caches envenenados, todo pacote que a vítima manda para a internet passa primeiro pela máquina do atacante, que o repassa ao gateway real, e toda resposta que volta também passa pelo atacante antes de chegar à vítima. O atacante virou um salto invisível no meio do caminho.

Para que a vítima não perca conexão, o atacante precisa habilitar o encaminhamento de pacotes no próprio sistema, caso contrário o tráfego morre nele e a vítima percebe a queda. No Linux isso é feito ligando o IP forwarding:

```bash
# Habilita encaminhamento IPv4 no atacante
sudo sysctl -w net.ipv4.ip_forward=1
```

Com o forwarding ligado, o ataque fica transparente, a vítima continua navegando normalmente enquanto o atacante observa e manipula o fluxo.

## Seção prática - ferramentas reais

A ferramenta mais prática hoje é o bettercap, que já integra o envenenamento ARP, o sniffing e a manipulação de tráfego em um só console. O fluxo típico começa escolhendo a interface e ligando o módulo de spoofing:

```bash
# Inicia o bettercap na interface de laboratório
sudo bettercap -iface eth0
```

Dentro do console interativo do bettercap, os comandos abaixo configuram e disparam o ataque:

```text
set arp.spoof.targets 192.168.1.10
arp.spoof on
net.sniff on
```

O `arp.spoof.targets` define a vítima, o `arp.spoof on` começa a enviar os replies falsos envenenando a vítima e o gateway, e o `net.sniff on` liga o farejador que mostra o tráfego que passa. O bettercap por padrão habilita o full duplex, envenenando os dois lados, e cuida do IP forwarding internamente.

A abordagem clássica usa o conjunto dsniff, cujo utilitário `arpspoof` faz só o envenenamento, uma instância por direção:

```bash
# Envenena a vitima dizendo que somos o gateway
sudo arpspoof -i eth0 -t 192.168.1.10 192.168.1.1

# Em outro terminal, envenena o gateway dizendo que somos a vitima
sudo arpspoof -i eth0 -t 192.168.1.1 192.168.1.10
```

A opção `-t` indica o alvo e o último argumento é o host que o atacante está fingindo ser. Como o arpspoof só envenena, você precisa ligar o IP forwarding à parte e usar outra ferramenta, como tcpdump ou Wireshark, para capturar.

O ettercap oferece um caminho intermediário, com interface de texto ou gráfica, menu de hosts e o ataque de MitM por ARP poisoning embutido, é útil quando você quer selecionar alvos de uma lista varrida da rede em vez de digitar IPs.

## Interceptando o tráfego na prática

Alcançada a posição de MitM, o atacante captura tudo que passa. O que se obtém depende de o tráfego estar ou não cifrado. Protocolos antigos ou mal configurados que trafegam em texto claro, como HTTP sem TLS, FTP, Telnet e POP3, entregam credenciais e conteúdo diretamente, basta abrir a captura e procurar.

```bash
# Captura so o trafego da vitima e salva em arquivo para analise
sudo tcpdump -i eth0 host 192.168.1.10 -w captura.pcap
```

O arquivo pode ser aberto no Wireshark, onde você aplica Follow TCP Stream para remontar cada conversa. Já o tráfego HTTPS aparece sob TLS e não é legível sem as chaves de sessão, o posicionamento MitM por si só não quebra a criptografia, por isso ataques modernos combinam o ARP spoofing com tentativas de downgrade ou com proxies, mas um cliente que valida certificados e aplica HSTS recusa essas tentativas e exibe alerta.

## Dicas, erros comuns e mitigação

- Erro comum, esquecer de ligar o IP forwarding com arpspoof puro, a vítima perde internet e desconfia na hora
- Erro comum, deixar o ataque rodando em rede de produção sem autorização, além de ilegal, pode derrubar a rede se o envenenamento conflitar com muitos hosts
- Esperar ver HTTPS em claro, não vai, o MitM mostra TLS cifrado a menos que o cliente aceite um certificado forjado
- Ao encerrar, o bettercap reenvia os ARP corretos para restaurar os caches, se você matar o processo bruscamente a vítima fica com cache envenenado até expirar

Do lado da defesa, a mitigação principal é o Dynamic ARP Inspection, um recurso de switches gerenciados que valida cada ARP Reply contra uma tabela confiável, construída a partir do DHCP snooping, e descarta respostas que não batem. Complementa com port security, que limita quantos MACs podem aparecer em cada porta do switch e bloqueia a porta diante de comportamento anômalo. Em hosts críticos, entradas ARP estáticas para o gateway impedem a sobrescrita, e a segmentação por VLAN reduz o alcance do broadcast, já que o ARP só atua dentro do mesmo domínio de camada 2. Por fim, usar sempre protocolos cifrados com validação de certificado torna o conteúdo inútil mesmo que o atacante consiga interceptar.

## Resumo

Você viu que o ARP resolve IP para MAC sem nenhuma autenticação, que o envenenamento de cache abusa dos replies não solicitados para convencer vítima e gateway de que o atacante é o outro lado, e que com IP forwarding ligado isso cria um Man-in-the-Middle transparente. Conheceu bettercap, arpspoof do dsniff e ettercap como ferramentas reais, entendeu que o tráfego em claro é exposto enquanto o TLS validado resiste, e revisou as defesas, Dynamic ARP Inspection, port security, entradas estáticas e segmentação.

### Mini-tarefa

Em um laboratório próprio com duas máquinas virtuais e um roteador virtual, faça o seguinte:

1. Inspecione o cache ARP da vítima antes do ataque com `arp -a` e anote o MAC do gateway
2. Habilite o IP forwarding no atacante e dispare o ARP spoofing com a ferramenta de sua escolha
3. Confirme pelo `arp -a` da vítima que o MAC do gateway mudou para o do atacante
4. Capture o tráfego e identifique uma conexão HTTP em claro com Follow TCP Stream
5. Encerre o ataque e verifique que o cache da vítima volta ao MAC legítimo

## Referências

- [RFC 826 - An Ethernet Address Resolution Protocol](https://www.rfc-editor.org/rfc/rfc826)
- [bettercap Documentation](https://www.bettercap.org/)
- [Cisco - Configuring Dynamic ARP Inspection](https://www.cisco.com/c/en/us/td/docs/switches/lan/catalyst9300/software/release/17-x/configuration_guide/sec/b_17x_sec_9300_cg/configuring_dynamic_arp_inspection.html)
