## Introdução

A forense de disco é a disciplina que recupera, preserva e interpreta o que ficou gravado em uma mídia de armazenamento, um HD, um SSD ou um pendrive, de forma que a conclusão possa ser defendida depois. Para quem vem do pentest, a diferença de postura é grande, no teste de invasão você provoca o sistema, na forense você observa sem contaminar, porque cada byte alterado pode invalidar a análise e, em um caso real, derrubar uma prova. O fio condutor de tudo aqui é a integridade, você copia o disco sem modificá-lo, prova por hash que a cópia é fiel e trabalha sempre sobre a cópia, nunca sobre o original.

Nesta aula você vai aprender a adquirir uma imagem forense com ferramentas reais, a entender por que o hash e o write-blocker são inegociáveis, a registrar a cadeia de custódia, a reconhecer o que os filesystems NTFS e ext4 guardam e a montar uma linha do tempo e recuperar arquivos apagados com o The Sleuth Kit e o Autopsy.

Objetivos de aprendizado:

- Adquirir uma imagem bit a bit com `dd` e com `ewfacquire`, entendendo a diferença entre os formatos
- Explicar o papel do hash MD5/SHA-256 e do write-blocker na preservação da prova
- Registrar uma cadeia de custódia mínima e consistente
- Reconhecer artefatos relevantes em NTFS e ext4
- Montar uma timeline com `fls` e `mactime` e recuperar arquivos por file carving

## Conceitos

A fase mais crítica de um exame forense é a aquisição, o momento em que você transforma um disco físico em um arquivo de imagem. A regra de ouro, descrita no NIST SP 800-86, é coletar preservando a integridade, o que significa que o disco de origem não pode sofrer nenhuma escrita durante a cópia. Para garantir isso usa-se um write-blocker, um dispositivo de hardware (ou um bloqueio por software) que deixa passar as leituras mas barra qualquer comando de escrita, assim você conecta o disco suspeito sem risco de o sistema operacional gravar nele por conta própria, o que acontece com facilidade quando um sistema reconhece uma mídia e atualiza timestamps ou escreve metadados.

Uma imagem forense é uma cópia bit a bit, ela copia tudo, não só os arquivos visíveis mas também o espaço não alocado, onde moram arquivos apagados, fragmentos e o slack space. É por isso que você não copia arquivo por arquivo, uma cópia lógica perderia justamente a parte mais interessante da investigação.

Depois de copiar, você precisa provar que a cópia é idêntica à origem, e é aqui que entra o hash criptográfico. Você calcula o hash do disco original e o hash da imagem gerada, se os dois valores batem, a cópia é fiel, e se mais tarde alguém questionar se a imagem foi adulterada, você recalcula o hash e compara com o valor registrado no início. O MD5 e o SHA-256 são os mais usados, o MD5 ainda aparece muito em ferramentas por motivos históricos e de velocidade, mas o SHA-256 é a escolha robusta quando você quer resistência a colisões, por isso o ideal é registrar os dois.

A cadeia de custódia é o registro de quem teve a posse da evidência, quando, por quê e o que fez com ela, desde a apreensão até a análise. Sem esse rastro, mesmo uma imagem perfeita perde valor, porque não há como afirmar que ninguém teve a oportunidade de alterá-la. Um registro mínimo contém identificação da mídia (marca, modelo, número de série), quem coletou, data e hora, os hashes calculados e cada transferência de responsabilidade.

Os filesystems determinam o que você consegue extrair. O **NTFS**, do Windows, organiza tudo em torno da MFT, a Master File Table, onde cada arquivo tem um registro com seus timestamps e ponteiros para os dados, e guarda múltiplos conjuntos de datas (criação, modificação, acesso e alteração do registro MFT), o que é valioso para detectar manipulação de horários. O **ext4**, do Linux, guarda metadados em estruturas chamadas inodes, cada inode aponta para os blocos de dados e mantém timestamps próprios. Em ambos, apagar um arquivo normalmente só remove a referência nos metadados e marca o espaço como livre, os dados continuam no disco até serem sobrescritos, e essa é a base que torna a recuperação possível.

