## Introdução

Esta aula foca nos ataques contra WPA e WPA2 no modo PSK, aquele em que a rede tem uma senha única compartilhada, o cenário doméstico e de pequenos escritórios mais comum. Ao contrário do WEP, que foi quebrado por falhas no próprio algoritmo, o WPA2-PSK não tem um defeito matemático explorável no dia a dia, o caminho realista é capturar o material do handshake e depois tentar adivinhar a senha fora da rede, por força bruta ou dicionário. Entender esse fluxo é essencial para avaliar a segurança de uma rede sem fio em um pentest autorizado.

O pré-requisito prático é uma placa Wi-Fi que suporte modo monitor e injeção de pacotes, sem isso nenhuma das ferramentas funciona. Tudo aqui pressupõe a sua própria rede de laboratório ou uma rede com autorização por escrito, capturar handshakes e quebrar senhas de redes alheias é crime.

Objetivos de aprendizado:

- Colocar a placa em modo monitor e entender por que isso é necessário
- Capturar o handshake 4-way do WPA2 com airodump-ng
- Forçar a reconexão de um cliente com deauth via aireplay-ng
- Entender o ataque PMKID e quando ele dispensa clientes conectados
- Quebrar o material capturado offline com aircrack-ng e hashcat nos modos corretos
- Conhecer as mitigações e o avanço trazido pelo WPA3

## Conceitos - o handshake 4-way

No WPA2-PSK, descrito no padrão IEEE 802.11i, a senha da rede não trafega pelo ar. A partir da senha e do nome da rede deriva-se uma chave mestra chamada PMK, e quando um cliente se conecta, cliente e ponto de acesso executam o handshake 4-way, uma troca de quatro mensagens que prova que ambos conhecem a PMK e deriva as chaves de sessão, sem jamais enviar a senha. Durante essa troca passam valores aleatórios, os nonces, e um código de integridade chamado MIC, calculado com a chave derivada.

O ataque de dicionário explora o fato de que, com o handshake capturado, o atacante tem todos os ingredientes para testar senhas offline, ele pega uma senha candidata, deriva a PMK, calcula o MIC e compara com o MIC capturado, se baterem a senha está certa. Nada disso toca a rede, por isso o cracking é feito em uma máquina potente longe do alvo, e por isso senhas longas e aleatórias são a defesa, elas tornam o espaço de busca inviável.

Basta capturar o suficiente do handshake para reproduzir esse cálculo, na prática as mensagens 2 e 3 carregam o que importa. O desafio é capturar o handshake, e para isso você precisa estar ouvindo no momento em que um cliente se conecta.

## Prática - modo monitor e captura

Primeiro coloque a interface em modo monitor, que faz a placa ouvir todo o tráfego do ar em vez de só o da sua própria conexão. Com a suíte aircrack-ng, o airmon-ng cuida disso e ainda encerra processos que atrapalham:

```bash
# Encerra processos que interferem no modo monitor
sudo airmon-ng check kill

# Coloca a interface em modo monitor, cria wlan0mon
sudo airmon-ng start wlan0
```

Com a interface em monitor, use o airodump-ng para varrer o ambiente e listar as redes, seus BSSIDs, canais e clientes conectados:

```bash
# Varre todas as redes ao alcance
sudo airodump-ng wlan0mon
```

Identifique a rede alvo e anote o BSSID, o endereço MAC do ponto de acesso, e o canal. Agora trave o airodump-ng naquela rede e naquele canal, gravando em arquivo, é aqui que o handshake será capturado se um cliente se conectar:

```bash
# Monitora so a rede alvo no canal dela e grava a captura
sudo airodump-ng -c 6 --bssid AA:BB:CC:DD:EE:FF -w captura wlan0mon
```

Quando um handshake for capturado, o airodump-ng exibe no canto superior direito a indicação `WPA handshake` seguida do BSSID, esse é o sinal de que você tem o que precisa.

## Prática - deauth para forçar o handshake

Esperar um cliente se conectar sozinho pode demorar. A técnica padrão é forçar a reconexão com um ataque de desautenticação, o aireplay-ng envia quadros de deauth que derrubam o cliente, que então se reconecta automaticamente e nesse instante o airodump-ng captura o handshake:

```bash
# Envia 5 deauth ao cliente especifico para forcar reconexao
sudo aireplay-ng --deauth 5 -a AA:BB:CC:DD:EE:FF -c 11:22:33:44:55:66 wlan0mon
```

O `-a` é o BSSID do ponto de acesso e o `-c` é o MAC do cliente alvo, enviar poucos quadros direcionados é mais discreto e educado que um flood, você quer só uma reconexão, não derrubar a rede inteira. Se omitir o `-c`, o deauth vai em broadcast e atinge todos os clientes, o que é mais agressivo e costuma ser desnecessário. Mantenha o airodump-ng rodando em outro terminal enquanto dispara o deauth.

## Prática - o ataque PMKID

