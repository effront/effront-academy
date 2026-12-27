# Falhas de Lógica de Negócio

## Introdução

A maior parte das aulas de segurança web foca em injeção, em travessia de diretórios ou em cabeçalhos mal configurados, ou seja, em falhas onde existe um "payload" visível, um caractere a mais, uma aspa fora do lugar, algo que um scanner consegue reconhecer, só que uma classe inteira de vulnerabilidades escapa completamente desse modelo, as falhas de lógica de negócio.

Uma falha de lógica de negócio acontece quando a aplicação faz exatamente aquilo que o código mandou fazer, cada requisição é sintaticamente válida, cada campo está dentro do formato esperado, nenhum filtro foi quebrado, mas o fluxo do negócio permite um abuso que a pessoa que escreveu o código simplesmente não previu, o sistema não foi enganado no sentido técnico, ele foi usado de um jeito legítimo para um fim ilegítimo.

Esse é um dos motivos pelos quais essa classe aparece com tanta frequência em programas de bug bounty, são falhas que dependem de entender o propósito da aplicação, e não apenas a sua sintaxe, por isso costumam sobreviver a rodadas de pentest automatizado e chegam intactas à produção.

## Por que scanners quase nunca acham

Ferramentas de SAST analisam o código em busca de padrões perigosos, ferramentas de DAST disparam payloads contra a aplicação e observam a resposta, ambas partem do pressuposto de que existe uma entrada maliciosa a ser detectada.

Na lógica de negócio não há nada de malicioso na requisição em si:

- A quantidade `-3` é um número inteiro válido, o campo esperava um inteiro.
- A URL de confirmação de pedido existe de verdade e responde `200`.
- Duas requisições idênticas disparadas ao mesmo tempo são, cada uma, perfeitamente legítimas.

O abuso só existe no contexto do negócio, e esse contexto o scanner não conhece, ele não sabe que um saque não pode acontecer duas vezes, nem que o preço jamais deveria vir do cliente, por isso o OWASP Web Security Testing Guide trata o teste de lógica de negócio como uma atividade predominantemente manual, guiada por quem entende o domínio da aplicação.

## Classes comuns

### 1. Burlar etapas de um fluxo

Fluxos de compra, de cadastro ou de aprovação costumam ser desenhados como uma sequência de etapas, carrinho, pagamento, confirmação, e o desenvolvedor assume que o usuário sempre passa por elas em ordem, só que o navegador é apenas um cliente, nada impede que alguém pule direto para a última etapa.

```http
POST /checkout/confirmar HTTP/1.1
Host: loja.exemplo
Content-Type: application/x-www-form-urlencoded

pedido_id=48210
```

Se o endpoint de confirmação apenas marca o pedido como pago sem verificar no servidor que a etapa de pagamento realmente ocorreu, o atacante recebe o produto sem nunca pagar, a suposição implícita "quem chega aqui já pagou" foi quebrada. Esse padrão está descrito no CWE-841, imposição inadequada de fluxo comportamental.

### 2. Manipulação de valores numéricos

Qualquer valor numérico que o servidor aceite do cliente sem revalidar é um candidato a abuso, os casos clássicos são:

- Quantidade negativa, o carrinho multiplica preço por quantidade e um valor negativo vira um crédito a favor do comprador.
- Preço vindo do cliente, o formulário envia o preço do item e o servidor confia nele, bastando trocar `preco=199.90` por `preco=1.00`.
- Cupom aplicado várias vezes, o desconto deveria ser único mas o endpoint aceita o mesmo código repetidamente, acumulando até zerar o total.

```http
POST /carrinho/adicionar HTTP/1.1
Host: loja.exemplo
Content-Type: application/json

{"produto_id": 771, "quantidade": -5, "preco": 1.00}
```

A aplicação aceita porque, do ponto de vista do tipo de dado, está tudo correto, a falha é a ausência da invariante de negócio "quantidade e preço são sempre positivos e o preço é autoritativo no servidor".

### 3. Condições de corrida