## Seção prática

A forma mais simples de gerar uma imagem crua é com o `dd`, que copia bloco a bloco de uma origem para um destino. Suponha que o disco suspeito, já atrás de um write-blocker, apareça como `/dev/sdb`:

```bash
# imagem crua (raw), bloco de 4 KiB, continua apesar de erros de leitura
dd if=/dev/sdb of=/casos/caso01/disco.dd bs=4096 conv=noerror,sync status=progress
```

O formato raw é um espelho literal, prático mas sem metadados. O formato E01 (Expert Witness Format) resolve isso, ele comprime, guarda informações do caso embutidas e calcula o hash durante a aquisição, o que economiza um passo. Para gerá-lo use o `ewfacquire`, do pacote libewf:

```bash
# aquisição em formato E01 com metadados do caso e hashes embutidos
ewfacquire /dev/sdb
# a ferramenta pergunta de forma interativa: nome do caso, examinador,
# número da evidência, descrição, formato e método de hash
```

Independentemente do formato, calcule e registre os hashes logo após a aquisição, e confira que o hash da origem bate com o da imagem:

```bash
# hash do dispositivo original e da imagem, para comparar
sha256sum /dev/sdb
sha256sum /casos/caso01/disco.dd
md5sum /casos/caso01/disco.dd
```

Com a imagem em mãos, o The Sleuth Kit (TSK) dá acesso ao sistema de arquivos sem montar o disco de forma gravável. O `mmls` mostra o particionamento e, principalmente, o offset de cada partição, que você precisa para apontar as demais ferramentas ao ponto certo:

```bash
# layout de partições; anote o "Start" da partição de interesse
mmls /casos/caso01/disco.dd
```

O `fls` lista arquivos e diretórios, inclusive entradas apagadas, e é o ponto de partida da timeline. A flag de offset informa onde a partição começa:

```bash
# lista recursiva de arquivos e diretórios, incluindo apagados (-r recursivo, -m para formato de timeline)
fls -r -o 2048 /casos/caso01/disco.dd
```

Para construir uma linha do tempo você gera um corpo de dados com o `fls` e o transforma em cronologia legível com o `mactime`, que ordena os eventos pelas datas MAC (modificação, acesso e criação/mudança):

```bash
# 1) gerar o "body file" com timestamps de todos os arquivos
fls -r -m / -o 2048 /casos/caso01/disco.dd > /casos/caso01/corpo.body

# 2) ordenar cronologicamente em uma timeline legível
mactime -b /casos/caso01/corpo.body -d > /casos/caso01/timeline.csv
```

O file carving recupera arquivos pelo conteúdo, ignorando os metadados do filesystem, ele varre o espaço não alocado procurando assinaturas conhecidas (os magic bytes de um JPEG, de um PDF, de um ZIP) e remonta o arquivo a partir dali. É assim que você resgata o que foi apagado mesmo quando a entrada na MFT ou no inode já sumiu.

O **Autopsy** é a interface gráfica construída sobre o TSK, ela orquestra tudo que você faria na linha de comando e adiciona módulos de ingestão que automatizam a extração de artefatos. Você cria um caso, adiciona a imagem como fonte de dados e deixa os módulos rodarem, ao final tem a árvore de arquivos, os apagados recuperados, uma timeline navegável e os artefatos já organizados.

Alguns artefatos comuns que vale procurar:

| Sistema | Artefato | O que revela |
| --- | --- | --- |
| Windows | Registro (hives SYSTEM, SOFTWARE, NTUSER.DAT) | Programas instalados, dispositivos USB, configuração |
| Windows | Prefetch | Programas executados e quando |
| Windows | MFT (`$MFT`) | Timestamps detalhados de cada arquivo |
| Linux | `/var/log/` | Logins, serviços, erros do sistema |
| Linux | `.bash_history` | Comandos digitados pelo usuário |
| Ambos | Espaço não alocado | Arquivos apagados e fragmentos |

