## Introdução

Log é o rastro que um sistema deixa enquanto funciona, cada login, cada processo criado, cada requisição HTTP e cada erro vira uma linha gravada em algum lugar. Para quem faz pentest ou atua no blue team, saber ler esses rastros é o que transforma suspeita em evidência, porque o log mostra o que de fato aconteceu, em que ordem e a partir de qual origem. Um atacante experiente tenta apagar ou poluir logs justamente porque eles contam a história, e quem investiga precisa reconstruir essa história a partir de fontes espalhadas no Linux, no Windows e nos servidores web.

Nesta aula você vai conhecer os principais locais de log em cada plataforma, vai aprender quais eventos importam numa investigação e vai praticar triagem e correlação com ferramentas simples de linha de comando como grep, awk e jq, que já resolvem a maior parte do trabalho inicial.

Objetivos de aprendizado:

- Localizar e ler logs no Linux com journald, syslog e os arquivos de /var/log
- Interpretar eventos de segurança do Windows Event Log por ID, incluindo logon, falha de logon e criação de processo
- Analisar logs de servidor web a partir de access.log e error.log
- Correlacionar eventos entre fontes diferentes para montar uma linha do tempo
- Aplicar grep, awk e jq para triagem rápida de grandes volumes de log

## Logs no Linux

No Linux moderno a maior parte das distribuições usa o systemd, e nele o log central fica a cargo do journald, um coletor binário que você consulta com o comando journalctl. O journal guarda mensagens do kernel, dos serviços e do próprio sistema de forma estruturada, com campos como horário, unidade de serviço e prioridade. Em paralelo, muitas distribuições ainda mantêm o syslog clássico, que escreve arquivos de texto puro em /var/log, então vale conhecer os dois caminhos.

Os arquivos mais importantes em /var/log variam por distribuição, mas alguns são recorrentes. O auth.log, em sistemas Debian e Ubuntu, registra autenticação e uso do sudo, enquanto em Red Hat e derivados o equivalente é o secure. O syslog ou messages guarda mensagens gerais do sistema, e cada serviço costuma ter seu próprio diretório, como os logs do servidor web ou do banco de dados.

```bash
# Ver logs de um serviço específico pelo journald
journalctl -u ssh --since "today"

# Seguir o log em tempo real, parecido com tail -f
journalctl -f

# Filtrar por prioridade de erro
journalctl -p err -b

# Ler autenticação em texto puro no Debian/Ubuntu
grep "Failed password" /var/log/auth.log
```

Repare que o journalctl aceita filtros por unidade com -u, por janela de tempo com --since e --until, e por prioridade com -p, isso evita que você leia milhares de linhas sem necessidade. Em uma investigação de acesso suspeito por SSH, a combinação de tentativas de senha falhas seguidas de um login bem-sucedido no auth.log é um padrão clássico de força bruta que deu certo.

## Windows Event Log

No Windows os logs ficam no Event Log, organizados em canais como Security, System e Application, e você os consulta pelo Visualizador de Eventos ou por linha de comando com wevtutil e com PowerShell através do Get-WinEvent. Cada evento tem um ID numérico, e conhecer os IDs certos é o que torna a análise eficiente, porque você filtra direto pelo que interessa.

Para investigação de segurança, alguns IDs do canal Security são fundamentais e estão documentados pela própria Microsoft:

| Event ID | Significado |
| --- | --- |
| 4624 | Logon bem-sucedido |
| 4625 | Falha de logon |
| 4634 | Logoff |
| 4672 | Logon com privilégios especiais atribuídos |
| 4688 | Criação de novo processo |
| 4720 | Conta de usuário criada |

O evento 4624 traz um campo importante chamado Logon Type, que diz como o acesso ocorreu, por exemplo o tipo 2 indica logon interativo no console, o tipo 3 indica acesso pela rede e o tipo 10 indica sessão remota por RDP. Numa triagem, uma rajada de eventos 4625 do mesmo IP de origem seguida de um 4624 bem-sucedido sugere força bruta que funcionou, o mesmo raciocínio que você faz no auth.log do Linux. Já o evento 4688, quando a auditoria de linha de comando está habilitada, mostra qual processo foi criado e por qual processo pai, o que ajuda a reconstruir uma cadeia de execução suspeita.

```text
# PowerShell - últimas falhas de logon do canal Security
Get-WinEvent -FilterHashtable @{LogName='Security'; Id=4625} -MaxEvents 20

# Processos criados, útil para rastrear execução
Get-WinEvent -FilterHashtable @{LogName='Security'; Id=4688} -MaxEvents 20
```

## Logs de servidor web

Servidores web como Apache e Nginx gravam dois arquivos principais, o access.log com cada requisição recebida e o error.log com falhas e avisos. O access.log costuma seguir o formato Combined, em que cada linha traz o IP do cliente, o horário, a linha de requisição com método e caminho, o código de status HTTP, o tamanho da resposta e os cabeçalhos Referer e User-Agent.

```text
203.0.113.5 - - [24/Dec/2026:10:15:32 +0000] "GET /admin HTTP/1.1" 403 512 "-" "curl/8.0"
203.0.113.5 - - [24/Dec/2026:10:15:33 +0000] "GET /../../etc/passwd HTTP/1.1" 400 182 "-" "curl/8.0"
```

