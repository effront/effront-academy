## Termo de autorização e escopo do engajamento

Nenhum teste começa antes do papel assinado. No Brasil, o que separa um pentest de um crime do artigo 154-A do Código Penal é a autorização de quem é dono do sistema, a mesma técnica, rodada com ou sem autorização, é serviço legítimo num caso e invasão de dispositivo no outro. Por isso a primeira entrega de qualquer engajamento não é um comando, é um documento.

### O que um termo de autorização precisa conter

- Identificação das partes, quem autoriza (com poder para autorizar aqueles sistemas) e quem executa.
- Alvos no escopo, de forma inequívoca, IPs, blocos CIDR, domínios e URLs exatos.
- O que fica fora do escopo, sistemas de terceiros, produção crítica, dados pessoais reais, qualquer coisa que não pode ser tocada.
- Janela autorizada, as datas e horários em que o teste pode acontecer.
- Tipos de teste permitidos, por exemplo enumeração passiva sim, negação de serviço não, engenharia social só com cláusula específica.
- Tratamento de dados sensíveis encontrados, o que fazer se o teste expuser dados pessoais, lembrando das obrigações da LGPD.
- Contatos de emergência dos dois lados, para parar tudo se algo cair.

Esse documento é a sua proteção jurídica e o seu guia operacional, se algo não está escrito ali, não está autorizado.

### Escopo do dia

Mesmo com o termo geral assinado, vale registrar o recorte de cada sessão de trabalho, isso evita sair do combinado sem perceber:

| Campo | Valor |
|---|---|
| Data / responsável | |
| Alvos de hoje (IP / CIDR / URL) | |
| Explicitamente fora do escopo | |
| Ferramentas e tipos de teste autorizados hoje | |
| Janela (início / fim) | |
| Quem avisar se algo cair | |
| Autorização de referência (documento n.) | |

### Checklist antes de cada exercício

- [ ] Autorização por escrito em mãos e cobre os alvos de hoje.
- [ ] Escopo do dia preenchido, com o que está fora bem destacado.
- [ ] Ambiente isolado, sem rota acidental para redes de produção ou de terceiros.
- [ ] Ponto de restauração ou snapshot do que pode ser afetado.
- [ ] Pasta de evidências e saídas do dia criada, com registro de horário.
- [ ] Contato de emergência à mão, para interromper o teste se necessário.

Tratar o escopo como um contrato, e não como uma sugestão, é o que mantém o trabalho do profissional de segurança do lado certo da lei e da confiança do cliente. A base legal e as obrigações de dados estão detalhadas na aula de legalidade, aqui o foco é transformar essa base em um ritual operacional que você repete antes de cada teste.

### Referências

- [PTES - Pre-engagement Interactions](http://www.pentest-standard.org/index.php/Pre-engagement)
- [OWASP Web Security Testing Guide - metodologia e escopo](https://owasp.org/www-project-web-security-testing-guide/)
