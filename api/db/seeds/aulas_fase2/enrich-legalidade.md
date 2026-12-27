## Aprofundamento: ética e legalidade no Brasil (art. 154-A e LGPD)

### Objetivos de aprendizado

Ao final desta aula, você vai conseguir:

- explicar por que a autorização por escrito é o requisito que separa um teste de um crime,
- descrever o que o art. 154-A do Código Penal criminaliza e quais penas prevê,
- identificar as obrigações que a LGPD impõe a quem manuseia dado pessoal durante um teste,
- definir escopo e limites de uma contratação, e reconhecer os riscos de sair dele,
- preencher um modelo de autorização e escopo antes de tocar em qualquer alvo.

### Introdução

Pentest é uma atividade que, feita sem permissão, é indistinguível de um ataque real, as ferramentas são as mesmas, as técnicas são as mesmas, o que muda é o contrato, por isso a primeira competência técnica de um pentester não é usar o Nmap, é saber provar que está autorizado a usá-lo, sem esse documento você não tem um trabalho, você tem uma confissão, esta aula trata do arcabouço legal brasileiro que define essa fronteira e de como se manter do lado certo dela.

### Por que a autorização escrita é obrigatória

A autorização não é burocracia, é a base legal que transforma uma invasão em um serviço, ela responde a três perguntas que, em um eventual processo, decidem se você cometeu crime, quem autorizou, o que exatamente foi autorizado, e por quanto tempo, uma permissão verbal não responde nenhuma delas de forma verificável, se o gestor que aprovou sair da empresa, ou simplesmente mudar de ideia, a sua palavra contra a dele não é defesa.

A assinatura precisa vir de quem tem poder para dar, o dono do sistema ou alguém com delegação formal para autorizar testes, um desenvolvedor que lhe deu acesso não é a mesma coisa que o responsável legal da empresa, autorização de quem não podia autorizar não protege ninguém, por isso o hábito profissional é exigir o papel assinado mesmo quando o alvo é seu próprio laboratório, o reflexo de nunca tocar em um sistema sem documento é o que mantém você seguro quando o alvo não é seu.

### O que diz o art. 154-A

O art. 154-A foi inserido no Código Penal pela Lei 12.737/2012, conhecida como Lei Carolina Dieckmann, e teve as penas ampliadas pela Lei 14.155/2021, o núcleo do tipo penal é invadir dispositivo informático alheio, conectado ou não a rede, com o fim de obter, adulterar ou destruir dados sem autorização expressa ou tácita, ou de instalar vulnerabilidades para obter vantagem ilícita, a pena hoje é de reclusão de um a quatro anos e multa.

Dois pontos merecem atenção do pentester, primeiro, a mesma pena recai sobre quem produz, oferece, distribui, vende ou difunde programa de computador com a intenção de permitir essa invasão, ou seja, escrever e distribuir ferramenta ofensiva sem contexto legítimo também é alcançado pela lei, segundo, há formas qualificadas com pena maior, de reclusão de dois a cinco anos, quando da invasão resulta obtenção de comunicações privadas, segredos comerciais ou industriais, informações sigilosas, ou o controle remoto não autorizado do dispositivo, e há causas de aumento quando há prejuízo econômico ou divulgação dos dados obtidos.

O detalhe que salva o profissional é a expressão sem autorização, o crime existe justamente quando falta permissão do titular do dispositivo, a autorização expressa, aquele documento assinado, é o que retira a sua conduta do alcance do tipo penal, não é uma formalidade decorativa, é o elemento que descaracteriza o crime.

### O que a LGPD impõe a quem manuseia dado pessoal

A Lei 13.709/2018, a LGPD, regula o tratamento de dado pessoal, e durante um teste você quase sempre vai esbarrar em algum, um dump de banco, logs com e-mails, um token de usuário real, tudo isso é dado pessoal, e manuseá-lo sem cuidado cria exposição sua e do cliente, independente de haver autorização para o pentest em si.

Alguns deveres práticos derivam diretamente da lei, a minimização, trate apenas o dado estritamente necessário para demonstrar a falha, nunca baixe a tabela inteira de clientes quando um único registro já prova o acesso indevido, a finalidade, o dado só pode ser usado para o objetivo do teste, nunca para outra coisa, a segurança, o dado coletado como evidência precisa ser guardado cifrado e com acesso restrito, e a eliminação, ao fim do trabalho, o dado pessoal real colhido como prova deve ser destruído conforme combinado com o cliente.

