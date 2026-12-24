## Introdução

O DNS é a agenda de contatos da internet, ele traduz nomes legíveis como exemplo.com no endereço IP que a máquina precisa para conectar. Quase toda ação on-line começa com uma consulta DNS, e é justamente por ser o primeiro passo que ele vira alvo, se o atacante consegue mentir sobre qual IP corresponde a um nome, ele redireciona a vítima para onde quiser, um servidor falso, uma página de phishing ou um proxy que intercepta tudo. Como o DNS original, descrito nas RFC 1034 e RFC 1035, foi desenhado sem autenticação das respostas, mentir é tecnicamente possível, e várias famílias de ataque exploram exatamente isso.

Nesta aula você vai entender como uma resolução DNS acontece, o que é cache poisoning, como funciona o spoofing de respostas, a diferença para o hijacking, o conceito por trás do ataque de Kaminsky e como o DNSSEC ataca a raiz do problema. O contexto é sempre laboratório próprio ou rede autorizada por escrito.

Objetivos de aprendizado:

- Descrever o fluxo de uma resolução DNS recursiva e seus componentes
- Explicar cache poisoning e spoofing de respostas e por que são possíveis
- Diferenciar poisoning, spoofing e hijacking de DNS
- Entender em alto nível o ataque de Kaminsky e por que foi tão grave
- Reconhecer como o DNSSEC mitiga a falsificação de respostas

## Como o DNS funciona

Quando você digita um nome, o sistema operacional pergunta a um resolvedor recursivo, normalmente o do provedor ou um público, que faz o trabalho pesado. Se a resposta não estiver em cache, o resolvedor consulta a hierarquia de servidores autoritativos, começa nos servidores raiz, que apontam para os servidores do domínio de topo como .com, que apontam para os servidores autoritativos do domínio exemplo.com, que finalmente respondem o IP. O resolvedor guarda a resposta em cache por um tempo definido pelo campo TTL de cada registro, assim consultas seguintes pelo mesmo nome são respondidas na hora.

O transporte padrão é UDP na porta 53, descrito na RFC 1035, e é aí que mora grande parte da fragilidade. O UDP não tem conexão nem handshake, então o resolvedor manda uma pergunta e aceita a primeira resposta que chegar casando com alguns campos, o principal deles é um identificador de 16 bits chamado transaction ID, mais a porta de origem. Se um atacante forjar um pacote de resposta com o transaction ID certo, a porta certa e o nome certo, e ele chegar antes da resposta legítima, o resolvedor acredita, não há assinatura que prove quem realmente respondeu.

## Cache poisoning e spoofing de respostas

O DNS spoofing é o ato de enviar uma resposta DNS falsa para enganar quem perguntou. Quando o atacante está na mesma rede da vítima, por exemplo depois de um ARP spoofing, ele vê a consulta passar e responde na frente do servidor legítimo com um IP malicioso, isso é simples porque ele conhece o transaction ID observado no pacote.

O cache poisoning é a versão mais perigosa, em vez de enganar uma única consulta, o atacante injeta um registro falso no cache do resolvedor recursivo, e a partir daí toda vítima que usa aquele resolvedor recebe o IP falso até o TTL expirar. Um só ataque bem-sucedido contamina muitos usuários. A dificuldade é que o atacante remoto, fora da rede, não vê o transaction ID, então precisa adivinhá-lo entre as 65536 possibilidades, e precisa acertar enquanto a consulta ainda está aberta, antes da resposta real chegar.

```text
Fluxo do poisoning remoto:
1  Atacante provoca o resolvedor a consultar um nome
2  Resolvedor manda a pergunta ao autoritativo com um transaction ID
3  Atacante dispara respostas forjadas tentando adivinhar o ID
4  Se uma casar antes da resposta real, entra no cache
```

O hijacking de DNS é diferente dos dois, ele não falsifica pacotes em trânsito, mas sequestra o próprio processo de resolução, trocando o servidor DNS configurado na vítima ou no roteador, alterando registros diretamente no provedor de domínio por credenciais roubadas, ou interceptando no nível do host via arquivo hosts ou malware. O efeito é parecido, a vítima vai para o IP errado, mas o vetor é configuração comprometida e não corrida de pacotes.

## O ataque de Kaminsky

Até 2008 acreditava-se que o poisoning remoto era difícil porque, se o atacante errasse o transaction ID, o resolvedor cacheava a resposta legítima e o TTL bloqueava novas tentativas por horas. Dan Kaminsky mostrou que essa proteção era ilusória. A sacada foi não atacar o nome em si, mas provocar consultas a subdomínios inexistentes, como aaaa.exemplo.com, bbbb.exemplo.com, e assim por diante, cada falha não entrava em cache travado porque o nome era diferente a cada vez, dando ao atacante tentativas praticamente ilimitadas.