## Exemplo passo a passo

Imagine um caso em que você precisa recuperar documentos apagados de um pendrive. O caminho completo fica assim:

1. Conecte o pendrive atrás de um write-blocker e confirme que ele aparece como somente leitura
2. Rode `sha256sum /dev/sdb` e anote o valor, essa é a referência de integridade do original
3. Adquira a imagem com `ewfacquire /dev/sdb`, informando caso, examinador e número da evidência
4. Rode `sha256sum` e `md5sum` sobre a imagem e confirme que o SHA-256 bate com o do passo 2
5. Registre na cadeia de custódia a mídia, o horário, os hashes e quem fez a coleta
6. Rode `mmls` sobre a imagem e anote o offset da partição
7. Rode `fls -r -o <offset>` e procure entradas marcadas como apagadas, que o TSK indica com um asterisco
8. Gere o body file e rode `mactime` para montar a timeline e situar quando os arquivos foram criados e apagados
9. Abra o caso no Autopsy, deixe o file carving rodar e exporte os documentos recuperados do espaço não alocado

Ao final você tem a prova preservada, a integridade demonstrada por hash, o rastro de custódia e os arquivos recuperados com contexto temporal.

## Dicas e erros comuns

- Trabalhe sempre sobre a imagem, nunca sobre o original, e monte a imagem como somente leitura se precisar montá-la
- Calcule o hash antes e depois, um hash só no final não prova que nada mudou durante a coleta
- Em SSD, lembre-se de que o TRIM pode zerar blocos de arquivos apagados muito rápido, por isso a recuperação é menos confiável do que em discos magnéticos
- Erro comum, esquecer o offset da partição nas ferramentas do TSK, se o `fls` não lista nada, confira o `Start` que o `mmls` mostrou
- Erro comum, confundir cópia lógica com imagem forense, copiar arquivos com um gerenciador perde o espaço não alocado e altera timestamps de acesso
- Erro comum, confiar só em MD5, ele ainda é útil mas registre também o SHA-256 pela resistência a colisões
- Documente tudo enquanto faz, uma análise brilhante sem cadeia de custódia tem pouco valor probatório

## Resumo

Você viu que a forense de disco gira em torno da integridade, a aquisição é bit a bit com `dd` ou `ewfacquire`, o write-blocker impede escritas no original e o hash MD5/SHA-256 prova que a cópia é fiel. Entendeu a cadeia de custódia como o rastro que dá valor à prova, reconheceu que NTFS guarda metadados na MFT e ext4 em inodes, e que apagar raramente destrói os dados de imediato. Por fim, usou `fls` e `mactime` para montar uma timeline, viu o file carving recuperar arquivos pelo conteúdo e o Autopsy orquestrar tudo em uma interface.

### Mini-tarefa

Pegue um pendrive seu, copie alguns arquivos de teste, apague parte deles e pratique em ambiente próprio:

1. Gere uma imagem com `dd` ou `ewfacquire` e registre os hashes SHA-256 e MD5
2. Rode `mmls` para descobrir o offset da partição
3. Use `fls -r` com o offset correto e localize ao menos uma entrada apagada
4. Monte a timeline com `fls` + `mactime` e identifique quando os arquivos foram criados
5. Abra a imagem no Autopsy, rode o carving e confirme se recuperou os arquivos apagados

## Referências

- [NIST SP 800-86 - Guide to Integrating Forensic Techniques into Incident Response](https://csrc.nist.gov/pubs/sp/800/86/final)
- [The Sleuth Kit - Documentation](https://www.sleuthkit.org/sleuthkit/docs.php)
- [The Sleuth Kit - fls](https://wiki.sleuthkit.org/index.php?title=Fls)
- [The Sleuth Kit - mactime](https://wiki.sleuthkit.org/index.php?title=Mactime)
- [Autopsy - Documentation](https://www.autopsy.com/support/)