Na prática contratual, o cliente costuma ser o controlador, quem decide sobre o tratamento, e a empresa de pentest atua como operadora, tratando dados em nome e segundo as instruções do controlador, isso precisa estar no contrato, a LGPD também prevê sanções administrativas aplicadas pela ANPD, que vão de advertência a multa de até dois por cento do faturamento, limitada a cinquenta milhões de reais por infração, por isso a regra de ouro do laboratório vale aqui, dado pessoal real não entra no teste quando pode ser evitado, prefira contas e dados de teste criados para o exercício.

### Escopo e limites

O escopo é a tradução técnica da autorização, ele diz exatamente o que está dentro e o que está fora, alvos devem ser listados de forma inequívoca, endereços IP, blocos de rede, domínios, URLs, e contas de teste fornecidas, tudo que não está na lista está fora por padrão, a regra prática é simples, na dúvida sobre se algo está no escopo, considere que está fora e pergunte antes de rodar.

O escopo também define limites de método e de tempo, certos testes costumam ser proibidos por escrito, negação de serviço, engenharia social contra funcionários, ou qualquer ação que derrube produção, a janela de execução e os horários permitidos evitam que uma varredura legítima seja confundida com incidente às três da manhã, e um contato de emergência do cliente permite parar tudo se algo quebrar, sair do escopo não é apenas quebra de contrato, pode reabrir exatamente a porta do art. 154-A que a autorização havia fechado, porque para o alvo não autorizado você volta a ser alguém sem permissão.

### Pratica - modelo de autorização e escopo

Use este modelo como ponto de partida, adaptando com apoio jurídico, cada campo existe para responder uma pergunta de responsabilidade.

```text
AUTORIZACAO PARA TESTE DE INTRUSAO

1. Partes
   Contratante (titular dos sistemas): _______________  CNPJ: _______
   Responsavel que autoriza (cargo/poderes): _______________
   Executante (empresa/profissional): _______________

2. Objeto
   Autorizo a realizacao de teste de seguranca controlado nos ativos
   listados no escopo abaixo, nos termos e limites deste documento.

3. Escopo autorizado
   IPs / blocos: _______________
   Dominios / URLs: _______________
   Contas de teste fornecidas: _______________
   Fora de escopo (nao autorizado): _______________

4. Janela e horarios
   Periodo: de __/__/____ a __/__/____  Horarios permitidos: _______

5. Metodos
   Permitidos: _______________
   Proibidos: negacao de servico, engenharia social contra pessoas,
   qualquer acao que degrade producao, salvo autorizacao especifica.

6. Tratamento de dado pessoal (LGPD)
   Minimizar a coleta, nao exfiltrar dado real alem do necessario como
   prova, armazenar evidencia cifrada, destruir dado pessoal real ao fim.

7. Confidencialidade
   Achados e dados sao sigilosos e so divulgados ao contratante.

8. Contatos de emergencia
   Cliente: _______________  Executante: _______________

Assinaturas e data: _______________
```

### Verificação

- Por que uma autorização verbal não protege o pentester, e o que a expressão sem autorização do art. 154-A tem a ver com isso?
- Cite duas obrigações concretas que a LGPD cria para quem colhe dado pessoal como evidência.
- Um desenvolvedor da empresa lhe dá acesso e pede para você testar o sistema dele, isso basta como autorização? Justifique.
- O que acontece, do ponto de vista penal, se você pivota de um alvo autorizado para um servidor fora do escopo?

### Referencias

- [Lei 12.737/2012 - art. 154-A do Codigo Penal](https://www.planalto.gov.br/ccivil_03/_ato2011-2014/2012/lei/l12737.htm)
- [Codigo Penal consolidado - Decreto-Lei 2.848/1940](https://www.planalto.gov.br/ccivil_03/decreto-lei/del2848compilado.htm)
- [Lei 13.709/2018 - LGPD](https://www.planalto.gov.br/ccivil_03/_ato2015-2018/2018/lei/l13709.htm)
- [ANPD - Autoridade Nacional de Protecao de Dados](https://www.gov.br/anpd/pt-br)
- [NIST SP 800-115 - Technical Guide to Information Security Testing and Assessment](https://csrc.nist.gov/pubs/sp/800/115/final)