Muitas regras de negócio são do tipo "só pode acontecer uma vez", resgatar um saldo, usar um voucher, sacar um valor, o código normalmente verifica a condição, executa a ação e depois atualiza o estado, só que entre a verificação e a atualização existe uma janela de tempo.

Se várias requisições chegam em paralelo dentro dessa janela, todas passam na verificação antes que qualquer uma atualize o estado, e a ação acontece múltiplas vezes, isso é uma condição de corrida, em inglês race condition.

```bash
# dispara 20 resgates do mesmo saldo simultaneamente
seq 20 | xargs -P 20 -I{} \
  curl -s -X POST https://banco.exemplo/saldo/resgatar \
    -H "Cookie: session=..." \
    --data '{"valor": 100}'
```

Se o saldo era de 100 e vários resgates são confirmados, o atacante retira muito mais do que possuía, a suposição quebrada aqui é a de unicidade, o desenvolvedor imaginou uma execução por vez.

### 4. Autorização quebrada em ação de negócio

Aqui a autenticação funciona, o usuário está logado como ele mesmo, mas o servidor não confirma que o objeto sobre o qual ele age realmente lhe pertence, ou que ele tem o papel necessário para aquela transição de estado.

```http
POST /pedidos/90312/status HTTP/1.1
Host: app.exemplo
Content-Type: application/json

{"status": "reembolsado"}
```

Dois abusos típicos, trocar o status de um pedido que não é seu, e aprovar o próprio reembolso quando essa aprovação deveria caber a outro papel, a suposição quebrada é a de propriedade e a de separação de responsabilidades, o fluxo de aprovação assumiu que ninguém aprovaria a própria solicitação.

### 5. Abuso de fluxos de recuperação

Fluxos de reset de senha, de verificação de e-mail e de autenticação em duas etapas carregam muita lógica implícita, e costumam ter proteções mais fracas que o login principal, exemplos de abuso:

- Token de reset previsível ou reutilizável, permitindo tomar conta de outra pessoa.
- Verificação de e-mail que pode ser pulada, dando acesso a recursos restritos a contas confirmadas.
- Limite de tentativas ausente ou mal aplicado, permitindo força bruta de um código de 4 ou 6 dígitos.

A combinação "código curto" mais "sem limite de tentativas" transforma um fator que parecia seguro em algo trivial de adivinhar.

```http
POST /conta/verificar-codigo HTTP/1.1
Host: app.exemplo
Content-Type: application/json

{"codigo": "0000"}
```

Se o servidor responde da mesma forma para cada tentativa e não bloqueia após algumas falhas, um atacante percorre os 10000 valores possíveis de um código de 4 dígitos em minutos, a proteção precisa estar no servidor, contando tentativas por conta e não apenas por sessão ou por endereço de rede.

## Metodologia para encontrar

Encontrar falhas de lógica exige pensar como quem desenhou o sistema, e depois desobedecer todas as suposições desse desenho, um roteiro prático:

1. Mapeie o fluxo esperado do negócio, desenhe as etapas, os papéis envolvidos e o estado em cada ponto, use a própria aplicação como usuário legítimo primeiro.
2. Liste as suposições implícitas em cada etapa, ordem (as etapas acontecem em sequência), unicidade (esta ação só ocorre uma vez), propriedade (este objeto é meu), sinal e faixa dos números (sempre positivos, dentro de um limite).
3. Execute o fluxo fora de ordem, pule etapas, repita etapas, volte para uma etapa anterior após concluir a seguinte.
4. Teste valores de fronteira, zero, negativos, valores enormes, campos vazios, e principalmente valores que o formulário normalmente não deixa você enviar.
5. Use o proxy para repetir e alterar requisições, capture uma requisição legítima, modifique os campos sensíveis (preço, quantidade, identificador, status) e reenvie, é aqui que o proxy da plataforma mostra seu valor.
6. Dispare requisições concorrentes contra ações do tipo "uma vez só", ferramentas que permitem enviar várias requisições em paralelo revelam condições de corrida que um teste sequencial nunca mostraria.