Além disso, nas respostas forjadas o atacante incluía um registro de delegação apontando o servidor autoritativo do domínio inteiro para um IP controlado, assim, ao acertar uma única vez, ele envenenava não um nome isolado, mas toda a autoridade do domínio. A combinação de tentativas infinitas com o envenenamento da delegação transformou um ataque teórico em algo viável em segundos.

A correção emergencial foi a randomização da porta de origem. Antes, muitos resolvedores usavam sempre a mesma porta, então o atacante só precisava adivinhar os 16 bits do transaction ID, com a porta de origem também aleatória o espaço de adivinhação cresce para cerca de 32 bits, tornando a corrida muito mais difícil. Essa mitigação, padronizada na RFC 5452, foi adotada às pressas por todos os grandes resolvedores, mas é um remendo estatístico, não uma solução de autenticação.

## Seção prática - observando o DNS

Você estuda o comportamento do DNS com ferramentas de consulta padrão, úteis para entender o que um atacante vê e manipula. O `dig` é o mais informativo:

```bash
# Consulta direta, mostra resposta, TTL e servidor que respondeu
dig exemplo.com A

# Pergunta a um resolvedor especifico
dig @8.8.8.8 exemplo.com A

# Segue a resolucao desde a raiz, util para ver a hierarquia
dig +trace exemplo.com
```

No laboratório, uma captura no Wireshark com o filtro `dns` mostra a pergunta e a resposta, e você consegue ver o transaction ID no campo `dns.id`, o mesmo valor que o atacante precisa casar. Para verificar DNSSEC em um domínio que o adota, o dig mostra os registros de assinatura:

```bash
# Pede os dados DNSSEC e mostra a validacao
dig exemplo.com A +dnssec
```

Quando a resposta vem validada, o dig marca a flag `ad` de authenticated data, indicando que o resolvedor verificou a cadeia de assinaturas.

## Mitigação com DNSSEC

O DNSSEC, definido na RFC 4033 e nas RFC 4034 e RFC 4035, ataca a causa raiz, a falta de autenticação. Ele adiciona assinaturas criptográficas aos registros DNS, cada zona assina seus dados com uma chave privada, e o resolvedor valida a assinatura com a chave pública correspondente, formando uma cadeia de confiança que sobe até a raiz. Se um atacante forjar uma resposta, a assinatura não bate e o resolvedor validador descarta o pacote, não importa se ele acertou o transaction ID e a porta.

É importante entender o limite do DNSSEC, ele garante integridade e autenticidade da resposta, provando que ela veio da zona legítima e não foi alterada, mas não cifra o conteúdo, a consulta e a resposta continuam visíveis para quem observa a rede. Para confidencialidade existem outros mecanismos, DNS over TLS e DNS over HTTPS, que cifram o transporte entre o cliente e o resolvedor, resolvendo um problema diferente, o da bisbilhotagem, e não o da falsificação de origem.

## Dicas, erros comuns e mitigação

- Erro comum, achar que DNS over HTTPS protege contra poisoning, ele cifra o caminho até o resolvedor mas não autentica a resposta da zona, quem faz isso é o DNSSEC
- Erro comum, confundir hijacking com spoofing, o hijacking muda a configuração, o spoofing forja pacotes em trânsito
- Randomização de porta e transaction ID é defesa estatística, dificulta mas não elimina, por isso o DNSSEC é a defesa estrutural
- Do lado defensivo, use resolvedores que validam DNSSEC, mantenha o software de DNS atualizado e monitore respostas inesperadas ou TTLs anormais no cache

## Resumo

Você viu que o DNS resolve nomes consultando uma hierarquia e cacheando respostas por TTL, que o transporte UDP na porta 53 aceita a primeira resposta que case transaction ID, porta e nome, e que isso abre espaço para spoofing e cache poisoning. Entendeu que o hijacking age na configuração e não no trânsito, conheceu a lógica do ataque de Kaminsky com subdomínios inexistentes e envenenamento de delegação, e viu que a randomização de porta foi o remendo enquanto o DNSSEC, com assinaturas e cadeia de confiança, é a mitigação estrutural contra falsificação.

### Mini-tarefa

Em um ambiente próprio ou com um resolvedor público autorizado, faça o seguinte:

1. Use `dig +trace exemplo.com` e descreva por quantos níveis a resolução passou
2. Capture a consulta no Wireshark com o filtro `dns` e localize o campo `dns.id`
3. Consulte um domínio que adota DNSSEC com `+dnssec` e verifique se a flag `ad` aparece
4. Explique com suas palavras por que acertar só o transaction ID não basta contra um resolvedor que valida DNSSEC

## Referências

- [RFC 1034 - Domain Names, Concepts and Facilities](https://www.rfc-editor.org/rfc/rfc1034)
- [RFC 1035 - Domain Names, Implementation and Specification](https://www.rfc-editor.org/rfc/rfc1035)
- [RFC 4033 - DNS Security Introduction and Requirements](https://www.rfc-editor.org/rfc/rfc4033)
- [RFC 5452 - Measures for Making DNS More Resilient against Forged Answers](https://www.rfc-editor.org/rfc/rfc5452)