Esses dois exemplos já mostram sinais de reconhecimento e de tentativa de path traversal, repare no caminho com sequência de diretórios para subir níveis. Conforme o OWASP Logging Cheat Sheet, logs de aplicação devem registrar eventos de autenticação, falhas de autorização e entradas inválidas, e é por isso que status como 401, 403, 404 em sequência e 500 merecem atenção numa triagem. Uma varredura de diretórios, por exemplo, produz uma rajada de 404 vindos do mesmo IP num intervalo curto, com User-Agent de ferramenta.

## Seção prática - triagem com grep, awk e jq

A linha de comando resolve a maior parte da triagem inicial sem nenhuma ferramenta especial. O grep encontra padrões, o awk recorta campos e conta, e o jq processa logs em formato JSON, cada vez mais comuns em aplicações modernas.

```bash
# Contar quantas falhas de logon por IP no auth.log
grep "Failed password" /var/log/auth.log | awk '{print $(NF-3)}' | sort | uniq -c | sort -rn

# Top 10 IPs com mais requisições no access.log
awk '{print $1}' access.log | sort | uniq -c | sort -rn | head

# Apenas requisições com status 404
awk '$9 == 404 {print $1, $7}' access.log

# Log JSON - extrair campos de interesse com jq
jq 'select(.status >= 400) | {ip: .remote_addr, path: .request, status: .status}' app.log
```

A correlação é o passo que amarra tudo, você pega um indicador de uma fonte e procura o mesmo indicador nas outras. Suponha que o access.log aponte um IP suspeito, você então busca esse mesmo IP no auth.log para ver se houve tentativa de SSH, e no Windows Event Log procura eventos 4625 e 4624 na mesma janela de tempo. A chave da correlação é o tempo, por isso sempre normalize os horários para o mesmo fuso, de preferência UTC, antes de comparar eventos de máquinas diferentes.

## Exemplo passo a passo

Imagine que você recebeu o alerta de um possível acesso indevido num servidor Linux que também hospeda um site.

1. Comece pelo access.log do site, rode a contagem de top IPs com awk e identifique um IP que fez centenas de requisições com muitos 404, sinal de varredura
2. Leve esse IP para o auth.log e rode grep procurando Failed password desse endereço, confirme se houve força bruta por SSH
3. Procure no mesmo auth.log por Accepted password ou Accepted publickey vindo do IP, isso indica se a força bruta teve sucesso
4. Se houve login, use journalctl --since com a janela de tempo do acesso para ver quais serviços e comandos de sudo foram executados logo depois
5. Monte uma linha do tempo em UTC com cada evento na ordem, do primeiro 404 ao último comando, essa linha do tempo é o seu relatório

## Dicas e erros comuns

- Normalize sempre os horários para UTC antes de correlacionar fontes, fusos diferentes quebram a linha do tempo
- Não confie num único log, um atacante pode limpar o auth.log mas esquecer do access.log ou do journal
- No Windows, lembre que o 4688 só traz a linha de comando completa se a auditoria de criação de processo estiver habilitada, do contrário o campo vem vazio
- Erro comum, filtrar pelo texto errado, no Debian é auth.log e no Red Hat é secure, verifique a distribuição antes
- Erro comum, ler o log inteiro na mão, grandes volumes exigem grep e awk para reduzir antes de olhar linha a linha
- Preserve os logs originais antes de analisar, trabalhe sobre cópias para não alterar a evidência, princípio reforçado pelo NIST SP 800-86

## Resumo

Você viu onde os logs moram em cada plataforma, journald e /var/log no Linux, Event Log por ID no Windows e access.log com error.log nos servidores web. Aprendeu quais eventos importam, das falhas de senha aos IDs 4624, 4625 e 4688, e como o campo Logon Type detalha o tipo de acesso. Por fim, praticou triagem com grep, awk e jq, e entendeu que a correlação por tempo entre fontes diferentes é o que reconstrói a história de um incidente.

### Mini-tarefa

Usando logs do seu próprio ambiente, um servidor de teste ou uma VM que você controle, faça o seguinte:

1. Conte as tentativas de logon falhas por IP de origem e identifique o IP mais insistente
2. Verifique se esse IP obteve algum acesso bem-sucedido depois das falhas
3. No log do servidor web, liste os 10 IPs com mais requisições e marque os que tiverem muitos 404
4. Monte uma pequena linha do tempo em UTC com os eventos de um único IP, da primeira à última atividade

## Referências

- [Microsoft - 4624 An account was successfully logged on](https://learn.microsoft.com/windows/security/threat-protection/auditing/event-4624)
- [Microsoft - 4625 An account failed to log on](https://learn.microsoft.com/windows/security/threat-protection/auditing/event-4625)
- [Microsoft - 4688 A new process has been created](https://learn.microsoft.com/windows/security/threat-protection/auditing/event-4688)
- [OWASP Logging Cheat Sheet](https://cheatsheetseries.owasp.org/cheatsheets/Logging_Cheat_Sheet.html)
- [MITRE ATT&CK - Indicator Removal: Clear Windows Event Logs (T1070.001)](https://attack.mitre.org/techniques/T1070/001/)
- [NIST SP 800-86 - Guide to Integrating Forensic Techniques into Incident Response](https://csrc.nist.gov/pubs/sp/800/86/final)