O ponto central do OWASP WSTG sobre esse tema é que o testador precisa conhecer a regra de negócio, sem esse conhecimento não há como saber que um comportamento é um abuso.

Uma forma prática de organizar essa caça é montar uma tabela mental para cada ação relevante:

- Qual estado a ação pressupõe que já aconteceu antes dela?
- O que acontece se eu executar a ação duas vezes, ou cem vezes seguidas?
- Quais campos dessa requisição deveriam ser decididos pelo servidor, e não pelo cliente?
- Quem é o dono do objeto envolvido, e quem deveria ter permissão de mudar o seu estado?

Cada resposta que soa como "isso nunca deveria acontecer" é um teste a ser feito, porque "nunca deveria" é exatamente o tipo de suposição que o código costuma deixar sem guarda.

## Como se defende

A defesa contra falhas de lógica é, antes de tudo, uma questão de projeto, o OWASP Top 10 2021 colocou esse tema em destaque na categoria A04 Insecure Design justamente para deixar claro que não se corrige o problema apenas com um filtro de entrada, as medidas práticas:

- Valide as invariantes do negócio no servidor, nunca confie em ordem, preço, quantidade ou status que vieram do cliente, o servidor deve recalcular o preço a partir do seu próprio catálogo e recusar quantidades fora da faixa permitida.
- Torne operações sensíveis idempotentes, uma confirmação de pedido ou um resgate de saldo que seja aplicado mais de uma vez deve produzir o mesmo resultado de uma única aplicação.
- Use locks e transações para fechar a janela das condições de corrida, bloqueio otimista ou pessimista no banco, ou travas atômicas, garantem que a verificação e a atualização aconteçam como uma operação única.
- Reavalie a autorização em cada ação sensível, não basta checar o login na entrada, cada transição de estado precisa confirmar propriedade e papel, e fluxos de aprovação devem impedir que o solicitante aprove a si mesmo.
- Limite e monitore fluxos sensíveis, aplique limite de tentativas em reset de senha e verificação de código, e registre e alerte sobre padrões anômalos, como centenas de resgates em poucos segundos.

## Relação com IDOR e controle de acesso

Há uma sobreposição grande entre falhas de lógica e falhas de controle de acesso, e vale separar os dois focos, a quebra de autorização sobre objetos, o clássico IDOR, e a sessão do usuário são tratadas em profundidade na aula de autenticação e sessão, ali o problema é "consigo acessar um recurso que não é meu".

Aqui o foco é a lógica do fluxo, mesmo quando o controle de acesso está correto, o encadeamento das etapas, o sinal dos números, a unicidade das ações e a ordem das operações podem permitir abusos, na prática as duas classes se combinam, um IDOR em uma ação de negócio, como aprovar o reembolso de outra pessoa, é ao mesmo tempo uma falha de acesso e uma falha de lógica, e é exatamente nessa interseção que moram muitos dos achados de maior impacto.

## Verificação

1. Por que ferramentas de SAST e DAST raramente detectam falhas de lógica de negócio?
2. Explique com suas palavras como uma quantidade negativa em um carrinho pode se transformar em crédito para o atacante.
3. O que é a "janela" de uma condição de corrida, e qual medida de defesa a fecha?
4. Ao mapear um fluxo, quais quatro suposições implícitas você sempre deve questionar?
5. Qual a diferença de foco entre esta aula e a aula de autenticação e sessão quando o assunto é autorização?

## Referências

- [OWASP Web Security Testing Guide - Business Logic Testing](https://owasp.org/www-project-web-security-testing-guide/latest/4-Web_Application_Security_Testing/10-Business_Logic_Testing/README)
- [CWE-840 - Business Logic Errors](https://cwe.mitre.org/data/definitions/840.html)
- [CWE-841 - Improper Enforcement of Behavioral Workflow](https://cwe.mitre.org/data/definitions/841.html)
- [OWASP Top 10 2021 - A04 Insecure Design](https://owasp.org/Top10/A04_2021-Insecure_Design/)
