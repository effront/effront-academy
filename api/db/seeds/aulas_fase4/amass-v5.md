## Mapeamento de superfície com o Amass v5

O Amass, do projeto OWASP, é uma das ferramentas mais completas para descobrir a superfície de ataque de um domínio, subdomínios, ASNs, blocos de rede e os vínculos entre eles. A versão 5 mudou bastante em relação aos tutoriais antigos, então vale aprender o modelo novo, porque muita coisa que você encontra na internet descreve a versão 4 e já não vale.

### O modelo de engine da v5

Na v5 o Amass deixou de ser um binário único que faz tudo na hora, agora ele roda um engine, um serviço que mantém o estado e um banco de ativos, e o cliente conversa com esse engine. Quando você roda `amass enum`, o comando entrega o trabalho ao engine (que escuta por padrão em `127.0.0.1:4000`), e se nenhum engine estiver no ar o próprio `enum` tenta subir um e espera até um minuto. Os resultados não saem mais direto na tela como antes, eles vão para um banco de ativos no diretório de configuração (em Linux, por volta de `~/.config/amass`), e você consulta esse banco depois.

A coleta passiva virou o padrão, por isso a flag `-passive` está marcada como obsoleta, ela não faz mais nada. Passivo aqui significa que o Amass monta o mapa a partir de fontes públicas (certificados, DNS passivo, bases de OSINT) sem enviar tráfego ao alvo.

### Fluxo típico

```bash
# 1. coleta (passiva por padrao), alimenta o engine e o banco de ativos
amass enum -d exemplo.com

# 2. le os nomes descobertos do banco e salva em arquivo
amass subs -names -d exemplo.com -o subdominios.txt
```

O `amass enum` descobre, o `amass subs -names` lê e exporta. Separar as duas etapas é a diferença mais importante em relação à v4, onde o `enum` já imprimia tudo.

### Flags de `amass enum` que valem conhecer

| Flag | Efeito |
|---|---|
| `-d dominio` / `-df arquivo` | Domínio raiz, ou um arquivo com vários domínios |
| `-active` | Tenta transferência de zona e lê certificados do alvo, ou seja, TOCA a infraestrutura dele |
| `-brute -w wordlist` | Força bruta de nomes DNS com uma wordlist |
| `-timeout N` | Minutos sem progresso antes de encerrar |
| `-config arquivo.yaml` | Configuração e chaves de API das fontes, que ficam fora do código |
| `-include` / `-exclude` | Inclui ou exclui fontes de dados específicas |
| `-list` | Lista as fontes de dados disponíveis |
| `-rigid` | Desliga a expansão de escopo, mantém só o que você pediu |

Subcomandos além do `enum` e do `subs`: `assoc` (associações entre ativos), `track` (diferença entre coletas ao longo do tempo), `viz` (visualização do grafo) e `engine` (controle do serviço).

### OPSEC e autorização

A diferença entre passivo e ativo é também uma diferença legal e de OPSEC. A coleta passiva não envia pacotes ao alvo, então não aparece nos logs dele, já `-active` e `-brute` tocam a infraestrutura do alvo, geram consultas e tentativas de transferência de zona, e só devem ser usados dentro do escopo autorizado. Comece sempre pelo passivo, e só ligue o ativo quando a autorização cobrir explicitamente esse tipo de interação. Isso se conecta direto com o termo de autorização e o escopo do engajamento, sem autorização por escrito, enumeração ativa de uma infraestrutura de terceiros pode configurar crime no Brasil.

### Referências

- [OWASP Amass (repositório oficial)](https://github.com/owasp-amass/amass)
- [OWASP Amass - documentação e wiki](https://github.com/owasp-amass/amass/wiki)