Nem sempre há clientes conectados para desautenticar. O ataque PMKID, divulgado pela equipe do hashcat, explora um campo opcional que alguns pontos de acesso enviam já na primeira mensagem do handshake, o PMKID, que é derivado da PMK e pode ser capturado sem nenhum cliente presente, basta interagir diretamente com o ponto de acesso. Isso torna o ataque mais silencioso, sem deauth e sem precisar esperar vítimas.

A captura do PMKID é feita com a suíte hcxdumptool, separada do aircrack-ng, e a conversão para o formato de cracking usa o hcxpcapngtool:

```bash
# Captura trafego apropriado para extrair PMKID
sudo hcxdumptool -i wlan0mon -o captura.pcapng

# Converte a captura para o formato de hash do hashcat
hcxpcapngtool -o hash.hc22000 captura.pcapng
```

Nem todo ponto de acesso envia o PMKID, se o campo não estiver presente o ataque não se aplica e você volta ao handshake 4-way com deauth.

## Prática - cracking offline

Com o material em mãos, o cracking é offline. A própria suíte aircrack-ng quebra o handshake 4-way com um dicionário, apontando para o arquivo de captura:

```bash
# Testa cada senha do dicionario contra o handshake capturado
aircrack-ng -w dicionario.txt -b AA:BB:CC:DD:EE:FF captura-01.cap
```

Para desempenho real, principalmente aproveitando GPU, o hashcat é o padrão, e aqui a escolha do modo é crítica. O modo 22000, chamado WPA-PBKDF2-PMKID+EAPOL, é o formato unificado atual, ele aceita tanto o PMKID quanto o handshake EAPOL convertidos pelo hcxpcapngtool, e substitui os antigos modos 2500 e 16800:

```bash
# Ataque de dicionario no formato unificado WPA
hashcat -m 22000 hash.hc22000 dicionario.txt

# Ataque por mascara, por exemplo 8 digitos numericos
hashcat -m 22000 hash.hc22000 -a 3 ?d?d?d?d?d?d?d?d
```

O `-a 3` ativa o ataque por máscara, útil quando você conhece o formato provável da senha, como senhas de fábrica que seguem um padrão. O sucesso depende inteiramente da qualidade do dicionário ou da máscara, uma senha longa e aleatória simplesmente não cai nesse tipo de ataque em tempo razoável.

## Dicas, erros comuns e mitigação

- Erro comum, a placa não entra em modo monitor ou não injeta, verifique o chipset antes, nem toda placa serve
- Erro comum, capturar no canal errado, trave o airodump-ng no canal exato da rede alvo com `-c`
- Erro comum, usar o modo antigo 2500 no hashcat atual, o formato unificado agora é o 22000 gerado pelo hcxpcapngtool
- Erro comum, abusar do deauth em broadcast, você derruba a rede toda sem necessidade, prefira o deauth direcionado ao cliente
- O cracking é só tão bom quanto o dicionário, invista em listas de qualidade e em máscaras baseadas em padrões conhecidos

Do lado da defesa, a mitigação central contra WPA2-PSK é uma senha longa, aleatória e única, que inviabiliza o ataque offline por tamanho do espaço de busca. Desligue o WPS, que tem fraquezas próprias de PIN. O avanço estrutural é o WPA3, que substitui o handshake baseado em PSK pelo SAE, também chamado Dragonfly, um protocolo com autenticação simultânea de iguais que oferece forward secrecy e, crucialmente, resistência a ataques de dicionário offline, mesmo capturando a troca o atacante não consegue testar senhas sem interagir com a rede a cada tentativa, o que torna a força bruta remota inviável. Onde possível, migre para WPA3 ou ao menos para o modo de transição WPA2/WPA3.

## Resumo

Você viu que atacar WPA2-PSK significa capturar o handshake 4-way e quebrar a senha offline, que o modo monitor é pré-requisito e o airodump-ng faz a captura travada em BSSID e canal, e que o aireplay-ng força a reconexão com deauth para acelerar a captura. Conheceu o ataque PMKID, que dispensa clientes conectados, e o cracking com aircrack-ng e com hashcat no modo 22000 unificado, por dicionário ou máscara. Por fim, revisou as defesas, senha forte, WPS desligado e a migração para WPA3 com SAE, que elimina o ataque de dicionário offline.

### Mini-tarefa

Na sua própria rede de laboratório, com autorização, faça o seguinte:

1. Coloque a placa em modo monitor e confirme a criação da interface de monitoramento
2. Varra o ambiente, identifique o BSSID e o canal da sua rede de teste
3. Trave o airodump-ng na rede e capture o handshake 4-way, usando um deauth direcionado para acelerar
4. Converta a captura e rode um ataque de dicionário no hashcat com o modo 22000 contra uma senha que você mesmo definiu
5. Troque a senha de teste por uma longa e aleatória e observe o ataque falhar em tempo razoável

## Referências

- [aircrack-ng Documentation](https://www.aircrack-ng.org/documentation.html)
- [hashcat Wiki - Modos de ataque e exemplos de hash](https://hashcat.net/wiki/)
- [hashcat - Cracking WPA PMKID](https://hashcat.net/forum/thread-7717.html)
- [IEEE 802.11 - Wireless LAN MAC and PHY Specifications](https://standards.ieee.org/ieee/802.11/7028/)
