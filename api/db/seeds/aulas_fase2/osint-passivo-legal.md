# OSINT Passivo e Legal (WHOIS, DNS Passivo, Certificate Transparency)

## Objetivos de aprendizado

Ao final desta aula você vai saber conduzir uma coleta de inteligência de fontes abertas sobre um ativo, seguindo um fluxo que vai do escopo até os certificados públicos, você vai entender a fronteira que separa a coleta passiva da coleta ativa e por que ela importa juridicamente, e vai praticar a disciplina profissional de citar cada fonte com data e de tratar dado pessoal com a cautela que a LGPD exige.

## Introdução: OSINT não é bisbilhotar

OSINT, inteligência de fontes abertas, não é vasculhar a vida de pessoas, no contexto de segurança ofensiva e defensiva é mapear a superfície digital de um ativo, quem registrou o domínio, para onde ele resolve, que subdomínios já existiram, que arquivos estão públicos. A regra de ouro antes de digitar qualquer comando é o escopo, você só investiga um domínio que é seu, uma persona fictícia do exercício, ou um alvo para o qual tem autorização assinada por quem tem poder para concedê-la. Sem escopo escrito, pare, essa não é uma formalidade burocrática, é a primeira prova de disciplina e a linha que separa o profissional do curioso que vira réu.

## Conceito: passivo contra ativo

A distinção mais importante desta aula é entre coleta passiva e coleta ativa, e ela decide o que é seguro e legal fazer sem levantar suspeita ou cometer crime. Coleta passiva é consultar fontes que já existem e que foram publicadas por terceiros, você lê registros públicos de domínio, consulta logs de transparência de certificados, olha o histórico de uma página no arquivo da web, e em nenhum momento toca o sistema do alvo. Coleta ativa é quando você envia pacotes diretamente ao alvo, uma varredura de portas, uma enumeração de diretórios, uma requisição ao servidor web do alvo, e isso deixa rastro nos logs dele e exige autorização sem a qual pode configurar acesso indevido. No Brasil, acessar dispositivo alheio sem autorização é crime pelo artigo 154-A do Código Penal, mesmo que o caminho tenha começado com OSINT inocente. Esta aula fica inteira do lado passivo.

## O fluxo: escopo, WHOIS, DNS passivo, Certificate Transparency

O fluxo tem quatro degraus, e a ordem evita ruído e coleta inútil. O primeiro degrau é o escopo, que já discutimos, sem ele não se avança. O segundo é o WHOIS, que responde quem registrou o domínio e quais são os servidores de nomes, para domínios `.br` a consulta vai ao Registro.br e para outros ao registrador responsável. O protocolo WHOIS clássico foi em boa parte substituído pelo RDAP, que entrega os mesmos dados de registro em formato JSON estruturado, definido na RFC 9083, mais fácil de automatizar e de citar. O terceiro degrau é o DNS, onde você mapeia os registros vivos do domínio, os endereços em registros A, os servidores de email em MX, os servidores de nomes em NS, os registros TXT e as políticas de autoridade de certificação em CAA, tudo isso é leitura de informação publicada, não exploração.

O quarto degrau é o mais revelador, a transparência de certificados. Toda vez que uma autoridade emite um certificado TLS para um domínio, esse certificado é registrado em logs públicos e auditáveis, um mecanismo definido pela RFC 6962 para que emissões fraudulentas sejam detectáveis. O efeito colateral útil para o investigador é que esses logs listam os nomes para os quais já se emitiu certificado, inclusive subdomínios antigos, de homologação ou internos que alguém esqueceu de esconder. A ferramenta de consulta mais conhecida é o `crt.sh`, que indexa esses logs e permite buscar todos os certificados de um domínio. Em um único passo passivo, sem enviar um pacote sequer ao alvo, você descobre subdomínios que uma varredura ativa talvez nunca encontrasse.

## Disciplina de citação de fonte

Uma coleta sem procedência não vale nada em um relatório profissional, por isso cada achado precisa de duas coisas, a URL ou o comando exato que produziu o dado, e a data e hora da consulta. Fontes mudam, um registro WHOIS é atualizado, um subdomínio sai do ar, um certificado expira, e sem a data o seu relatório vira afirmação sem lastro. Adote um registro de fonte simples para cada item, a URL ou comando, a data e hora, um trecho curto citado, se contém dado pessoal e, em caso positivo, qual a base legal para tratá-lo, e como ele será usado no relatório. No produto final não cole o despejo cru da ferramenta, cole a leitura, o resumo interpretado com a fonte anotada ao lado.

## Minimização de PII e o enquadramento da LGPD

OSINT de uma empresa facilmente arrasta dado pessoal junto, um email de contato, um telefone, o nome de um registrante, e aqui entra a Lei Geral de Proteção de Dados, a Lei 13.709/2018. A LGPD impõe que o tratamento de dado pessoal tenha finalidade legítima, necessidade e base legal, o que em termos práticos de OSINT significa coletar somente o que o objetivo do trabalho exige, e nunca por acumular. Quando um dado pessoal aparecer, pergunte se ele é necessário para a investigação, se não for, descarte, se for, anote a finalidade, mascare o que der para mascarar no relatório, e jamais republique dado pessoal de terceiro sem base legal. Coletar porque é fácil, sem finalidade, viola o espírito da lei mesmo quando a informação estava pública, o fato de um dado estar acessível não torna o seu tratamento automaticamente legítimo.

## Pratica guiada

Escolha um alvo dentro do escopo, o seu próprio domínio de laboratório ou uma persona fictícia do curso, e percorra o fluxo registrando cada passo. Consulte o WHOIS ou RDAP e anote registrante e servidores de nomes, mascarando PII se aparecer. Consulte o DNS para os tipos A, MX, NS, TXT e CAA e monte uma tabela dos registros vivos. Consulte o `crt.sh` pelo domínio e liste os subdomínios que aparecem nos certificados, marcando os que você não conhecia. Para cada item, preencha o registro de fonte com URL e data. Ao final, você terá a superfície do alvo mapeada sem ter enviado um único pacote de varredura, só com leitura de fontes abertas autorizadas.

## Verificação

Confira seu entendimento, por que consultar o `crt.sh` é passivo, mas uma varredura de portas no mesmo alvo é ativa, o que exatamente um log de Certificate Transparency revela que um scan de rede talvez não mostre, e se durante a coleta aparece o email pessoal do administrador do domínio, quais perguntas da LGPD você faz antes de decidir se aquele dado entra ou não no relatório.

## Referencias

- [crt.sh - Certificate Search](https://crt.sh/)
- [Registro.br - Consulta WHOIS/RDAP](https://registro.br/tecnologia/ferramentas/whois/)
- [LGPD - Lei 13.709/2018](https://www.planalto.gov.br/ccivil_03/_ato2015-2018/2018/lei/l13709.htm)
- [RFC 6962 - Certificate Transparency](https://www.rfc-editor.org/rfc/rfc6962)
- [RFC 9083 - JSON Responses for RDAP](https://www.rfc-editor.org/rfc/rfc9083)
- [Codigo Penal art. 154-A - Lei 12.737/2012](https://www.planalto.gov.br/ccivil_03/_ato2011-2014/2012/lei/l12737.htm)
